<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        if (! Schema::hasTable('community_posts')) {
            Schema::create('community_posts', function (Blueprint $table): void {
                $table->id();
                $table->foreignId('user_id')->constrained()->cascadeOnDelete();
                $table->string('topic', 40);
                $table->text('body');
                $table->timestamps();
                $table->index(['topic', 'created_at'], 'community_posts_topic_created_idx');
                $table->index(['user_id', 'created_at'], 'community_posts_user_created_idx');
            });
        }

        if (! Schema::hasTable('community_comments')) {
            Schema::create('community_comments', function (Blueprint $table): void {
                $table->id();
                $table->foreignId('post_id')->constrained('community_posts')->cascadeOnDelete();
                $table->foreignId('user_id')->constrained()->cascadeOnDelete();
                $table->text('body');
                $table->timestamps();
                $table->index(['post_id', 'created_at'], 'community_comments_post_created_idx');
            });
        }

        if (! Schema::hasTable('community_post_likes')) {
            Schema::create('community_post_likes', function (Blueprint $table): void {
                $table->id();
                $table->foreignId('post_id')->constrained('community_posts')->cascadeOnDelete();
                $table->foreignId('user_id')->constrained()->cascadeOnDelete();
                $table->timestamps();
                $table->unique(['post_id', 'user_id'], 'community_post_likes_unique');
            });
        }
    }

    public function down(): void
    {
        Schema::dropIfExists('community_post_likes');
        Schema::dropIfExists('community_comments');
        Schema::dropIfExists('community_posts');
    }
};
