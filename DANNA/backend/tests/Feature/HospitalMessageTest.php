<?php

use App\Models\Hospital;
use App\Models\IncubatorBooking;
use App\Models\Message;
use App\Models\MessageThread;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;

uses(RefreshDatabase::class);

function hospitalMessageHospital(string $name = 'Inbox Hospital'): Hospital
{
    $hospital = Hospital::query()->create([
        'name' => $name,
        'city' => 'Cairo',
    ]);
    $hospital->forceFill(['status' => 'approved'])->save();

    return $hospital;
}

function hospitalMessageStaff(Hospital $hospital, string $email): User
{
    $user = $hospital->users()->create([
        'name' => 'Hospital Staff',
        'email' => $email,
        'password' => 'correct-horse-battery-staple',
    ]);
    $user->forceFill(['role' => 'hospital_admin', 'status' => 'active'])->save();

    return $user->refresh();
}

function hospitalMessagePatient(string $email = 'inbox-patient@example.com'): User
{
    $user = User::factory()->create(['email' => $email]);
    $user->forceFill(['role' => 'patient', 'status' => 'active'])->save();

    return $user->refresh();
}

function hospitalMessageBooking(Hospital $hospital, User $patient): IncubatorBooking
{
    $unit = $hospital->incubatorUnits()->create([
        'name' => 'Inbox Unit',
        'total_capacity' => 4,
        'available_capacity' => 4,
        'price' => 1500,
    ]);

    return $hospital->incubatorBookings()->create([
        'user_id' => $patient->id,
        'incubator_unit_id' => $unit->id,
        'incubator_unit_name' => $unit->name,
        'unit_price' => $unit->price,
        'customer_name' => 'Parent',
        'customer_phone' => '01000000000',
        'status' => 'accepted',
        'booking_reference' => 'DANNA-INBOX-'.strtoupper(bin2hex(random_bytes(3))),
        'requested_quantity' => 1,
    ]);
}

test('hospital staff can read and reply to a booking conversation', function () {
    $hospital = hospitalMessageHospital();
    $staff = hospitalMessageStaff($hospital, 'inbox-staff@example.com');
    $patient = hospitalMessagePatient();
    $booking = hospitalMessageBooking($hospital, $patient);

    $thread = MessageThread::query()->create([
        'booking_id' => $booking->id,
        'hospital_id' => $hospital->id,
        'patient_id' => $patient->id,
        'subject' => 'Admission question',
        'status' => 'open',
    ]);
    Message::query()->create([
        'thread_id' => $thread->id,
        'sender_id' => $patient->id,
        'sender_role' => 'patient',
        'body' => 'What time should we arrive?',
        'is_read' => false,
    ]);

    $this->actingAs($staff)
        ->getJson('/api/hospital/messages')
        ->assertOk()
        ->assertJsonPath('data.0.id', $thread->id)
        ->assertJsonPath('data.0.unread_count', 1)
        ->assertJsonPath('data.0.patient.id', $patient->id)
        ->assertJsonPath('data.0.booking.booking_reference', $booking->booking_reference)
        ->assertJsonPath('data.0.last_message.body', 'What time should we arrive?');

    $this->actingAs($staff)
        ->postJson('/api/hospital/messages/'.$thread->id.'/messages', [
            'body' => 'Please arrive at 9 AM.',
        ])
        ->assertCreated()
        ->assertJsonPath('data.sender_role', 'hospital')
        ->assertJsonPath('data.body', 'Please arrive at 9 AM.');

    $this->actingAs($staff)
        ->getJson('/api/hospital/messages/'.$thread->id)
        ->assertOk()
        ->assertJsonPath('data.id', $thread->id)
        ->assertJsonCount(2, 'data.messages')
        ->assertJsonPath('data.messages.1.sender_role', 'hospital');

    // The patient now sees the hospital reply as unread.
    $this->actingAs($patient)
        ->getJson('/api/mobile/messages/threads')
        ->assertOk()
        ->assertJsonPath('data.0.unread_count', 1);

    // Hospital staff can clear the patient's unread messages.
    $this->actingAs($staff)
        ->postJson('/api/hospital/messages/'.$thread->id.'/read')
        ->assertOk();

    $this->actingAs($staff)
        ->getJson('/api/hospital/messages')
        ->assertOk()
        ->assertJsonPath('data.0.unread_count', 0);
});

test('hospital staff cannot open another hospital conversation', function () {
    $hospital = hospitalMessageHospital('Owner Hospital');
    $owner = hospitalMessageStaff($hospital, 'owner-staff@example.com');
    $patient = hospitalMessagePatient('owner-patient@example.com');
    $booking = hospitalMessageBooking($hospital, $patient);

    $thread = MessageThread::query()->create([
        'booking_id' => $booking->id,
        'hospital_id' => $hospital->id,
        'patient_id' => $patient->id,
        'subject' => 'Private',
        'status' => 'open',
    ]);

    $otherHospital = hospitalMessageHospital('Other Hospital');
    $intruder = hospitalMessageStaff($otherHospital, 'intruder-staff@example.com');

    $this->actingAs($intruder)
        ->getJson('/api/hospital/messages/'.$thread->id)
        ->assertNotFound();

    $this->actingAs($intruder)
        ->postJson('/api/hospital/messages/'.$thread->id.'/messages', ['body' => 'Sneaky'])
        ->assertNotFound();

    $this->actingAs($owner)
        ->getJson('/api/hospital/messages')
        ->assertOk()
        ->assertJsonPath('data.0.id', $thread->id);
});

test('hospital message endpoints require an authenticated hospital user', function () {
    $this->getJson('/api/hospital/messages')->assertUnauthorized();

    $patient = hospitalMessagePatient('patient-access@example.com');
    $this->actingAs($patient)
        ->getJson('/api/hospital/messages')
        ->assertForbidden();
});
