<?php

namespace Database\Seeders;

use App\Enums\OrderStatus;
use App\Models\Order;
use App\Models\Service;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        $admin = User::create([
            'name' => 'Admin SESARANA',
            'phone' => '081111111111',
            'password' => Hash::make('password123'),
            'role' => 'admin',
        ]);

        $customer = User::create([
            'name' => 'Alya Putri',
            'phone' => '081234567890',
            'address' => 'Jl. Kapten Suparman, Magelang',
            'gender' => 'P',
            'password' => Hash::make('password123'),
            'role' => 'customer',
        ]);

        $reguler = Service::create([
            'name' => 'Cuci Komplit Reguler',
            'description' => 'Cuci, kering, setrika uap, dan packing higienis (3 hari)',
            'estimated_duration_hours' => 72,
            'price_per_kg' => 7000,
            'is_active' => true,
        ]);

        $expressService = Service::create([
            'name' => 'Cuci Express 1 Hari',
            'description' => 'Layanan kilat selesai dalam 24 jam',
            'estimated_duration_hours' => 24,
            'price_per_kg' => 12000,
            'is_active' => true,
        ]);

        $order = Order::create([
            'user_id' => $customer->id,
            'service_id' => $reguler->id,
            'created_by' => $admin->id,
            'customer_name' => $customer->name,
            'customer_phone' => $customer->phone,
            'weight_kg' => 3.5,
            'unit_price' => 7000,
            'total_price' => 24500,
            'estimated_duration_hours' => 72,
            'estimated_completion_at' => now()->addHours(72),
            'current_status' => OrderStatus::Dicuci,
        ]);

        $order->histories()->createMany([
            ['changed_by' => $admin->id, 'status' => OrderStatus::Diterima, 'changed_at' => now()->subHours(2), 'note' => 'Pesanan diterima di loket'],
            ['changed_by' => $admin->id, 'status' => OrderStatus::Dicuci, 'changed_at' => now()->subHour(), 'note' => 'Masuk mesin cuci'],
        ]);

        $completedOrder = Order::create([
            'user_id' => $customer->id,
            'service_id' => $expressService->id,
            'created_by' => $admin->id,
            'customer_name' => $customer->name,
            'customer_phone' => $customer->phone,
            'weight_kg' => 2.0,
            'unit_price' => $expressService->price_per_kg,
            'total_price' => 24000,
            'estimated_duration_hours' => $expressService->estimated_duration_hours,
            'estimated_completion_at' => now()->subHours(2),
            'current_status' => OrderStatus::Selesai,
        ]);

        $completedOrder->histories()->createMany([
            ['changed_by' => $admin->id, 'status' => OrderStatus::Diterima, 'changed_at' => now()->subHours(24), 'note' => 'Pesanan express diterima'],
            ['changed_by' => $admin->id, 'status' => OrderStatus::Selesai, 'changed_at' => now()->subHours(3), 'note' => 'Selesai dikemas dan siap diambil'],
        ]);
    }
}