<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        $this->repairForeignKey(
            'booking_status_history',
            'incubator_booking_id',
            'incubator_bookings',
            'booking_status_history_incubator_booking_id_foreign',
        );
        $this->repairForeignKey(
            'booking_documents',
            'incubator_booking_id',
            'incubator_bookings',
            'booking_documents_incubator_booking_id_foreign',
        );
    }

    public function down(): void
    {
        // The corrected foreign keys are required by the mobile booking workflow.
    }

    private function repairForeignKey(
        string $table,
        string $column,
        string $referencedTable,
        string $constraintName,
    ): void {
        if (! Schema::hasTable($table)
            || ! Schema::hasColumn($table, $column)
            || Schema::getConnection()->getDriverName() !== 'pgsql') {
            return;
        }

        $constraints = DB::select(
            <<<'SQL'
            select tc.constraint_name, ccu.table_name as foreign_table
            from information_schema.table_constraints tc
            join information_schema.key_column_usage kcu
                on tc.constraint_name = kcu.constraint_name
                and tc.table_schema = kcu.table_schema
            join information_schema.constraint_column_usage ccu
                on ccu.constraint_name = tc.constraint_name
                and ccu.table_schema = tc.table_schema
            where tc.table_schema = 'public'
              and tc.table_name = ?
              and kcu.column_name = ?
              and tc.constraint_type = 'FOREIGN KEY'
            SQL,
            [$table, $column],
        );

        $hasCorrectConstraint = false;
        foreach ($constraints as $constraint) {
            if ($constraint->foreign_table === $referencedTable) {
                $hasCorrectConstraint = true;
                continue;
            }

            DB::statement(sprintf(
                'alter table "%s" drop constraint "%s"',
                $table,
                $constraint->constraint_name,
            ));
        }

        if (! $hasCorrectConstraint) {
            // Add the constraint without validating existing rows. Legacy
            // databases can contain history/document rows that point at a
            // booking which no longer exists; a plain ADD CONSTRAINT would
            // abort the whole migration (and therefore container startup).
            // NOT VALID still enforces the foreign key for all new writes.
            DB::statement(sprintf(
                'alter table "%s" add constraint "%s" foreign key ("%s") references "%s" ("id") on delete cascade not valid',
                $table,
                $constraintName,
                $column,
                $referencedTable,
            ));
        }
    }
};
