<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Doctor;
use App\Support\Qualifications;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class MobileDoctorController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'search' => ['nullable', 'string', 'max:100'],
            'specialty' => ['nullable', 'string', 'max:120'],
            'hospital_id' => ['nullable', 'integer', 'exists:hospitals,id'],
            'page' => ['nullable', 'integer', 'min:1'],
            'per_page' => ['nullable', 'integer', 'min:1', 'max:50'],
        ]);

        $query = Doctor::query()
            ->where('is_active', true)
            ->whereHas('hospital', fn (Builder $hospital): Builder => $hospital->where('status', 'approved'))
            ->with('hospital:id,name,city')
            ->orderBy('name');

        if (! empty($validated['hospital_id'])) {
            $query->where('hospital_id', $validated['hospital_id']);
        }

        if (! empty($validated['specialty'])) {
            $query->whereRaw('LOWER(specialty) = ?', [mb_strtolower(trim($validated['specialty']))]);
        }

        if (! empty($validated['search'])) {
            $term = '%'.mb_strtolower(trim($validated['search'])).'%';
            $query->where(function (Builder $search) use ($term): void {
                $search
                    ->whereRaw('LOWER(name) LIKE ?', [$term])
                    ->orWhereRaw('LOWER(specialty) LIKE ?', [$term])
                    ->orWhereRaw('LOWER(biography) LIKE ?', [$term]);
            });
        }

        $doctors = $query
            ->paginate((int) ($validated['per_page'] ?? 15))
            ->through(fn (Doctor $doctor): array => $this->payload($doctor));

        return response()->json($doctors);
    }

    public function show(int $doctor): JsonResponse
    {
        $record = Doctor::query()
            ->where('is_active', true)
            ->whereHas('hospital', fn (Builder $hospital): Builder => $hospital->where('status', 'approved'))
            ->with('hospital:id,name,city')
            ->findOrFail($doctor);

        return response()->json(['data' => $this->payload($record)]);
    }

    private function payload(Doctor $doctor): array
    {
        return [
            'id' => $doctor->id,
            'name' => $doctor->name,
            'specialty' => $doctor->specialty,
            'qualifications' => Qualifications::parse($doctor->qualifications),
            'biography' => $doctor->biography,
            'phone' => $doctor->phone,
            'email' => $doctor->email,
            'image_url' => $doctor->image_url,
            'hospital' => $doctor->hospital?->only(['id', 'name', 'city']),
        ];
    }
}
