<?php

namespace Database\Factories;

use Illuminate\Database\Eloquent\Factories\Factory;
use Illuminate\Support\Facades\Hash;

class UserFactory extends Factory
{
    public function definition(): array
    {
        return [
            'name' => fake()->name(),
            'phone' => '08' . fake()->unique()->numerify('##########'),
            'address' => fake()->address(),
            'gender' => fake()->randomElement(['L', 'P']),
            'password' => Hash::make('password123'),
            'role' => 'customer',
        ];
    }
}
