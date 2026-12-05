<?php

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;

uses(RefreshDatabase::class);

function communityPatient(): User
{
    $user = User::factory()->create(['email' => 'community@example.com']);
    $user->forceFill(['role' => 'patient', 'status' => 'active'])->save();

    return $user->refresh();
}

test('patients can list community posts with author, likes, and comments', function () {
    $viewer = communityPatient();
    $author = User::factory()->create(['name' => 'Other Parent']);
    $author->forceFill(['role' => 'patient', 'status' => 'active'])->save();

    $post = $author->communityPosts()->create([
        'topic' => 'feeding',
        'body' => 'Any feeding tips?',
    ]);
    $post->comments()->create(['user_id' => $viewer->id, 'body' => 'Yes, keep going']);
    $post->likes()->create(['user_id' => $viewer->id]);

    $token = $viewer->createToken('mobile', ['mobile'])->plainTextToken;

    $this->withToken($token)
        ->getJson('/api/mobile/community/posts')
        ->assertOk()
        ->assertJsonPath('data.0.author.name', 'Other Parent')
        ->assertJsonPath('data.0.body', 'Any feeding tips?')
        ->assertJsonPath('data.0.likes', 1)
        ->assertJsonPath('data.0.liked', true)
        ->assertJsonPath('data.0.comments.0.body', 'Yes, keep going');
});

test('patients can create, comment on, and like community posts', function () {
    $user = communityPatient();
    $token = $user->createToken('mobile', ['mobile'])->plainTextToken;

    $create = $this->withToken($token)
        ->postJson('/api/mobile/community/posts', [
            'topic' => 'sleep',
            'body' => 'Real community question',
        ])
        ->assertCreated()
        ->assertJsonPath('data.body', 'Real community question')
        ->assertJsonPath('data.author.name', $user->name);

    $postId = $create->json('data.id');

    $this->withToken($token)
        ->postJson('/api/mobile/community/posts/'.$postId.'/comments', ['body' => 'Helpful reply'])
        ->assertOk()
        ->assertJsonPath('data.comments.0.body', 'Helpful reply');

    $this->withToken($token)
        ->postJson('/api/mobile/community/posts/'.$postId.'/like')
        ->assertOk()
        ->assertJsonPath('data.liked', true)
        ->assertJsonPath('data.likes', 1);
});
