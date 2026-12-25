<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Article;
use App\Models\Doctor;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\Validator;
use Illuminate\Validation\Rule;
use Illuminate\Validation\ValidationException;

class AdminArticleController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'search' => ['nullable', 'string', 'max:100'],
            'status' => ['nullable', Rule::in(['draft', 'published'])],
            'page' => ['nullable', 'integer', 'min:1'],
            'per_page' => ['nullable', 'integer', 'min:1', 'max:50'],
        ]);

        $query = $this->scopedQuery($request->user())
            ->with([
                'doctor:id,name,specialty,hospital_id',
                'sourceHospital:id,name,city',
            ])
            ->orderByDesc('created_at')
            ->orderByDesc('id');

        if (! empty($validated['status'])) {
            $query->where('status', $validated['status']);
        }

        if (! empty($validated['search'])) {
            $term = '%'.mb_strtolower(trim($validated['search'])).'%';
            $query->where(function (Builder $search) use ($term): void {
                $search
                    ->whereRaw('LOWER(title) LIKE ?', [$term])
                    ->orWhereRaw('LOWER(excerpt) LIKE ?', [$term])
                    ->orWhereRaw('LOWER(body) LIKE ?', [$term]);
            });
        }

        $articles = $query
            ->paginate((int) ($validated['per_page'] ?? 15))
            ->through(fn (Article $article): array => $this->adminPayload($article));

        return response()->json(['data' => $articles]);
    }

    public function store(Request $request): JsonResponse
    {
        $validated = $this->validatedData($request);
        $data = $this->normaliseData($validated);
        if ($request->user()->role === 'hospital_admin') {
            $data['hospital_id'] = $request->user()->hospital_id;
        }
        $data['created_by'] = $request->user()->id;
        $data['published_at'] = $data['status'] === 'published' ? Carbon::now() : null;

        $article = Article::query()->create($data);

        return response()->json([
            'message' => 'Article created.',
            'data' => $this->adminPayload($article->load($this->relations())),
        ], 201);
    }

    public function show(Request $request, int $article): JsonResponse
    {
        $record = $this->findScoped($request, $article);

        return response()->json(['data' => $this->adminPayload($record->load($this->relations()))]);
    }

    public function update(Request $request, int $article): JsonResponse
    {
        $record = $this->findScoped($request, $article);
        $validated = $this->validatedData($request, $record);
        $data = $this->normaliseData($validated, $record);

        if (array_key_exists('status', $data)) {
            $data['published_at'] = $data['status'] === 'published' ? Carbon::now() : null;
        }

        $record->fill($data)->save();

        return response()->json([
            'message' => 'Article updated.',
            'data' => $this->adminPayload($record->refresh()->load($this->relations())),
        ]);
    }

    public function updatePublication(Request $request, int $article): JsonResponse
    {
        $record = $this->findScoped($request, $article);
        $validated = $request->validate([
            'status' => ['required', Rule::in(['draft', 'published'])],
        ]);

        $record->forceFill([
            'status' => $validated['status'],
            'published_at' => $validated['status'] === 'published' ? Carbon::now() : null,
        ])->save();

        return response()->json([
            'message' => $record->status === 'published' ? 'Article published.' : 'Article unpublished.',
            'data' => $this->adminPayload($record->refresh()->load($this->relations())),
        ]);
    }

    public function destroy(Request $request, int $article): JsonResponse
    {
        $record = $this->findScoped($request, $article);
        $record->delete();

        return response()->json(['message' => 'Article deleted.']);
    }

    private function validatedData(Request $request, ?Article $article = null): array
    {
        $user = $request->user();
        $hospitalId = $user->role === 'hospital_admin' ? $user->hospital_id : null;
        $doctorRule = ['sometimes', 'nullable', 'integer', 'exists:doctors,id'];

        if ($hospitalId) {
            $doctorRule = [
                'sometimes',
                'nullable',
                'integer',
                Rule::exists('doctors', 'id')->where('hospital_id', $hospitalId),
            ];
        }

        $validator = Validator::make($request->all(), [
            'title' => [$article ? 'sometimes' : 'required', 'string', 'max:255'],
            'excerpt' => ['sometimes', 'nullable', 'string', 'max:1000'],
            'body' => [$article ? 'sometimes' : 'required', 'string', 'max:100000'],
            'hospital_id' => $user->role === 'hospital_admin'
                ? ['prohibited']
                : ['sometimes', 'nullable', 'integer', 'exists:hospitals,id'],
            'doctor_id' => $doctorRule,
            'status' => ['sometimes', Rule::in(['draft', 'published'])],
            'slug' => ['prohibited'],
            'published_at' => ['prohibited'],
        ]);

        $validated = $validator->validate();
        $this->validateSource($validated, $user->role === 'hospital_admin' ? $hospitalId : null, $article);

        return $validated;
    }

    private function validateSource(array $validated, ?int $managedHospitalId, ?Article $article): void
    {
        $hospitalId = $managedHospitalId ?? ($validated['hospital_id'] ?? $article?->hospital_id);
        $doctorId = array_key_exists('doctor_id', $validated) ? $validated['doctor_id'] : $article?->doctor_id;

        if (! $hospitalId && ! $doctorId) {
            throw ValidationException::withMessages([
                'hospital_id' => ['Select a source hospital or doctor.'],
            ]);
        }

        if (! $doctorId) {
            return;
        }

        $doctor = Doctor::query()->select(['id', 'hospital_id'])->find($doctorId);
        if (! $doctor?->hospital_id || ($hospitalId && $doctor->hospital_id !== (int) $hospitalId)) {
            throw ValidationException::withMessages([
                'doctor_id' => ['The selected doctor must belong to the selected hospital.'],
            ]);
        }
    }

    private function normaliseData(array $validated, ?Article $article = null): array
    {
        $data = array_intersect_key($validated, array_flip([
            'title',
            'excerpt',
            'body',
            'hospital_id',
            'doctor_id',
            'status',
        ]));

        foreach (['title', 'excerpt', 'body'] as $field) {
            if (array_key_exists($field, $data) && is_string($data[$field])) {
                $data[$field] = trim($data[$field]);
            }
        }

        if (array_key_exists('hospital_id', $data) && $data['hospital_id'] === null && ! empty($data['doctor_id'])) {
            $data['hospital_id'] = Doctor::query()->whereKey($data['doctor_id'])->value('hospital_id');
        }

        if ($article && ! array_key_exists('hospital_id', $data)) {
            $data['hospital_id'] = $article->hospital_id;
        }

        if ($article && ! array_key_exists('doctor_id', $data)) {
            $data['doctor_id'] = $article->doctor_id;
        }

        return $data;
    }

    private function scopedQuery($user): Builder
    {
        return Article::query()
            ->when(
                $user->role === 'hospital_admin',
                fn (Builder $query): Builder => $query->where('hospital_id', $user->hospital_id)
            );
    }

    private function findScoped(Request $request, int $article): Article
    {
        return $this->scopedQuery($request->user())
            ->whereKey($article)
            ->firstOrFail();
    }

    private function relations(): array
    {
        return [
            'doctor:id,name,specialty,hospital_id',
            'sourceHospital:id,name,city',
        ];
    }

    private function adminPayload(Article $article): array
    {
        return [
            'id' => $article->id,
            'title' => $article->title,
            'slug' => $article->slug,
            'excerpt' => $article->excerpt,
            'body' => $article->body,
            'doctor' => $article->doctor?->only(['id', 'name', 'specialty', 'hospital_id']),
            'hospital' => $article->sourceHospital?->only(['id', 'name', 'city']),
            'status' => $article->status,
            'published_at' => $article->published_at?->toISOString(),
            'created_at' => $article->created_at?->toISOString(),
            'updated_at' => $article->updated_at?->toISOString(),
        ];
    }
}
