<?php

use App\Models\Hospital;
use App\Models\IncubatorUnit;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;

uses(RefreshDatabase::class);

function mobileBookingUser(): User
{
    $user = User::factory()->create([
        'email' => 'booking-patient@example.com',
        'password' => 'correct-horse-battery-staple',
    ]);

    $user->forceFill(['role' => 'patient', 'status' => 'active'])->save();

    return $user->refresh();
}

function mobileBookingUnit(): IncubatorUnit
{
    $hospital = Hospital::query()->create([
        'name' => 'Booking Hospital',
        'city' => 'Cairo',
        'status' => 'approved',
    ]);
    $hospital->forceFill(['status' => 'approved'])->save();

    return $hospital->incubatorUnits()->create([
        'name' => 'Unit A',
        'total_capacity' => 4,
        'available_capacity' => 2,
        'price' => 1500,
    ]);
}

test('a patient can create, list, inspect, and cancel an owned booking', function () {
    $user = mobileBookingUser();
    $unit = mobileBookingUnit();
    $newborn = $user->newborns()->create(['full_name' => 'Baby Booking']);
    $token = $user->createToken('mobile', ['mobile'])->plainTextToken;

    $create = $this->withToken($token)
        ->postJson('/api/mobile/bookings', [
            'incubator_unit_id' => $unit->id,
            'newborn_id' => $newborn->id,
            'requested_start_date' => now()->addDay()->toDateString(),
            'requested_end_date' => now()->addDays(3)->toDateString(),
            'requested_quantity' => 1,
            'guardian_name' => 'Parent',
            'guardian_phone' => '01000000000',
        ])
        ->assertCreated()
        ->assertJsonPath('data.status', 'pending_review')
        ->assertJsonPath('data.newborn.id', $newborn->id)
        ->assertJsonPath('data.status_history.0.to_status', 'pending_review');

    $bookingId = $create->json('data.id');

    $this->withToken($token)
        ->getJson('/api/mobile/bookings')
        ->assertOk()
        ->assertJsonPath('total', 1)
        ->assertJsonPath('data.0.id', $bookingId);

    $this->withToken($token)
        ->getJson('/api/mobile/bookings/'.$bookingId)
        ->assertOk()
        ->assertJsonPath('data.booking_reference', $create->json('data.booking_reference'));

    $this->withToken($token)
        ->postJson('/api/mobile/bookings/'.$bookingId.'/cancel', ['reason' => 'No longer needed'])
        ->assertOk()
        ->assertJsonPath('data.status', 'cancelled')
        ->assertJsonPath('data.status_history.0.to_status', 'cancelled');
});

test('booking creation rejects another patients newborn and insufficient capacity', function () {
    $user = mobileBookingUser();
    $other = User::factory()->create(['email' => 'another@example.com']);
    $other->forceFill(['role' => 'patient', 'status' => 'active'])->save();
    $unit = mobileBookingUnit();
    $newborn = $other->newborns()->create(['full_name' => 'Private Baby']);
    $token = $user->createToken('mobile', ['mobile'])->plainTextToken;

    $this->withToken($token)
        ->postJson('/api/mobile/bookings', [
            'incubator_unit_id' => $unit->id,
            'newborn_id' => $newborn->id,
            'requested_quantity' => 1,
            'guardian_name' => 'Parent',
            'guardian_phone' => '01000000000',
            'guardian_relationship' => 'Mother',
            'required_care_details' => 'Care',
            'current_location' => 'Cairo',
        ])
        ->assertUnprocessable()
        ->assertJsonValidationErrors('newborn_id');

    $this->withToken($token)
        ->postJson('/api/mobile/bookings', [
            'incubator_unit_id' => $unit->id,
            'requested_quantity' => 3,
            'guardian_name' => 'Parent',
            'guardian_phone' => '01000000000',
            'guardian_relationship' => 'Mother',
            'required_care_details' => 'Care',
            'current_location' => 'Cairo',
        ])
        ->assertUnprocessable()
        ->assertJsonValidationErrors('requested_quantity');
});

test('a patient can upload and receive a download URL for a booking document', function () {
    Storage::fake('public');
    $user = mobileBookingUser();
    $unit = mobileBookingUnit();
    $token = $user->createToken('mobile', ['mobile'])->plainTextToken;
    $booking = $unit->hospital->incubatorBookings()->create([
        'user_id' => $user->id,
        'incubator_unit_id' => $unit->id,
        'incubator_unit_name' => $unit->name,
        'unit_price' => $unit->price,
        'customer_name' => 'Parent',
        'customer_phone' => '01000000000',
        'status' => 'pending_review',
        'booking_reference' => 'DANNA-TEST-DOC',
        'requested_quantity' => 1,
        'required_care_details' => 'Care',
        'current_location' => 'Cairo',
    ]);

    $upload = $this->withToken($token)
        ->postJson('/api/mobile/bookings/'.$booking->id.'/documents', [
            'document_type' => 'medical_report',
            'document' => UploadedFile::fake()->create('report.pdf', 100, 'application/pdf'),
        ])
        ->assertCreated()
        ->assertJsonPath('data.file_name', 'report.pdf');

    $documentId = $upload->json('data.id');

    $this->withToken($token)
        ->getJson('/api/mobile/bookings/'.$booking->id.'/documents/'.$documentId.'/download-url')
        ->assertOk()
        ->assertJsonPath('data.url', fn ($url) => is_string($url) && $url !== '');
});
