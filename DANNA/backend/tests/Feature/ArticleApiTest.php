<?php

use App\Models\Article;
use App\Models\Doctor;
use App\Models\Hospital;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Carbon;

uses(RefreshDatabase::class);

function articleHospital(string $name): Hospital
{
    $hospital = Hospital::query()->create([
        'name' => $name,
        'city' => 'Cairo',
    ]);
    $hospital->forceFill(['status' => 'approved'])->save();

    return $hospital;
}

function articleUser(string $role, ?Hospital $hospital = null, string $email = 'article-user@example.test'): User
{
    $user = User::query()->create([
        'name' => ucfirst(str_replace('_', ' ', $role)),
        'email' => $email,
        'password' => 'correct-horse-battery-staple',
    ]);
    $user->forceFill(['role' => $role, 'status' => 'active', 'hospital_id' => $hospital?->id])->save();

    return $user;
}

function articleDoctor(Hospital $hospital, string $name = 'Dr. Lina Hassan'): Doctor
{
    return Doctor::query()->create([
        'name' => $name,
        'specialty' => 'Neonatology',
        'hospital_id' => $hospital->id,
        'is_active' => true,
    ]);
}

function articlePayload(Hospital $hospital, ?Doctor $doctor = null, array $overrides = []): array
{
    return array_merge([
        'title' => 'Newborn feeding after discharge',
        'excerpt' => 'Practical guidance for families.',
        'body' => "Offer feeds regularly.\n\nCall your care team if feeding changes.",
        'hospital_id' => $hospital->id,
        'doctor_id' => $doctor?->id,
        'status' => 'draft',
    ], $overrides);
}

test('public article list and detail expose only current publications', function () {
    Carbon::setTestNow('2026-01-10 12:00:00');
    $hospital = articleHospital('Public Article Hospital');
    $published = Article::query()->create([
        ...articlePayload($hospital),
        'status' => 'published',
        'published_at' => Carbon::parse('2026-01-10 11:00:00'),
    ]);
    Article::query()->create([
        ...articlePayload($hospital, null, ['title' => 'Draft article']),
        'status' => 'draft',
    ]);
    Article::query()->create([
        ...articlePayload($hospital, null, ['title' => 'Future article']),
        'status' => 'published',
        'published_at' => Carbon::parse('2026-01-11 11:00:00'),
    ]);

    $this->getJson('/api/public/articles')
        ->assertOk()
        ->assertJsonCount(1, 'data')
        ->assertJsonPath('data.0.slug', $published->slug)
        ->assertJsonMissingPath('data.0.created_by');

    $this->getJson("/api/public/articles/{$published->slug}")
        ->assertOk()
        ->assertJsonPath('data.title', $published->title)
        ->assertJsonPath('data.public_url', "http://127.0.0.1:5173/articles/{$published->slug}")
        ->assertJsonMissingPath('data.status');

    $this->getJson('/api/public/articles/draft-article')->assertNotFound();
    $this->getJson('/api/public/articles/future-article')->assertNotFound();
});

test('article slugs are stable and receive deterministic collision suffixes', function () {
    $hospital = articleHospital('Slug Hospital');
    $first = Article::query()->create([...articlePayload($hospital)]);
    $second = Article::query()->create([...articlePayload($hospital)]);

    expect($first->slug)->toBe('newborn-feeding-after-discharge');
    expect($second->slug)->toBe('newborn-feeding-after-discharge-2');

    $first->update(['title' => 'Renamed article']);
    expect($first->fresh()->slug)->toBe('newborn-feeding-after-discharge');
});

test('super admin can manage and publish articles', function () {
    $admin = articleUser('super_admin', null, 'article-super-admin@example.test');
    $hospital = articleHospital('Super Admin Hospital');
    $doctor = articleDoctor($hospital);

    $created = $this->actingAs($admin)
        ->postJson('/api/admin/articles', articlePayload($hospital, $doctor))
        ->assertCreated()
        ->assertJsonPath('data.status', 'draft');
    $articleId = $created->json('data.id');

    $this->actingAs($admin)
        ->patchJson("/api/admin/articles/{$articleId}", ['title' => 'Updated title'])
        ->assertOk()
        ->assertJsonPath('data.slug', 'newborn-feeding-after-discharge');

    $this->actingAs($admin)
        ->patchJson("/api/admin/articles/{$articleId}/publication", ['status' => 'published'])
        ->assertOk()
        ->assertJsonPath('data.status', 'published')
        ->assertJsonPath('data.published_at', fn ($value) => $value !== null);

    $this->actingAs($admin)
        ->getJson('/api/admin/articles')
        ->assertOk()
        ->assertJsonPath('data.data.0.id', $articleId);

    $this->actingAs($admin)
        ->deleteJson("/api/admin/articles/{$articleId}")
        ->assertOk();
    $this->assertDatabaseMissing('articles', ['id' => $articleId]);
});

test('hospital admin is scoped to its hospital and cannot assign another doctor', function () {
    $hospital = articleHospital('Managed Hospital');
    $otherHospital = articleHospital('Other Hospital');
    $doctor = articleDoctor($hospital);
    $otherDoctor = articleDoctor($otherHospital, 'Dr. Other Hospital');
    $admin = articleUser('hospital_admin', $hospital, 'managed-article-admin@example.test');

    $payload = articlePayload($hospital, $doctor);
    unset($payload['hospital_id']);
    $created = $this->actingAs($admin)
        ->postJson('/api/hospital/articles', $payload)
        ->assertCreated();
    $articleId = $created->json('data.id');

    $this->actingAs($admin)
        ->getJson('/api/hospital/articles')
        ->assertOk()
        ->assertJsonPath('data.data.0.id', $articleId);

    $this->actingAs($admin)
        ->postJson('/api/hospital/articles', articlePayload($hospital, $otherDoctor))
        ->assertUnprocessable()
        ->assertJsonValidationErrors(['doctor_id']);

    $this->actingAs($admin)
        ->getJson('/api/hospital/articles/'.Article::query()->create(articlePayload($otherHospital))->id)
        ->assertNotFound();
});

test('hospital staff inactive accounts and unauthenticated users cannot manage articles', function () {
    $hospital = articleHospital('Access Hospital');
    $staff = articleUser('hospital_staff', $hospital, 'article-staff@example.test');
    $inactive = articleUser('hospital_admin', $hospital, 'inactive-article-admin@example.test');
    $inactive->forceFill(['status' => 'suspended'])->save();

    $this->getJson('/api/public/articles')->assertOk();
    $this->getJson('/api/admin/articles')->assertUnauthorized();

    $this->actingAs($staff)
        ->getJson('/api/hospital/articles')
        ->assertForbidden();

    $this->actingAs($inactive)
        ->getJson('/api/hospital/articles')
        ->assertForbidden();
});

test('article source relations are required and must belong together', function () {
    $admin = articleUser('super_admin', null, 'article-validation-admin@example.test');
    $hospital = articleHospital('Validation Hospital');
    $otherHospital = articleHospital('Validation Other Hospital');
    $doctor = articleDoctor($otherHospital);

    $this->actingAs($admin)
        ->postJson('/api/admin/articles', articlePayload($hospital, null, ['hospital_id' => null]))
        ->assertUnprocessable()
        ->assertJsonValidationErrors(['hospital_id']);

    $this->actingAs($admin)
        ->postJson('/api/admin/articles', articlePayload($hospital, $doctor))
        ->assertUnprocessable()
        ->assertJsonValidationErrors(['doctor_id']);
});
