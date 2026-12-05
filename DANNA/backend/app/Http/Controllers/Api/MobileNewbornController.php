<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Newborn;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class MobileNewbornController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        return response()->json([
            'data' => $request->user()->newborns()->latest('id')->get(),
        ]);
    }

    public function show(Request $request, int $newborn): JsonResponse
    {
        return response()->json([
            'data' => $this->ownedNewborn($request, $newborn),
        ]);
    }

    public function store(Request $request): JsonResponse
    {
        $newborn = $request->user()->newborns()->create($this->validatedData($request));

        return response()->json(['data' => $newborn], 201);
    }

    public function update(Request $request, int $newborn): JsonResponse
    {
        $record = $this->ownedNewborn($request, $newborn);
        $record->fill($this->validatedData($request, true))->save();

        return response()->json(['data' => $record->refresh()]);
    }

    public function destroy(Request $request, int $newborn): JsonResponse
    {
        $this->ownedNewborn($request, $newborn)->delete();

        return response()->json(['message' => 'Newborn profile deleted.']);
    }

    private function ownedNewborn(Request $request, int $newborn): Newborn
    {
        return $request->user()->newborns()->findOrFail($newborn);
    }

    private function validatedData(Request $request, bool $partial = false): array
    {
        $required = $partial ? 'sometimes' : 'required';

        return $request->validate([
            'full_name' => [$required, 'string', 'max:255'],
            'date_of_birth' => ['sometimes', 'nullable', 'date', 'before_or_equal:today'],
            'gender' => ['sometimes', 'nullable', 'string', 'max:32'],
            'medical_notes' => ['sometimes', 'nullable', 'string', 'max:5000'],
            'required_care_details' => ['sometimes', 'nullable', 'string', 'max:5000'],
            'current_location' => ['sometimes', 'nullable', 'string', 'max:255'],
        ]);
    }
}
