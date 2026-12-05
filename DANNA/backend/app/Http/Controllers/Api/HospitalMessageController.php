<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Message;
use App\Models\MessageThread;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/**
 * Hospital side of the booking conversation inbox.
 *
 * Every thread belongs to a booking for the signed-in user's hospital, so the
 * hospital is always derived from the authenticated account rather than taken
 * from the request. Staff can read, reply and mark conversations as read.
 */
class HospitalMessageController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $threads = MessageThread::query()
            ->where('hospital_id', $request->user()->hospital_id)
            ->with([
                'patient:id,name,email,phone',
                'booking:id,booking_reference,status,incubator_unit_name,preferred_date,requested_start_date,requested_end_date',
                'latestMessage',
            ])
            ->withCount(['messages as unread_count' => fn (Builder $query): Builder => $this->unreadQuery($query)])
            ->orderByRaw('COALESCE(last_message_at, created_at) DESC')
            ->get()
            ->map(fn (MessageThread $thread): array => $this->threadPayload($thread))
            ->values()
            ->all();

        return response()->json(['data' => $threads]);
    }

    public function show(Request $request, int $thread): JsonResponse
    {
        $record = $this->hospitalThread($request, $thread);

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
        $record = $this->hospitalThread($request, $thread);

        $validated = $request->validate([
            'body' => ['required', 'string', 'max:5000'],
        ]);

        $message = $record->messages()->create([
            'sender_id' => $request->user()->id,
            'sender_role' => 'hospital',
            'body' => trim($validated['body']),
            'is_read' => false,
        ]);

        $record->forceFill([
            'last_message_at' => $message->created_at,
            'status' => $record->status === 'closed' ? 'open' : $record->status,
        ])->save();

        return response()->json(['data' => $this->messagePayload($message)], 201);
    }

    public function markRead(Request $request, int $thread): JsonResponse
    {
        $record = $this->hospitalThread($request, $thread);

        $record->messages()
            ->where('sender_role', '!=', 'hospital')
            ->where('is_read', false)
            ->update(['is_read' => true]);

        return response()->json(['message' => 'Conversation marked as read.']);
    }

    private function hospitalThread(Request $request, int $thread): MessageThread
    {
        return MessageThread::query()
            ->where('hospital_id', $request->user()->hospital_id)
            ->with([
                'patient:id,name,email,phone',
                'booking:id,booking_reference,status,incubator_unit_name,preferred_date,requested_start_date,requested_end_date',
                'latestMessage',
                'messages' => fn ($query) => $query->orderBy('created_at')->orderBy('id'),
            ])
            ->withCount(['messages as unread_count' => fn (Builder $query): Builder => $this->unreadQuery($query)])
            ->findOrFail($thread);
    }

    private function unreadQuery(Builder $query): Builder
    {
        return $query
            ->where('sender_role', '!=', 'hospital')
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
            'patient' => $thread->patient?->only(['id', 'name', 'email', 'phone']),
            'booking' => $thread->booking?->only([
                'id',
                'booking_reference',
                'status',
                'incubator_unit_name',
                'preferred_date',
                'requested_start_date',
                'requested_end_date',
            ]),
            'last_message' => $thread->latestMessage
                ? $this->messagePayload($thread->latestMessage)
                : null,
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
