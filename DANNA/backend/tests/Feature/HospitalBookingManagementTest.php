<?php

use App\Models\Hospital;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;

uses(RefreshDatabase::class);

function hospitalBookingAdmin(): array
{
    $hospital = Hospital::query()->create([
        'name' => 'Hospital Booking Admin',
        'city' => 'Cairo',
    ]);
    $hospital->forceFill(['status' => 'approved'])->save();

    $user = User::factory()->create([
        'email' => 'hospital-booking-admin@example.com',
    ]);
    $user->forceFill([
        'role' => 'hospital_admin',
        'status' => 'active',
        'hospital_id' => $hospital->id,
    ])->save();

    $unit = $hospital->incubatorUnits()->create([
        'name' => 'Unit A',
        'total_capacity' => 2,
        'available_capacity' => 2,
        'price' => 1500,
    ]);

    $booking = $hospital->incubatorBookings()->create([
        'incubator_unit_id' => $unit->id,
        'incubator_unit_name' => $unit->name,
        'unit_price' => $unit->price,
        'customer_name' => 'Parent',
        'customer_phone' => '01000000000',
        'status' => 'pending_review',
        'booking_reference' => 'DANNA-HOSPITAL-TEST',
        'requested_quantity' => 1,
        'required_care_details' => 'Care',
        'current_location' => 'Cairo',
    ]);

    return compact('hospital', 'user', 'unit', 'booking');
}

test('hospital staff can accept and confirm a mobile booking with capacity reservation', function () {
    ['user' => $user, 'unit' => $unit, 'booking' => $booking] = hospitalBookingAdmin();

    $this->actingAs($user)
        ->patchJson('/api/hospital/incubator-bookings/'.$booking->id, [
            'status' => 'accepted',
        ])
        ->assertOk()
        ->assertJsonPath('data.status', 'accepted');

    $this->actingAs($user)
        ->patchJson('/api/hospital/incubator-bookings/'.$booking->id, [
            'status' => 'confirmed',
        ])
        ->assertOk()
        ->assertJsonPath('data.status', 'confirmed');

    expect($unit->refresh()->available_capacity)->toBe(1);
    expect($booking->refresh()->reserved_quantity)->toBe(1);
});

test('cancelling a confirmed booking releases reserved capacity', function () {
    ['user' => $user, 'unit' => $unit, 'booking' => $booking] = hospitalBookingAdmin();

    $this->actingAs($user)
        ->patchJson('/api/hospital/incubator-bookings/'.$booking->id, ['status' => 'confirmed'])
        ->assertOk();

    $this->actingAs($user)
        ->patchJson('/api/hospital/incubator-bookings/'.$booking->id, [
            'status' => 'cancelled',
            'reason' => 'Parent cancelled the request',
        ])
        ->assertOk()
        ->assertJsonPath('data.status', 'cancelled');

    expect($unit->refresh()->available_capacity)->toBe(2);
    expect($booking->refresh()->reserved_quantity)->toBe(0);
});

test('hospital users cannot update a booking owned by another hospital', function () {
    ['user' => $user, 'booking' => $booking] = hospitalBookingAdmin();
    $otherHospital = Hospital::query()->create([
        'name' => 'Other Hospital',
        'city' => 'Giza',
    ]);
    $otherHospital->forceFill(['status' => 'approved'])->save();
    $other = User::factory()->create(['email' => 'other-hospital@example.com']);
    $other->forceFill([
        'role' => 'hospital_admin',
        'status' => 'active',
        'hospital_id' => $otherHospital->id,
    ])->save();

    $this->actingAs($other)
        ->patchJson('/api/hospital/incubator-bookings/'.$booking->id, ['status' => 'accepted'])
        ->assertNotFound();
});
