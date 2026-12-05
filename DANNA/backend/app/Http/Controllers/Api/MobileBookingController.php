<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\BookingDocument;
use App\Models\IncubatorBooking;
use App\Models\IncubatorUnit;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;

class MobileBookingController extends Controller
{
    private const OPEN_STATUSES = [
        'pending_review',
        'additional_information_required',
        'accepted',
        'confirmed',
    ];

    public function index(Request $request): JsonResponse
    {
        $bookings = $this->ownedQuery($request)
            ->latest('id')
            ->paginate(15)
            ->through(fn (IncubatorBooking $booking): array => $this->payload($booking));

        return response()->json($bookings);
    }

    public function show(Request $request, int $booking): JsonResponse
    {
        $record = $this->ownedQuery($request)->whereKey($booking)->firstOrFail();

        return response()->json(['data' => $this->payload($record)]);
    }

    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'incubator_unit_id' => ['required', 'integer', 'exists:incubator_units,id'],
            'hospital_id' => ['sometimes', 'nullable', 'integer', 'exists:hospitals,id'],
            'newborn_id' => ['sometimes', 'nullable', 'integer'],
            'requested_start_date' => ['sometimes', 'nullable', 'date', 'after_or_equal:today'],
            'requested_end_date' => ['sometimes', 'nullable', 'date', 'after_or_equal:requested_start_date'],
            'requested_quantity' => ['required', 'integer', 'min:1', 'max:100'],
            'guardian_name' => ['required', 'string', 'max:255'],
            'guardian_phone' => ['required', 'string', 'max:32'],
            'guardian_relationship' => ['sometimes', 'nullable', 'string', 'max:100'],
            'medical_information' => ['sometimes', 'nullable', 'string', 'max:5000'],
            'required_care_details' => ['sometimes', 'nullable', 'string', 'max:5000'],
            'current_location' => ['sometimes', 'nullable', 'string', 'max:255'],
            'additional_information' => ['sometimes', 'nullable', 'string', 'max:5000'],
        ]);

        $booking = DB::transaction(function () use ($request, $validated): IncubatorBooking {
            $unit = IncubatorUnit::query()
                ->with('hospital')
                ->lockForUpdate()
                ->findOrFail($validated['incubator_unit_id']);

            if ($unit->hospital->status !== 'approved') {
                throw ValidationException::withMessages([
                    'incubator_unit_id' => ['This hospital is not currently accepting booking requests.'],
                ]);
            }

            if (! empty($validated['hospital_id']) && (int) $validated['hospital_id'] !== $unit->hospital_id) {
                throw ValidationException::withMessages([
                    'hospital_id' => ['The selected hospital does not own this incubator unit.'],
                ]);
            }

            if (! empty($validated['newborn_id'])
                && ! $request->user()->newborns()->whereKey($validated['newborn_id'])->exists()) {
                throw ValidationException::withMessages([
                    'newborn_id' => ['The selected newborn profile does not belong to this account.'],
                ]);
            }

            if ($unit->available_capacity < $validated['requested_quantity']) {
                throw ValidationException::withMessages([
                    'requested_quantity' => ['The requested quantity is not currently available.'],
                ]);
            }

            $booking = $unit->hospital->incubatorBookings()->create([
                'user_id' => $request->user()->id,
                'newborn_id' => $validated['newborn_id'] ?? null,
                'incubator_unit_id' => $unit->id,
                'incubator_unit_name' => $unit->name,
                'unit_price' => $unit->price,
                'booking_reference' => 'DANNA-'.Str::upper(Str::random(12)),
                'customer_name' => $validated['guardian_name'],
                'customer_phone' => $validated['guardian_phone'],
                'customer_email' => $request->user()->email,
                'preferred_date' => $validated['requested_start_date'] ?? null,
                'requested_start_date' => $validated['requested_start_date'] ?? null,
                'requested_end_date' => $validated['requested_end_date'] ?? null,
                'requested_quantity' => $validated['requested_quantity'],
                'guardian_relationship' => $validated['guardian_relationship'] ?? null,
                'medical_information' => $validated['medical_information'] ?? null,
                'required_care_details' => $validated['required_care_details'] ?? null,
                'current_location' => $validated['current_location'] ?? null,
                'additional_information' => $validated['additional_information'] ?? null,
                'notes' => $validated['additional_information'] ?? null,
                'status' => 'pending_review',
                'currency' => 'SAR',
            ]);

            $booking->statusHistory()->create([
                'to_status' => 'pending_review',
            ]);

            return $booking;
        });

        return response()->json(['data' => $this->payload($booking->fresh())], 201);
    }

    public function cancel(Request $request, int $booking): JsonResponse
    {
        $validated = $request->validate([
            'reason' => ['sometimes', 'nullable', 'string', 'max:1000'],
        ]);

        $booking = DB::transaction(function () use ($request, $booking, $validated): IncubatorBooking {
            $record = $this->ownedQuery($request)->whereKey($booking)->lockForUpdate()->firstOrFail();

            if (! in_array($record->status, self::OPEN_STATUSES, true)) {
                throw ValidationException::withMessages([
                    'status' => ['This booking can no longer be cancelled.'],
                ]);
            }

            $fromStatus = $record->status;
            $record->forceFill([
                'status' => 'cancelled',
                'cancellation_reason' => $validated['reason'] ?? null,
                'cancelled_at' => now(),
            ])->save();
            $record->statusHistory()->create([
                'actor_id' => $request->user()->id,
                'from_status' => $fromStatus,
                'to_status' => 'cancelled',
                'reason' => $validated['reason'] ?? null,
            ]);

            return $record->fresh();
        });

        return response()->json(['data' => $this->payload($booking)]);
    }

    public function uploadDocument(Request $request, int $booking): JsonResponse
    {
        $record = $this->ownedQuery($request)->whereKey($booking)->firstOrFail();
        $validated = $request->validate([
            'document_type' => ['required', 'string', 'max:100'],
            'document' => ['required', 'file', 'max:10240', 'mimes:pdf,jpg,jpeg,png,webp'],
        ]);

        $path = $request->file('document')->store('booking-documents', 'public');
        $document = $record->documents()->create([
            'uploaded_by' => $request->user()->id,
            'document_type' => trim($validated['document_type']),
            'file_path' => $path,
            'file_name' => $request->file('document')->getClientOriginalName(),
            'mime_type' => $request->file('document')->getClientMimeType(),
            'file_size' => $request->file('document')->getSize(),
        ]);

        return response()->json(['data' => $this->documentPayload($document)], 201);
    }

    public function documentDownloadUrl(Request $request, int $booking, int $document): JsonResponse
    {
        $record = $this->ownedQuery($request)->whereKey($booking)->firstOrFail();
        $file = $record->documents()->whereKey($document)->firstOrFail();

        return response()->json([
            'data' => [
                'url' => Storage::disk('public')->url($file->file_path),
                'expires_at' => null,
            ],
        ]);
    }

    private function ownedQuery(Request $request): Builder
    {
        return IncubatorBooking::query()
            ->where('user_id', $request->user()->id)
            ->with([
                'hospital:id,name,city',
                'incubatorUnit:id,name',
                'newborn:id,full_name,date_of_birth',
                'statusHistory' => fn ($query) => $query->latest('id'),
                'documents' => fn ($query) => $query->latest('id'),
            ]);
    }

    private function payload(IncubatorBooking $booking): array
    {
        return [
            ...$booking->toArray(),
            'estimated_price' => (float) $booking->unit_price * (int) $booking->requested_quantity,
            'final_price' => $booking->final_price === null ? null : (float) $booking->final_price,
            'hospital' => $booking->hospital?->only(['id', 'name', 'city']),
            'incubator_unit' => $booking->incubatorUnit?->only(['id', 'name']),
            'newborn' => $booking->newborn?->only(['id', 'full_name', 'date_of_birth']),
            'status_history' => $booking->statusHistory->sortByDesc('id')->map(fn ($entry): array => [
                'id' => $entry->id,
                'from_status' => $entry->from_status,
                'to_status' => $entry->to_status,
                'actor_id' => $entry->actor_id,
                'reason' => $entry->reason,
                'created_at' => $entry->created_at,
            ])->values()->all(),
            'documents' => $booking->documents->map(fn (BookingDocument $document): array => $this->documentPayload($document))->values()->all(),
        ];
    }

    private function documentPayload(BookingDocument $document): array
    {
        return [
            'id' => $document->id,
            'document_type' => $document->document_type,
            'file_name' => $document->file_name,
            'mime_type' => $document->mime_type,
            'file_size' => $document->file_size,
            'created_at' => $document->created_at,
        ];
    }
}
