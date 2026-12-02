<?php

namespace App\Http\Controllers\Api\V1\Admin;

use App\Enums\OrderStatus;
use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Http\Requests\PickupOrderRequest;
use App\Http\Requests\StoreOrderRequest;
use App\Http\Requests\UpdateOrderStatusRequest;
use App\Http\Resources\OrderResource;
use App\Models\Order;
use App\Services\OrderService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;

class OrderController extends Controller
{
    public function __construct(private readonly OrderService $orderService)
    {
    }

    public function index(Request $request)
    {
        $query = Order::with(['service', 'histories', 'customer'])->latest();
        if ($request->filled('status')) {
            $query->where('current_status', $request->query('status'));
        }
        if ($request->filled('search')) {
            $search = $request->query('search');
            $query->where(function ($q) use ($search) {
                $q->where('customer_name', 'like', "%{$search}%")
                  ->orWhere('customer_phone', 'like', "%{$search}%");
            });
        }
        return OrderResource::collection($query->get());
    }

    public function store(StoreOrderRequest $request): JsonResponse
    {
        $order = $this->orderService->createOrder($request->user(), $request->validated());

        return (new OrderResource($order))
            ->additional(['message' => 'Pesanan berhasil dibuat'])
            ->response()
            ->setStatusCode(201);
    }

    public function show(Order $order): OrderResource
    {
        return new OrderResource($order->load(['service', 'histories']));
    }

    public function updateStatus(UpdateOrderStatusRequest $request, Order $order): JsonResponse
    {
        $updated = $this->orderService->updateStatus(
            $order,
            $request->user(),
            OrderStatus::from($request->validated('status')),
            $request->validated('note')
        );

        return (new OrderResource($updated))
            ->additional(['message' => 'Status pesanan berhasil diperbarui'])
            ->response();
    }

    public function pickup(PickupOrderRequest $request, Order $order): JsonResponse
    {
        $updated = $this->orderService->markPickedUp(
            $order,
            $request->user(),
            $request->validated('note')
        );

        return (new OrderResource($updated))
            ->additional(['message' => 'Pesanan berhasil ditandai telah diambil'])
            ->response();
    }
}
