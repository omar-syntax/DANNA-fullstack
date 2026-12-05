<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class BookingStatusHistory extends Model
{
    public const UPDATED_AT = null;

    protected $table = 'booking_status_history';

    protected $fillable = [
        'actor_id',
        'from_status',
        'to_status',
        'reason',
    ];

    public function booking(): BelongsTo
    {
        return $this->belongsTo(IncubatorBooking::class, 'incubator_booking_id');
    }

    public function actor(): BelongsTo
    {
        return $this->belongsTo(User::class, 'actor_id');
    }
}
