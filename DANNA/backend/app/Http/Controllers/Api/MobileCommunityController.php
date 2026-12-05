<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\CommunityPost;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class MobileCommunityController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $posts = $this->queryForUser($request->user()->id)
            ->latest('id')
            ->paginate(20)
            ->through(fn (CommunityPost $post): array => $this->payload($post));

        return response()->json($posts);
    }

    public function show(Request $request, int $post): JsonResponse
    {
        $record = $this->queryForUser($request->user()->id)->findOrFail($post);

        return response()->json(['data' => $this->payload($record)]);
    }

    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'topic' => ['required', 'string', 'in:newborn_care,feeding,sleep,hospitals,tips'],
            'body' => ['required', 'string', 'min:1', 'max:5000'],
        ]);

        $post = $request->user()->communityPosts()->create([
            'topic' => $validated['topic'],
            'body' => trim($validated['body']),
        ]);

        return response()->json([
            'data' => $this->payload(
                $this->queryForUser($request->user()->id)->findOrFail($post->id),
            ),
        ], 201);
    }

    public function comment(Request $request, int $post): JsonResponse
    {
        $validated = $request->validate([
            'body' => ['required', 'string', 'min:1', 'max:2000'],
        ]);

        $record = CommunityPost::query()->findOrFail($post);
        $record->comments()->create([
            'user_id' => $request->user()->id,
            'body' => trim($validated['body']),
        ]);

        return response()->json([
            'data' => $this->payload(
                $this->queryForUser($request->user()->id)->findOrFail($record->id),
            ),
        ]);
    }

    public function toggleLike(Request $request, int $post): JsonResponse
    {
        $record = CommunityPost::query()->findOrFail($post);
        $like = $record->likes()->where('user_id', $request->user()->id)->first();

        DB::transaction(function () use ($like, $record, $request): void {
            if ($like) {
                $like->delete();
            } else {
                $record->likes()->create(['user_id' => $request->user()->id]);
            }
        });

        return response()->json([
            'data' => $this->payload(
                $this->queryForUser($request->user()->id)->findOrFail($record->id),
            ),
        ]);
    }

    /**
     * Base query for a post payload, eager loading everything the payload
     * exposes so listing N posts does not run N extra `likes` queries.
     */
    private function queryForUser(int $userId): Builder
    {
        return CommunityPost::query()
            ->with(['user:id,name', 'comments.user:id,name'])
            ->withCount('likes')
            ->withExists(['likes as liked' => fn ($query) => $query->where('user_id', $userId)]);
    }

    private function payload(CommunityPost $post): array
    {
        return [
            'id' => $post->id,
            'topic' => $post->topic,
            'body' => $post->body,
            'created_at' => $post->created_at,
            'author' => [
                'id' => $post->user?->id,
                'name' => $post->user?->name,
            ],
            'likes' => (int) ($post->likes_count ?? 0),
            'liked' => (bool) ($post->liked ?? false),
            'comments' => $post->comments->map(fn ($comment): array => [
                'id' => $comment->id,
                'body' => $comment->body,
                'author' => [
                    'id' => $comment->user?->id,
                    'name' => $comment->user?->name,
                ],
            ])->values()->all(),
        ];
    }
}
