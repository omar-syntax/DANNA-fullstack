<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        if (! Schema::hasTable('newborns')) {
            Schema::create('newborns', function (Blueprint $table): void {
                $table->id();
                $table->foreignId('user_id')->constrained()->cascadeOnDelete();
                $table->string('full_name');
                $table->date('date_of_birth')->nullable();
                $table->string('gender', 32)->nullable();
                $table->text('medical_notes')->nullable();
                $table->text('required_care_details')->nullable();
                $table->string('current_location')->nullable();
                $table->timestamps();

                $table->index(['user_id', 'created_at'], 'newborns_user_created_idx');
            });
        }
    }

    public function down(): void
    {
        Schema::dropIfExists('newborns');
    }
};
