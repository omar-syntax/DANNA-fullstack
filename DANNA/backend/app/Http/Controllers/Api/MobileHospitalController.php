<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Hospital;
use App\Support\Qualifications;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\Storage;

class MobileHospitalController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'search' => ['nullable', 'string', 'max:100'],
            'city' => ['nullable', 'string', 'max:100'],
            'governorate' => ['nullable', 'string', 'max:100'],
            'available_beds_only' => ['nullable', 'boolean'],
            'sort' => ['nullable', 'string', 'in:name,availability'],
            'page' => ['nullable', 'integer', 'min:1'],
            'per_page' => ['nullable', 'integer', 'min:1', 'max:50'],
        ]);

        $query = $this->baseQuery();
        $this->applyFilters($query, $validated);

        if (($validated['sort'] ?? 'name') === 'availability') {
            $query->orderByDesc('available_capacity_total')->orderBy('name');
        } else {
            $query->orderBy('name');
        }

        $hospitals = $query
            ->paginate((int) ($validated['per_page'] ?? 15))
            ->through(fn (Hospital $hospital): array => $this->payload($hospital));

        return response()->json($hospitals);
    }

    public function show(int $hospital): JsonResponse
    {
        $record = $this->baseQuery(true)->whereKey($hospital)->firstOrFail();

        return response()->json(['data' => $this->payload($record, true)]);
    }

    private function baseQuery(bool $detail = false): Builder
    {
        $relations = [
            'incubatorUnits' => fn ($query) => $query->orderBy('id'),
            'medicalServices' => fn ($query) => $query->where('service_status', 'offered')->orderBy('id'),
        ];

        if ($detail) {
            $relations['doctors'] = fn ($query) => $query->where('is_active', true)->orderBy('name');
            $relations['equipment'] = fn ($query) => $query->orderBy('id');
        }

        return Hospital::query()
            ->where('status', 'approved')
            ->with($relations)
            ->withSum('incubatorUnits as available_capacity_total', 'available_capacity')
            ->withSum('incubatorUnits as total_capacity_total', 'total_capacity');
    }

    private function applyFilters(Builder $query, array $validated): void
    {
        foreach (['city', 'governorate'] as $field) {
            if (! empty($validated[$field])) {
                $query->whereRaw('LOWER('.$field.') = ?', [mb_strtolower(trim($validated[$field]))]);
            }
        }

        if (! empty($validated['search'])) {
            $term = '%'.mb_strtolower(trim($validated['search'])).'%';
            $query->where(function (Builder $search) use ($term): void {
                $search
                    ->whereRaw('LOWER(name) LIKE ?', [$term])
                    ->orWhereRaw('LOWER(city) LIKE ?', [$term])
                    ->orWhereRaw('LOWER(governorate) LIKE ?', [$term]);
            });
        }

        if (! empty($validated['available_beds_only'])) {
            $query->whereHas('incubatorUnits', fn ($units) => $units->where('available_capacity', '>', 0));
        }
    }

    private function payload(Hospital $hospital, bool $detail = false): array
    {
        $units = $hospital->incubatorUnits;
        $updatedAt = $units->pluck('availability_updated_at')->filter()->max();
        $prices = $units->pluck('price')->filter(fn ($price): bool => $price !== null);

        $payload = [
            'id' => $hospital->id,
            'name' => $hospital->name,
            'city' => $hospital->city,
            'governorate' => $hospital->governorate,
            'address' => $hospital->address,
            'short_description' => $hospital->short_description,
            'overview' => $hospital->overview,
            'phone' => $hospital->phone,
            'contact_email' => $hospital->contact_email,
            'logo_url' => $hospital->logo_path ? Storage::disk('public')->url($hospital->logo_path) : null,
            'website_url' => $hospital->website_url,
            'working_hours' => $hospital->working_hours,
            'location_url' => $hospital->location_url,
            'latitude' => $hospital->latitude,
            'longitude' => $hospital->longitude,
            'total_capacity' => (int) ($hospital->total_capacity_total ?? $units->sum('total_capacity')),
            'available_capacity' => (int) ($hospital->available_capacity_total ?? $units->sum('available_capacity')),
            'lowest_price' => $prices->isNotEmpty() ? (float) $prices->min() : null,
            'availability_updated_at' => $updatedAt
                ? Carbon::parse($updatedAt)->toIso8601String()
                : null,
            'incubator_units' => $units->map(fn ($unit): array => [
                'id' => $unit->id,
                'name' => $unit->name,
                'total_capacity' => (int) $unit->total_capacity,
                'available_capacity' => (int) $unit->available_capacity,
                'price' => (float) $unit->price,
                'availability_updated_at' => $unit->availability_updated_at?->toIso8601String(),
            ])->values()->all(),
            'medical_services' => $hospital->medicalServices->map(fn ($service): array => [
                'id' => $service->id,
                'name' => $service->name,
                'category' => $service->category,
                'short_description' => $service->short_description,
                'detailed_description' => $service->detailed_description,
                'service_status' => $service->service_status,
                'operating_hours' => $service->operating_hours,
            ])->values()->all(),
        ];

        if ($detail) {
            $payload['doctors'] = $hospital->doctors->map(fn ($doctor): array => [
                'id' => $doctor->id,
                'name' => $doctor->name,
                'specialty' => $doctor->specialty,
                'qualifications' => Qualifications::parse($doctor->qualifications),
                'biography' => $doctor->biography,
                'phone' => $doctor->phone,
                'email' => $doctor->email,
                'image_url' => $doctor->image_url,
            ])->values()->all();
            $payload['equipment'] = $hospital->equipment->map(fn ($equipment): array => [
                'id' => $equipment->id,
                'name' => $equipment->name,
                'quantity' => (int) $equipment->quantity,
                'tracking_mode' => $equipment->tracking_mode,
                'operational_status' => $equipment->operational_status,
                'availability_status' => $equipment->availability_status,
                'availability_reported_at' => $equipment->availability_reported_at?->toIso8601String(),
            ])->values()->all();
        }

        return $payload;
    }
}
