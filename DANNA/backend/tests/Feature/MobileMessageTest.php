<?php

use App\Models\Hospital;
use App\Models\IncubatorBooking;
use App\Models\Message;
use App\Models\MessageThread;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;

uses(RefreshDatabase::class);

function messageTestUser(string $email = 'messages-patient@example.com'): User
{
    $user = User::factory()->create(['email' => $email]);
    $user->forceFill(['role' => 'patient', 'status' => 'active'])->save();

    return $user->refresh();
}

function messageTestBooking(User $user): IncubatorBooking
{
    $hospital = Hospital::query()->create([
        'name' => 'Messages Hospital',
        'city' => 'Cairo',
    ]);
    $hospital->forceFill(['status' => 'approved'])->save();

    $unit = $hospital->incubatorUnits()->create([
        'name' => 'Unit M',
        'total_capacity' => 4,
        'available_capacity' => 2,
        'price' => 1500,
    ]);

    return $hospital->incubatorBookings()->create([
        'user_id' => $user->id,
        'incubator_unit_id' => $unit->id,
        'incubator_unit_name' => $unit->name,
        'unit_price' => $unit->price,
        'customer_name' => 'Parent',
        'customer_phone' => '01000000000',
        'status' => 'accepted',
        'booking_reference' => 'DANNA-MSG-'.strtoupper(bin2hex(random_bytes(3))),
        'requested_quantity' => 1,
    ]);
}

test('a patient can start and use a conversation about an accepted booking', function () {
    $user = messageTestUser();
    $booking = messageTestBooking($user);
    $token = $user->createToken('mobile', ['mobile'])->plainTextToken;

    $create = $this->withToken($token)
        ->postJson('/api/mobile/messages/threads', [
            'booking_id' => $booking->id,
            'subject' => 'Question about admission',
        ])
        ->assertCreated()
        ->assertJsonPath('data.booking_id', $booking->id)
        ->assertJsonPath('data.hospital.id', $booking->hospital_id)
        ->assertJsonPath('data.hospital.name', 'Messages Hospital')
        ->assertJsonPath('data.subject', 'Question about admission')
        ->assertJsonPath('data.booking.booking_reference', $booking->booking_reference);

    $threadId = $create->json('data.id');

    $this->withToken($token)
        ->postJson('/api/mobile/messages/threads/'.$threadId.'/messages', [
            'body' => 'When should we arrive?',
        ])
        ->assertCreated()
        ->assertJsonPath('data.thread_id', $threadId)
        ->assertJsonPath('data.sender_role', 'patient')
        ->assertJsonPath('data.body', 'When should we arrive?');

    $this->withToken($token)
        ->getJson('/api/mobile/messages/threads/'.$threadId)
        ->assertOk()
        ->assertJsonPath('data.id', $threadId)
        ->assertJsonPath('data.messages.0.body', 'When should we arrive?');

    $this->withToken($token)
        ->getJson('/api/mobile/messages/threads')
        ->assertOk()
        ->assertJsonPath('data.0.id', $threadId);

    // Starting a second conversation for the same booking is idempotent.
    $this->withToken($token)
        ->postJson('/api/mobile/messages/threads', ['booking_id' => $booking->id])
        ->assertOk()
        ->assertJsonPath('data.id', $threadId);
});

test('a patient cannot start a conversation about someone else’s booking', function () {
    $owner = messageTestUser('owner@example.com');
    $other = messageTestUser('intruder@example.com');
    $booking = messageTestBooking($owner);
    $token = $other->createToken('mobile', ['mobile'])->plainTextToken;

    $this->withToken($token)
        ->postJson('/api/mobile/messages/threads', ['booking_id' => $booking->id])
        ->assertUnprocessable()
        ->assertJsonValidationErrors('booking_id');
});

test('hospital replies count as unread until the patient marks them read', function () {
    $user = messageTestUser();
    $booking = messageTestBooking($user);
    $token = $user->createToken('mobile', ['mobile'])->plainTextToken;

    $thread = MessageThread::query()->create([
        'booking_id' => $booking->id,
        'hospital_id' => $booking->hospital_id,
        'patient_id' => $user->id,
        'subject' => 'Reply check',
        'status' => 'open',
    ]);
    Message::query()->create([
        'thread_id' => $thread->id,
        'sender_id' => null,
        'sender_role' => 'hospital',
        'body' => 'Please bring the discharge summary.',
        'is_read' => false,
    ]);

    $this->withToken($token)
        ->getJson('/api/mobile/messages/threads')
        ->assertOk()
        ->assertJsonPath('data.0.unread_count', 1);

    $this->withToken($token)
        ->postJson('/api/mobile/messages/threads/'.$thread->id.'/read')
        ->assertOk();

    $this->withToken($token)
        ->getJson('/api/mobile/messages/threads')
        ->assertOk()
        ->assertJsonPath('data.0.unread_count', 0);
});
