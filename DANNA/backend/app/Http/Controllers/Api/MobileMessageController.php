<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\IncubatorBooking;
use App\Models\Message;
use App\Models\MessageThread;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\ValidationException;

/**
 * Patient side of the booking conversation inbox.
 *
 * A conversation is always attached to one of the patient's own bookings, so
 * the hospital is derived from the booking rather than trusted from the
 * request. Threads are idempotent per (booking, patient): creating a second
 * conversation for the same booking returns the existing one.
 */
class MobileMessageController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $threads = MessageThread::query()
            ->where('patient_id', $request->user()->id)
            ->with(['hospital:id,name', 'booking:id,booking_reference'])
            ->withCount(['messages as unread_count' => fn (Builder $query): Builder => $this->unreadQuery($query)])
            ->orderByRaw('COALESCE(last_message_at, created_at) DESC')
            ->get()
            ->map(fn (MessageThread $thread): array => $this->threadPayload($thread))
            ->values()
            ->all();

        return response()->json(['data' => $threads]);
    }

    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'booking_id' => ['required', 'integer', 'exists:incubator_bookings,id'],
            'subject' => ['sometimes', 'nullable', 'string', 'max:255'],
        ]);

        $booking = IncubatorBooking::query()
            ->where('user_id', $request->user()->id)
            ->find($validated['booking_id']);

        if ($booking === null) {
            throw ValidationException::withMessages([
                'booking_id' => ['The selected booking does not belong to this account.'],
            ]);
        }

        $subject = isset($validated['subject']) ? trim((string) $validated['subject']) : '';

        $thread = MessageThread::query()->firstOrCreate(
            [
                'booking_id' => $booking->id,
                'patient_id' => $request->user()->id,
            ],
            [
                'hospital_id' => $booking->hospital_id,
                'subject' => $subject !== '' ? $subject : null,
                'status' => 'open',
            ],
        );

        if (! $thread->wasRecentlyCreated && $subject !== '' && $thread->subject !== $subject) {
            $thread->forceFill(['subject' => $subject])->save();
        }

        return response()->json([
            'data' => $this->threadPayload($this->loadThread($thread->id)),
        ], $thread->wasRecentlyCreated ? 201 : 200);
    }

    public function show(Request $request, int $thread): JsonResponse
    {
        $record = $this->ownedThread($request, $thread);

        return response()->json([
            'data' => [
                ...$this->threadPayload($record),
                'messages' => $record->messages
                    ->map(fn (Message $message): array => $this->messagePayload($message))
                    ->values()
                    ->all(),
            ],
        ]);
    }

    public function send(Request $request, int $thread): JsonResponse
    {
        $record = $this->ownedThread($request, $thread);

        $validated = $request->validate([
            'body' => ['required', 'string', 'max:5000'],
        ]);

        $message = $record->messages()->create([
            'sender_id' => $request->user()->id,
            'sender_role' => 'patient',
            'body' => trim($validated['body']),
            'is_read' => false,
        ]);

        $record->forceFill(['last_message_at' => $message->created_at])->save();

        return response()->json(['data' => $this->messagePayload($message)], 201);
    }

    public function markRead(Request $request, int $thread): JsonResponse
    {
        $record = $this->ownedThread($request, $thread);

        $record->messages()
            ->where('sender_role', '!=', 'patient')
            ->where('is_read', false)
            ->update(['is_read' => true]);

        return response()->json(['message' => 'Conversation marked as read.']);
    }

    private function ownedThread(Request $request, int $thread): MessageThread
    {
        return MessageThread::query()
            ->where('patient_id', $request->user()->id)
            ->with([
                'hospital:id,name',
                'booking:id,booking_reference',
                'messages' => fn ($query) => $query->orderBy('created_at')->orderBy('id'),
            ])
            ->withCount(['messages as unread_count' => fn (Builder $query): Builder => $this->unreadQuery($query)])
            ->findOrFail($thread);
    }

    private function loadThread(int $thread): MessageThread
    {
        return MessageThread::query()
            ->with(['hospital:id,name', 'booking:id,booking_reference'])
            ->withCount(['messages as unread_count' => fn (Builder $query): Builder => $this->unreadQuery($query)])
            ->findOrFail($thread);
    }

    private function unreadQuery(Builder $query): Builder
    {
        return $query
            ->where('sender_role', '!=', 'patient')
            ->where('is_read', false);
    }

    private function threadPayload(MessageThread $thread): array
    {
        return [
            'id' => $thread->id,
            'booking_id' => $thread->booking_id,
            'hospital_id' => $thread->hospital_id,
            'patient_id' => $thread->patient_id,
            'subject' => $thread->subject ?? '',
            'status' => $thread->status,
            'last_message_at' => $thread->last_message_at,
            'unread_count' => (int) ($thread->unread_count ?? 0),
            'created_at' => $thread->created_at,
            'hospital' => $thread->hospital?->only(['id', 'name']),
            'booking' => $thread->booking?->only(['id', 'booking_reference']),
        ];
    }

    private function messagePayload(Message $message): array
    {
        return [
            'id' => $message->id,
            'thread_id' => $message->thread_id,
            'sender_id' => $message->sender_id,
            'sender_role' => $message->sender_role,
            'body' => $message->body,
            'is_read' => (bool) $message->is_read,
            'created_at' => $message->created_at,
        ];
    }
}
