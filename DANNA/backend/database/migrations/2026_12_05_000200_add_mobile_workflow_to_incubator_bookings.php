<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('incubator_bookings', function (Blueprint $table): void {
            $columns = [
                'user_id',
                'newborn_id',
                'booking_reference',
                'requested_start_date',
                'requested_end_date',
                'requested_quantity',
                'reserved_quantity',
                'guardian_relationship',
                'medical_information',
                'required_care_details',
                'current_location',
                'additional_information',
                'rejection_reason',
                'additional_information_request',
                'cancellation_reason',
                'final_price',
                'currency',
                'cancelled_at',
                'confirmed_at',
                'completed_at',
            ];

            if (! Schema::hasColumn('incubator_bookings', 'user_id')) {
                $table->foreignId('user_id')->nullable()->constrained()->nullOnDelete();
            }
            if (! Schema::hasColumn('incubator_bookings', 'newborn_id')) {
                $table->foreignId('newborn_id')->nullable()->constrained()->nullOnDelete();
            }
            if (! Schema::hasColumn('incubator_bookings', 'booking_reference')) {
                $table->string('booking_reference', 40)->nullable()->unique();
            }
            foreach (array_diff($columns, ['user_id', 'newborn_id', 'booking_reference']) as $column) {
                if (Schema::hasColumn('incubator_bookings', $column)) {
                    continue;
                }

                match ($column) {
                    'requested_start_date', 'requested_end_date' => $table->date($column)->nullable(),
                    'requested_quantity' => $table->unsignedInteger($column)->default(1),
                    'reserved_quantity' => $table->unsignedInteger($column)->default(0),
                    'guardian_relationship', 'current_location' => $table->string($column)->nullable(),
                    'currency' => $table->string($column, 3)->default('SAR'),
                    'final_price' => $table->decimal($column, 10, 2)->nullable(),
                    'cancelled_at', 'confirmed_at', 'completed_at' => $table->timestamp($column)->nullable(),
                    default => $table->text($column)->nullable(),
                };
            }

            $indexNames = array_column(Schema::getIndexes('incubator_bookings'), 'name');
            if (! in_array('incubator_bookings_user_created_idx', $indexNames, true)) {
                $table->index(['user_id', 'created_at'], 'incubator_bookings_user_created_idx');
            }
            if (! in_array('incubator_bookings_hospital_status_idx', $indexNames, true)) {
                $table->index(['hospital_id', 'status', 'created_at'], 'incubator_bookings_hospital_status_idx');
            }
        });

        if (! Schema::hasTable('booking_status_history')) {
            Schema::create('booking_status_history', function (Blueprint $table): void {
                $table->id();
                $table->foreignId('incubator_booking_id')->constrained()->cascadeOnDelete();
                $table->foreignId('actor_id')->nullable()->constrained('users')->nullOnDelete();
                $table->string('from_status', 40)->nullable();
                $table->string('to_status', 40);
                $table->text('reason')->nullable();
                $table->timestamps();

                $table->index(['incubator_booking_id', 'created_at'], 'booking_history_booking_created_idx');
            });
        }

        if (! Schema::hasTable('booking_documents')) {
            Schema::create('booking_documents', function (Blueprint $table): void {
                $table->id();
                $table->foreignId('incubator_booking_id')->constrained()->cascadeOnDelete();
                $table->foreignId('uploaded_by')->nullable()->constrained('users')->nullOnDelete();
                $table->string('document_type', 100);
                $table->string('file_path', 2048);
                $table->string('file_name');
                $table->string('mime_type', 120);
                $table->unsignedBigInteger('file_size');
                $table->timestamps();

                $table->index(['incubator_booking_id', 'created_at'], 'booking_documents_booking_created_idx');
            });
        }
    }

    public function down(): void
    {
        Schema::dropIfExists('booking_documents');
        Schema::dropIfExists('booking_status_history');

        Schema::table('incubator_bookings', function (Blueprint $table): void {
            $table->dropUnique(['booking_reference']);
            $table->dropConstrainedForeignId('user_id');
            $table->dropConstrainedForeignId('newborn_id');
            $table->dropIndex('incubator_bookings_user_created_idx');
            $table->dropIndex('incubator_bookings_hospital_status_idx');
            $table->dropColumn([
                'booking_reference',
                'requested_start_date',
                'requested_end_date',
                'requested_quantity',
                'reserved_quantity',
                'guardian_relationship',
                'medical_information',
                'required_care_details',
                'current_location',
                'additional_information',
                'rejection_reason',
                'additional_information_request',
                'cancellation_reason',
                'final_price',
                'currency',
                'cancelled_at',
                'confirmed_at',
                'completed_at',
            ]);
        });
    }
};
