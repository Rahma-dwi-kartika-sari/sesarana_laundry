<?php

namespace Database\Factories;

use Illuminate\Database\Eloquent\Factories\Factory;

class ServiceFactory extends Factory
{
    public function definition(): array
    {
        return [
            'name' => fake()->randomElement(['Cuci Komplit Reguler', 'Cuci Express', 'Cuci Kering Lipat']),
            'description' => fake()->sentence(),
            'estimated_duration_hours' => 48,
            'price_per_kg' => 7000,
            'is_active' => true,
        ];
    }
}
