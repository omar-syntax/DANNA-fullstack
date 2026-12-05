<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class MobilePatientProfileController extends Controller
{
    public function show(Request $request): JsonResponse
    {
        $profile = $request->user()->patientProfile()->firstOrCreate([]);

        return response()->json(['data' => $profile]);
    }

    public function update(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'address' => ['sometimes', 'nullable', 'string', 'max:1000'],
            'city' => ['sometimes', 'nullable', 'string', 'max:100'],
            'governorate' => ['sometimes', 'nullable', 'string', 'max:100'],
            'emergency_contact_name' => ['sometimes', 'nullable', 'string', 'max:255'],
            'emergency_contact_phone' => ['sometimes', 'nullable', 'string', 'max:32'],
        ]);

        $profile = $request->user()->patientProfile()->updateOrCreate([], $validated);

        return response()->json(['data' => $profile->refresh()]);
    }
}
