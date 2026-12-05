<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        if (! Schema::hasTable('message_threads')) {
            Schema::create('message_threads', function (Blueprint $table): void {
                $table->id();
                $table->foreignId('booking_id')
                    ->constrained('incubator_bookings')
                    ->cascadeOnDelete();
                $table->foreignId('hospital_id')
                    ->constrained('hospitals')
                    ->cascadeOnDelete();
                $table->foreignId('patient_id')
                    ->constrained('users')
                    ->cascadeOnDelete();
                $table->string('subject')->nullable();
                $table->string('status', 20)->default('open');
                $table->timestamp('last_message_at')->nullable();
                $table->timestamps();

                // One conversation per booking per patient keeps the inbox tidy.
                $table->unique(['booking_id', 'patient_id'], 'message_threads_booking_patient_unique');
                $table->index(['patient_id', 'last_message_at'], 'message_threads_patient_last_idx');
                $table->index(['hospital_id', 'last_message_at'], 'message_threads_hospital_last_idx');
            });
        }

        if (! Schema::hasTable('messages')) {
            Schema::create('messages', function (Blueprint $table): void {
                $table->id();
                $table->foreignId('thread_id')
                    ->constrained('message_threads')
                    ->cascadeOnDelete();
                $table->foreignId('sender_id')
                    ->nullable()
                    ->constrained('users')
                    ->nullOnDelete();
                $table->string('sender_role', 20)->default('patient');
                $table->text('body');
                $table->boolean('is_read')->default(false);
                $table->timestamps();

                $table->index(['thread_id', 'created_at'], 'messages_thread_created_idx');
            });
        }
    }

    public function down(): void
    {
        Schema::dropIfExists('messages');
        Schema::dropIfExists('message_threads');
    }
};
