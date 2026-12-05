<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('users', function (Blueprint $table): void {
            if (! Schema::hasColumn('users', 'phone')) {
                $table->string('phone', 32)->nullable()->index();
            }
            if (! Schema::hasColumn('users', 'preferred_language')) {
                $table->string('preferred_language', 2)->default('en');
            }
            if (! Schema::hasColumn('users', 'notification_preferences')) {
                $table->json('notification_preferences')->nullable();
            }
            if (! Schema::hasColumn('users', 'last_login_at')) {
                $table->timestamp('last_login_at')->nullable();
            }
            if (! Schema::hasColumn('users', 'privacy_accepted_at')) {
                $table->timestamp('privacy_accepted_at')->nullable();
            }

            $indexNames = array_column(Schema::getIndexes('users'), 'name');
            if (! in_array('users_role_status_idx', $indexNames, true)) {
                $table->index(['role', 'status'], 'users_role_status_idx');
            }
        });

        if (! Schema::hasTable('patient_profiles')) {
            Schema::create('patient_profiles', function (Blueprint $table): void {
                $table->id();
                $table->foreignId('user_id')->unique()->constrained()->cascadeOnDelete();
                $table->string('address', 1000)->nullable();
                $table->string('city', 100)->nullable();
                $table->string('governorate', 100)->nullable();
                $table->string('emergency_contact_name')->nullable();
                $table->string('emergency_contact_phone', 32)->nullable();
                $table->timestamps();

                $table->index(['city', 'governorate'], 'patient_profiles_location_idx');
            });
        }
    }

    public function down(): void
    {
        Schema::dropIfExists('patient_profiles');

        Schema::table('users', function (Blueprint $table): void {
            $table->dropIndex('users_role_status_idx');
            $table->dropColumn([
                'phone',
                'preferred_language',
                'notification_preferences',
                'last_login_at',
                'privacy_accepted_at',
            ]);
        });
    }
};
