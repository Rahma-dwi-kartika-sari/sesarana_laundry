<?php

use App\Enums\OrderStatus;
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('orders', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->nullable()->constrained('users')->nullOnDelete();
            $table->foreignId('service_id')->constrained('services')->restrictOnDelete();
            $table->foreignId('created_by')->constrained('users')->restrictOnDelete();
            $table->string('customer_name', 100);
            $table->string('customer_phone', 15);
            $table->decimal('weight_kg', 8, 2);
            $table->decimal('unit_price', 10, 2);
            $table->decimal('total_price', 12, 2);
            $table->unsignedInteger('estimated_duration_hours');
            $table->dateTime('estimated_completion_at');
            $table->string('current_status', 30)->default(OrderStatus::Diterima->value);
            $table->dateTime('picked_up_at')->nullable();
            $table->timestamps();

            $table->index(['user_id', 'current_status']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('orders');
    }
};
