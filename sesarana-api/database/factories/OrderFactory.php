<?php

namespace Database\Factories;

use App\Enums\OrderStatus;
use App\Models\Service;
use App\Models\User;
use Illuminate\Database\Eloquent\Factories\Factory;

class OrderFactory extends Factory
{
    public function definition(): array
    {
        return [
            'user_id' => User::factory(),
            'service_id' => Service::factory(),
            'created_by' => User::factory()->state(['role' => 'admin']),
            'customer_name' => fake()->name(),
            'customer_phone' => '08' . fake()->numerify('##########'),
            'weight_kg' => 3.0,
            'unit_price' => 7000,
            'total_price' => 21000,
            'estimated_duration_hours' => 48,
            'estimated_completion_at' => now()->addHours(48),
            'current_status' => OrderStatus::Diterima,
        ];
    }
}
