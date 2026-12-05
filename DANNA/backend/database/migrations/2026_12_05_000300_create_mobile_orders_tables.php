<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        if (! Schema::hasTable('orders')) {
            Schema::create('orders', function (Blueprint $table): void {
                $table->id();
                $table->foreignId('user_id')->constrained()->cascadeOnDelete();
                $table->string('order_reference', 40)->unique();
                $table->string('status', 32)->default('pending');
                $table->string('customer_name');
                $table->string('customer_phone', 32);
                $table->string('delivery_address', 1000);
                $table->text('notes')->nullable();
                $table->decimal('subtotal', 10, 2);
                $table->decimal('total', 10, 2);
                $table->string('currency', 3)->default('SAR');
                $table->timestamp('cancelled_at')->nullable();
                $table->timestamps();

                $table->index(['user_id', 'created_at'], 'orders_user_created_idx');
                $table->index(['status', 'created_at'], 'orders_status_created_idx');
            });
        }

        if (! Schema::hasTable('order_items')) {
            Schema::create('order_items', function (Blueprint $table): void {
                $table->id();
                $table->foreignId('order_id')->constrained()->cascadeOnDelete();
                $table->foreignId('product_id')->nullable()->constrained()->nullOnDelete();
                $table->string('product_name');
                $table->decimal('unit_price', 10, 2);
                $table->unsignedInteger('quantity');
                $table->decimal('line_total', 10, 2);
                $table->timestamps();

                $table->index(['order_id', 'created_at'], 'order_items_order_created_idx');
            });
        }
    }

    public function down(): void
    {
        Schema::dropIfExists('order_items');
        Schema::dropIfExists('orders');
    }
};
