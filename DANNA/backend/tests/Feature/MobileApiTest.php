<?php

use App\Models\Hospital;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;

uses(RefreshDatabase::class);

function patientUser(array $attributes = []): User
{
    $user = User::factory()->create([
        'password' => 'correct-horse-battery-staple',
        ...$attributes,
    ]);

    $user->forceFill([
        'role' => 'patient',
        'status' => 'active',
    ])->save();

    return $user->refresh();
}

function mobileHospital(string $name, string $status = 'approved'): Hospital
{
    $hospital = Hospital::query()->create([
        'name' => $name,
        'city' => 'Cairo',
        'governorate' => 'Cairo',
    ]);
    $hospital->forceFill(['status' => $status])->save();

    return $hospital->refresh();
}

test('mobile users can register and receive a bearer token', function () {
    $response = $this->postJson('/api/mobile/register', [
        'name' => 'Mobile Parent',
        'email' => 'parent@example.com',
        'phone' => '01000000000',
        'password' => 'correct-horse-battery-staple',
        'password_confirmation' => 'correct-horse-battery-staple',
        'preferred_language' => 'en',
        'privacy_accepted' => true,
    ]);

    $response
        ->assertCreated()
        ->assertJsonPath('data.user.role', 'patient')
        ->assertJsonPath('data.user.status', 'active')
        ->assertJsonPath('data.user.phone', '01000000000')
        ->assertJsonPath('data.user.preferred_language', 'en')
        ->assertJsonStructure(['data' => ['token', 'user']]);

    expect(User::query()->where('email', 'parent@example.com')->value('role'))->toBe('patient');
    expect($response->json('data.token'))->toBeString()->not->toBeEmpty();
});

test('mobile users can log in and access their account', function () {
    $user = patientUser([
        'email' => 'parent@example.com',
        'phone' => '01000000000',
        'preferred_language' => 'ar',
        'last_login_at' => null,
    ]);

    $login = $this->postJson('/api/mobile/login', [
        'email' => $user->email,
        'password' => 'correct-horse-battery-staple',
    ])->assertOk();

    $token = $login->json('data.token');

    $this->withToken($token)
        ->getJson('/api/mobile/user')
        ->assertOk()
        ->assertJsonPath('data.id', $user->id)
        ->assertJsonPath('data.role', 'patient')
        ->assertJsonPath('data.preferred_language', 'ar');
});

test('mobile logout revokes the current bearer token', function () {
    $user = patientUser();
    $token = $user->createToken('mobile', ['mobile'])->plainTextToken;

    $this->withToken($token)->postJson('/api/mobile/logout')->assertOk();
    expect($user->refresh()->tokens()->where('name', 'mobile')->count())->toBe(0);
});

test('mobile hospital discovery returns only approved hospitals and supports filters', function () {
    $approved = mobileHospital('Cairo Neonatal Center');
    $pending = mobileHospital('Pending Neonatal Center', 'pending_review');

    $approved->incubatorUnits()->create([
        'name' => 'Unit A',
        'total_capacity' => 4,
        'available_capacity' => 2,
        'price' => 1500,
    ]);
    $pending->incubatorUnits()->create([
        'name' => 'Unit B',
        'total_capacity' => 4,
        'available_capacity' => 4,
        'price' => 1200,
    ]);

    $this->getJson('/api/mobile/hospitals?search=neonatal&available_beds_only=1')
        ->assertOk()
        ->assertJsonPath('total', 1)
        ->assertJsonPath('data.0.id', $approved->id)
        ->assertJsonPath('data.0.available_capacity', 2)
        ->assertJsonPath('data.0.incubator_units.0.name', 'Unit A');
});

test('mobile hospital detail returns published services and incubator data', function () {
    $hospital = mobileHospital('Published Neonatal Center');
    $unit = $hospital->incubatorUnits()->create([
        'name' => 'Unit A',
        'total_capacity' => 3,
        'available_capacity' => 1,
        'price' => 1700,
    ]);
    $hospital->medicalServices()->create([
        'name' => 'Neonatal monitoring',
        'category' => 'Neonatal Monitoring',
        'short_description' => 'Continuous neonatal monitoring.',
        'service_status' => 'offered',
    ]);

    $this->getJson('/api/mobile/hospitals/'.$hospital->id)
        ->assertOk()
        ->assertJsonPath('data.id', $hospital->id)
        ->assertJsonPath('data.incubator_units.0.id', $unit->id)
        ->assertJsonPath('data.medical_services.0.name', 'Neonatal monitoring');
});

test('hospital and super admin accounts cannot use mobile authentication', function () {
    $user = User::factory()->create([
        'email' => 'admin@example.com',
        'password' => Hash::make('correct-horse-battery-staple'),
    ]);

    $this->postJson('/api/mobile/login', [
        'email' => $user->email,
        'password' => 'correct-horse-battery-staple',
    ])->assertUnprocessable();
});
