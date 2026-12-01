<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\OrderResource;
use App\Models\Order;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;

class CustomerOrderController extends Controller
{
    public function index(Request $request)
    {
        $query = Order::with(['service', 'histories'])
            ->where('user_id', $request->user()->id)
            ->latest();

        if ($request->filled('status')) {
            $query->where('current_status', $request->query('status'));
        }

        return OrderResource::collection($query->get());
    }

    public function show(Order $order): OrderResource
    {
        return new OrderResource($order->load(['service', 'histories']));
    }
}
