<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class IncubatorBooking extends Model
{
    protected $fillable = [
        'user_id',
        'newborn_id',
        'incubator_unit_id',
        'incubator_unit_name',
        'unit_price',
        'booking_reference',
        'customer_name',
        'customer_phone',
        'customer_email',
        'preferred_date',
        'requested_start_date',
        'requested_end_date',
        'requested_quantity',
        'reserved_quantity',
        'guardian_relationship',
        'medical_information',
        'required_care_details',
        'current_location',
        'additional_information',
        'rejection_reason',
        'additional_information_request',
        'cancellation_reason',
        'final_price',
        'currency',
        'notes',
        'status',
        'cancelled_at',
        'confirmed_at',
        'completed_at',
    ];

    protected function casts(): array
    {
        return [
            'unit_price' => 'decimal:2',
            'final_price' => 'decimal:2',
            'preferred_date' => 'date:Y-m-d',
            'requested_start_date' => 'date:Y-m-d',
            'requested_end_date' => 'date:Y-m-d',
            'requested_quantity' => 'integer',
            'reserved_quantity' => 'integer',
            'cancelled_at' => 'datetime',
            'confirmed_at' => 'datetime',
            'completed_at' => 'datetime',
        ];
    }

    public function hospital(): BelongsTo
    {
        return $this->belongsTo(Hospital::class);
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function newborn(): BelongsTo
    {
        return $this->belongsTo(Newborn::class);
    }

    public function incubatorUnit(): BelongsTo
    {
        return $this->belongsTo(IncubatorUnit::class);
    }

    public function statusHistory(): HasMany
    {
        return $this->hasMany(BookingStatusHistory::class, 'incubator_booking_id');
    }

    public function documents(): HasMany
    {
        return $this->hasMany(BookingDocument::class, 'incubator_booking_id');
    }
}
