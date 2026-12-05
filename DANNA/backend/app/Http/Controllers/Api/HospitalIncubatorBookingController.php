<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\IncubatorBooking;
use App\Models\IncubatorUnit;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class HospitalIncubatorBookingController extends Controller
{
    private const TERMINAL_STATUSES = ['rejected', 'cancelled', 'completed'];

    public function index(Request $request): JsonResponse
    {
        return response()->json([
            'data' => IncubatorBooking::query()
                ->where('hospital_id', $request->user()->hospital_id)
                ->with(['user:id,name,email,phone', 'newborn:id,full_name,date_of_birth'])
                ->latest('created_at')
                ->get(),
        ]);
    }

    public function updateStatus(Request $request, int $booking): JsonResponse
    {
        $validated = $request->validate([
            'status' => [
                'required',
                'string',
                'in:pending,pending_review,additional_information_required,accepted,rejected,confirmed,completed,cancelled',
            ],
            'reason' => ['sometimes', 'nullable', 'string', 'max:2000'],
            'final_price' => ['sometimes', 'nullable', 'numeric', 'min:0'],
        ]);

        $record = DB::transaction(function () use ($request, $booking, $validated): IncubatorBooking {
            $record = IncubatorBooking::query()
                ->where('hospital_id', $request->user()->hospital_id)
                ->whereKey($booking)
                ->lockForUpdate()
                ->firstOrFail();

            $fromStatus = $record->status;
            $toStatus = $validated['status'];

            if ($fromStatus === $toStatus) {
                return $record;
            }

            if (in_array($fromStatus, self::TERMINAL_STATUSES, true)) {
                throw ValidationException::withMessages([
                    'status' => ['This booking is already closed.'],
                ]);
            }

            if ($toStatus === 'confirmed' && $record->reserved_quantity === 0) {
                $unit = IncubatorUnit::query()
                    ->lockForUpdate()
                    ->find($record->incubator_unit_id);

                if (! $unit || $unit->available_capacity < $record->requested_quantity) {
                    throw ValidationException::withMessages([
                        'status' => ['There is not enough available capacity to confirm this booking.'],
                    ]);
                }

                $unit->forceFill([
                    'available_capacity' => $unit->available_capacity - $record->requested_quantity,
                    'availability_updated_at' => now(),
                ])->save();
                $record->reserved_quantity = $record->requested_quantity;
            }

            if (in_array($toStatus, ['rejected', 'cancelled'], true) && $record->reserved_quantity > 0) {
                $unit = IncubatorUnit::query()
                    ->lockForUpdate()
                    ->find($record->incubator_unit_id);

                if ($unit) {
                    $unit->forceFill([
                        'available_capacity' => min(
                            $unit->total_capacity,
                            $unit->available_capacity + $record->reserved_quantity,
                        ),
                        'availability_updated_at' => now(),
                    ])->save();
                }

                $record->reserved_quantity = 0;
            }

            $reason = $validated['reason'] ?? null;
            $record->forceFill([
                'status' => $toStatus,
                'final_price' => array_key_exists('final_price', $validated)
                    ? $validated['final_price']
                    : $record->final_price,
                'rejection_reason' => $toStatus === 'rejected' ? $reason : null,
                'additional_information_request' => $toStatus === 'additional_information_required'
                    ? $reason
                    : null,
                'cancellation_reason' => $toStatus === 'cancelled' ? $reason : null,
                'cancelled_at' => $toStatus === 'cancelled' ? now() : $record->cancelled_at,
                'confirmed_at' => $toStatus === 'confirmed' ? now() : $record->confirmed_at,
                'completed_at' => $toStatus === 'completed' ? now() : $record->completed_at,
            ])->save();

            $record->statusHistory()->create([
                'actor_id' => $request->user()->id,
                'from_status' => $fromStatus,
                'to_status' => $toStatus,
                'reason' => $reason,
            ]);

            return $record;
        });

        return response()->json([
            'message' => 'Booking status updated.',
            'data' => $record->load(['user:id,name,email,phone', 'newborn:id,full_name,date_of_birth']),
        ]);
    }
}
