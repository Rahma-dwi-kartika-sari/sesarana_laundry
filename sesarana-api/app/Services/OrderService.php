<?php

namespace App\Services;

use App\Enums\OrderStatus;
use App\Exceptions\InvalidOrderTransitionException;
use App\Models\Order;
use App\Models\Service;
use App\Models\User;
use Carbon\Carbon;
use Illuminate\Support\Facades\DB;

class OrderService
{
    public function createOrder(User $admin, array $data): Order
    {
        return DB::transaction(function () use ($admin, $data) {
            $service = Service::where('is_active', true)->findOrFail($data['service_id']);

            $customerName = $data['customer_name'] ?? '';
            $customerPhone = $data['customer_phone'] ?? '';

            if (! empty($data['user_id'])) {
                $customer = User::where('role', 'customer')->findOrFail($data['user_id']);
                $customerName = $customer->name;
                $customerPhone = $customer->phone;
            }

            $unitPrice = (float) $service->price_per_kg;
            $totalPrice = round($unitPrice * (float) $data['weight_kg'], 2);

            $estimatedCompletion = ! empty($data['estimated_completion_at'])
                ? Carbon::parse($data['estimated_completion_at'])
                : now()->addHours($service->estimated_duration_hours);

            $order = Order::create([
                'user_id' => $data['user_id'] ?? null,
                'service_id' => $service->id,
                'created_by' => $admin->id,
                'customer_name' => $customerName,
                'customer_phone' => $customerPhone,
                'weight_kg' => $data['weight_kg'],
                'unit_price' => $unitPrice,
                'total_price' => $totalPrice,
                'estimated_duration_hours' => $service->estimated_duration_hours,
                'estimated_completion_at' => $estimatedCompletion,
                'current_status' => OrderStatus::Diterima,
            ]);

            $order->histories()->create([
                'changed_by' => $admin->id,
                'status' => OrderStatus::Diterima,
                'changed_at' => now(),
                'note' => $data['note'] ?? 'Pesanan diterima di loket',
            ]);

            return $order->load(['service', 'histories']);
        });
    }

    public function updateStatus(Order $order, User $admin, OrderStatus $nextStatus, ?string $note = null): Order
    {
        return DB::transaction(function () use ($order, $admin, $nextStatus, $note) {
            $lockedOrder = Order::whereKey($order->id)->lockForUpdate()->firstOrFail();

            if ($nextStatus === OrderStatus::Diambil) {
                throw new InvalidOrderTransitionException('Gunakan endpoint pickup untuk menandai pesanan telah diambil.');
            }

            if (! $lockedOrder->current_status->canTransitionTo($nextStatus)) {
                throw new InvalidOrderTransitionException(
                    "Status tidak dapat diubah langsung dari {$lockedOrder->current_status->value} ke {$nextStatus->value}."
                );
            }

            $lockedOrder->update(['current_status' => $nextStatus]);

            $lockedOrder->histories()->create([
                'changed_by' => $admin->id,
                'status' => $nextStatus,
                'changed_at' => now(),
                'note' => $note,
            ]);

            return $lockedOrder->load(['service', 'histories']);
        });
    }

    public function markPickedUp(Order $order, User $admin, ?string $note = null): Order
    {
        return DB::transaction(function () use ($order, $admin, $note) {
            $lockedOrder = Order::whereKey($order->id)->lockForUpdate()->firstOrFail();

            if (! $lockedOrder->current_status->canTransitionTo(OrderStatus::Diambil)) {
                throw new InvalidOrderTransitionException(
                    'Pesanan hanya dapat diambil apabila status saat ini adalah Selesai.'
                );
            }

            $pickedUpAt = now();

            $lockedOrder->update([
                'current_status' => OrderStatus::Diambil,
                'picked_up_at' => $pickedUpAt,
            ]);

            $lockedOrder->histories()->create([
                'changed_by' => $admin->id,
                'status' => OrderStatus::Diambil,
                'changed_at' => $pickedUpAt,
                'note' => $note ?? 'Pesanan telah diambil oleh pelanggan',
            ]);

            return $lockedOrder->load(['service', 'histories']);
        });
    }
}
