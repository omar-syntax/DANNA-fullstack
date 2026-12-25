<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Article;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;

class PublicArticleController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'page' => ['nullable', 'integer', 'min:1'],
            'per_page' => ['nullable', 'integer', 'min:1', 'max:50'],
        ]);

        $articles = $this->publishedQuery()
            ->orderByDesc('published_at')
            ->orderByDesc('id')
            ->paginate((int) ($validated['per_page'] ?? 12))
            ->through(fn (Article $article): array => $article->publicPayload());

        return response()->json($articles);
    }

    public function show(string $article): JsonResponse
    {
        $record = $this->publishedQuery()
            ->where('slug', $article)
            ->firstOrFail();

        return response()->json(['data' => $record->publicPayload()]);
    }

    private function publishedQuery(): Builder
    {
        return Article::query()
            ->where('status', 'published')
            ->whereNotNull('published_at')
            ->where('published_at', '<=', Carbon::now())
            ->with([
                'doctor:id,name,specialty',
                'sourceHospital:id,name,city',
            ]);
    }
}
