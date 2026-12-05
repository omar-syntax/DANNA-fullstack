<?php

namespace Database\Factories;

use App\Models\IncubatorBooking;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<IncubatorBooking>
 */
class IncubatorBookingFactory extends Factory
{
    protected $model = IncubatorBooking::class;

    public function definition(): array
    {
        return [
            'incubator_unit_name' => 'Unit A',
            'unit_price' => 1500,
            'customer_name' => fake()->name(),
            'customer_phone' => '01000000000',
            'status' => 'pending_review',
            'booking_reference' => 'DANNA-'.fake()->unique()->bothify('##########'),
            'requested_quantity' => 1,
            'required_care_details' => 'Care',
            'current_location' => 'Cairo',
        ];
    }
}
