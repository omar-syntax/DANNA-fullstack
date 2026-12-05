<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        $this->renameColumnIfNeeded('community_comments', 'community_post_id', 'post_id');
        $this->renameColumnIfNeeded('community_post_likes', 'community_post_id', 'post_id');
        $this->renameColumnIfNeeded('booking_status_history', 'booking_id', 'incubator_booking_id');
        $this->renameColumnIfNeeded('booking_documents', 'booking_id', 'incubator_booking_id');
        $this->renameColumnIfNeeded('booking_documents', 'storage_path', 'file_path');
    }

    public function down(): void
    {
        $this->renameColumnIfNeeded('community_comments', 'post_id', 'community_post_id');
        $this->renameColumnIfNeeded('community_post_likes', 'post_id', 'community_post_id');
        $this->renameColumnIfNeeded('booking_status_history', 'incubator_booking_id', 'booking_id');
        $this->renameColumnIfNeeded('booking_documents', 'incubator_booking_id', 'booking_id');
        $this->renameColumnIfNeeded('booking_documents', 'file_path', 'storage_path');
    }

    private function renameColumnIfNeeded(string $tableName, string $from, string $to): void
    {
        if (! Schema::hasTable($tableName)
            || ! Schema::hasColumn($tableName, $from)
            || Schema::hasColumn($tableName, $to)) {
            return;
        }

        Schema::table($tableName, function (Blueprint $table) use ($from, $to): void {
            $table->renameColumn($from, $to);
        });
    }
};
