<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Support\Str;

class Article extends Model
{
    protected $fillable = [
        'title',
        'excerpt',
        'body',
        'doctor_id',
        'hospital_id',
        'status',
        'published_at',
        'created_by',
    ];

    protected function casts(): array
    {
        return [
            'published_at' => 'datetime',
        ];
    }

    protected static function booted(): void
    {
        static::creating(function (Article $article): void {
            $baseSlug = Str::slug($article->title) ?: 'article';
            $slug = $baseSlug;
            $suffix = 2;

            while (static::query()->where('slug', $slug)->exists()) {
                $slug = $baseSlug.'-'.$suffix;
                $suffix++;
            }

            $article->slug = $slug;
        });
    }

    public function sourceHospital(): BelongsTo
    {
        return $this->belongsTo(Hospital::class, 'hospital_id');
    }

    public function doctor(): BelongsTo
    {
        return $this->belongsTo(Doctor::class);
    }

    public function creator(): BelongsTo
    {
        return $this->belongsTo(User::class, 'created_by');
    }

    public function publicPayload(): array
    {
        return [
            'title' => $this->title,
            'slug' => $this->slug,
            'excerpt' => $this->excerpt,
            'body' => $this->body,
            'doctor' => $this->doctor?->only(['id', 'name', 'specialty']),
            'hospital' => $this->sourceHospital?->only(['id', 'name', 'city']),
            'published_at' => $this->published_at?->toISOString(),
            'public_url' => rtrim((string) config('app.frontend_url'), '/').'/articles/'.rawurlencode($this->slug),
        ];
    }
}
