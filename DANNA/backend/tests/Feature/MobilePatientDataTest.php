<?php

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;

uses(RefreshDatabase::class);

function mobilePatientDataUser(): User
{
    $user = User::factory()->create([
        'email' => 'patient-data@example.com',
        'password' => 'correct-horse-battery-staple',
    ]);

    $user->forceFill([
        'role' => 'patient',
        'status' => 'active',
    ])->save();

    return $user->refresh();
}

test('a mobile patient can read and update their profile', function () {
    $user = mobilePatientDataUser();
    $token = $user->createToken('mobile', ['mobile'])->plainTextToken;

    $this->withToken($token)
        ->getJson('/api/mobile/patient-profile')
        ->assertOk()
        ->assertJsonPath('data.user_id', $user->id);

    $this->withToken($token)
        ->patchJson('/api/mobile/patient-profile', [
            'address' => '12 Nile Street',
            'city' => 'Cairo',
            'governorate' => 'Cairo',
            'emergency_contact_name' => 'Parent Contact',
            'emergency_contact_phone' => '01000000000',
        ])
        ->assertOk()
        ->assertJsonPath('data.address', '12 Nile Street')
        ->assertJsonPath('data.emergency_contact_phone', '01000000000');
});

test('a mobile patient can manage only their own newborn profiles', function () {
    $owner = mobilePatientDataUser();
    $other = User::factory()->create([
        'email' => 'other-patient@example.com',
        'password' => 'correct-horse-battery-staple',
    ]);
    $other->forceFill(['role' => 'patient', 'status' => 'active'])->save();

    $token = $owner->createToken('mobile', ['mobile'])->plainTextToken;
    $otherNewborn = $other->newborns()->create([
        'full_name' => 'Other Baby',
        'date_of_birth' => '2026-01-01',
    ]);

    $create = $this->withToken($token)
        ->postJson('/api/mobile/newborns', [
            'full_name' => 'Baby One',
            'date_of_birth' => '2026-01-02',
            'gender' => 'female',
            'required_care_details' => 'Incubator monitoring',
        ])
        ->assertCreated()
        ->assertJsonPath('data.full_name', 'Baby One');

    $newbornId = $create->json('data.id');

    $this->withToken($token)
        ->getJson('/api/mobile/newborns')
        ->assertOk()
        ->assertJsonCount(1, 'data')
        ->assertJsonPath('data.0.id', $newbornId);

    $this->withToken($token)
        ->getJson('/api/mobile/newborns/'.$otherNewborn->id)
        ->assertNotFound();

    $this->withToken($token)
        ->patchJson('/api/mobile/newborns/'.$newbornId, [
            'current_location' => 'Cairo hospital',
        ])
        ->assertOk()
        ->assertJsonPath('data.current_location', 'Cairo hospital');

    $this->withToken($token)
        ->deleteJson('/api/mobile/newborns/'.$newbornId)
        ->assertOk();

    $this->assertDatabaseMissing('newborns', ['id' => $newbornId]);
});

test('newborn creation rejects a future date of birth', function () {
    $user = mobilePatientDataUser();
    $token = $user->createToken('mobile', ['mobile'])->plainTextToken;

    $this->withToken($token)
        ->postJson('/api/mobile/newborns', [
            'full_name' => 'Future Baby',
            'date_of_birth' => now()->addDay()->toDateString(),
        ])
        ->assertUnprocessable()
        ->assertJsonValidationErrors('date_of_birth');
});
