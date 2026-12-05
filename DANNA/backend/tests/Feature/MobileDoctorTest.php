<?php

use App\Models\Doctor;
use App\Models\Hospital;
use Illuminate\Foundation\Testing\RefreshDatabase;

uses(RefreshDatabase::class);

test('mobile doctor directory exposes active doctors at approved hospitals only', function () {
    $approved = Hospital::query()->create(['name' => 'Approved Hospital', 'city' => 'Cairo']);
    $approved->forceFill(['status' => 'approved'])->save();
    $pending = Hospital::query()->create(['name' => 'Pending Hospital', 'city' => 'Cairo']);

    $doctor = Doctor::query()->create([
        'hospital_id' => $approved->id,
        'name' => 'Dr. Real Doctor',
        'specialty' => 'Neonatology',
        'qualifications' => 'MD, Pediatrics; Fellowship in Neonatology',
        'biography' => 'Neonatal specialist',
        'is_active' => true,
    ]);
    Doctor::query()->create([
        'hospital_id' => $pending->id,
        'name' => 'Hidden Doctor',
        'specialty' => 'Pediatrics',
        'is_active' => true,
    ]);

    $this->getJson('/api/mobile/doctors?search=real')
        ->assertOk()
        ->assertJsonPath('total', 1)
        ->assertJsonPath('data.0.id', $doctor->id)
        ->assertJsonPath('data.0.hospital.name', 'Approved Hospital')
        ->assertJsonPath('data.0.qualifications', [
            ['en' => 'MD, Pediatrics', 'ar' => 'MD, Pediatrics'],
            ['en' => 'Fellowship in Neonatology', 'ar' => 'Fellowship in Neonatology'],
        ]);
});

test('mobile doctor directory decodes JSON encoded bilingual qualifications', function () {
    $hospital = Hospital::query()->create(['name' => 'Bilingual Hospital', 'city' => 'Cairo']);
    $hospital->forceFill(['status' => 'approved'])->save();

    $doctor = Doctor::query()->create([
        'hospital_id' => $hospital->id,
        'name' => 'Dr. Bilingual',
        'specialty' => 'Neonatology',
        'qualifications' => json_encode([
            ['en' => 'MD, Neonatology', 'ar' => 'دكتوراه في طب حديثي الولادة'],
            ['en' => 'NICU consultant', 'ar' => 'استشاري رعاية مركزة للأطفال'],
        ], JSON_UNESCAPED_UNICODE),
        'biography' => 'Bilingual specialist',
        'is_active' => true,
    ]);

    $this->getJson('/api/mobile/doctors/'.$doctor->id)
        ->assertOk()
        ->assertJsonPath('data.qualifications', [
            ['en' => 'MD, Neonatology', 'ar' => 'دكتوراه في طب حديثي الولادة'],
            ['en' => 'NICU consultant', 'ar' => 'استشاري رعاية مركزة للأطفال'],
        ]);
});
