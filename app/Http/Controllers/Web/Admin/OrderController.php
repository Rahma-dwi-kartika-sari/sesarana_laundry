<?php

namespace App\Http\Controllers\Web\Admin;

use App\Enums\OrderStatus;
use App\Exceptions\InvalidOrderTransitionException;
use App\Http\Controllers\Controller;
use App\Http\Requests\StoreOrderRequest;
use App\Http\Requests\UpdateOrderStatusRequest;
use App\Models\Order;
use App\Models\Service;
use App\Models\User;
use App\Services\OrderService;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\View\View;

class OrderController extends Controller
{
    public function __construct(private readonly OrderService $orderService)
    {
    }

    public function index(Request $request): View
    {
        $query = Order::with(['service', 'customer'])->latest();

        if ($status = $request->query('status')) {
            $query->where('current_status', $status);
        }

        if ($serviceId = $request->query('service_id')) {
            $query->where('service_id', $serviceId);
        }

        if ($search = $request->query('q')) {
            $numericId = preg_replace('/[^0-9]/', '', $search);
            $query->where(function ($q) use ($search, $numericId) {
                $q->where('customer_name', 'like', "%{$search}%")
                    ->orWhere('customer_phone', 'like', "%{$search}%");
                if ($numericId !== '') {
                    $q->orWhere('id', (int) $numericId);
                }
            });
        }

        $orders = $query->paginate(10)->withQueryString();
        $services = Service::orderBy('name')->get();

        $counts = [
            'all' => Order::count(),
            'Diterima' => Order::where('current_status', OrderStatus::Diterima)->count(),
            'Dicuci' => Order::where('current_status', OrderStatus::Dicuci)->count(),
            'Setrika' => Order::where('current_status', OrderStatus::Setrika)->count(),
            'Selesai' => Order::where('current_status', OrderStatus::Selesai)->count(),
            'Diambil' => Order::where('current_status', OrderStatus::Diambil)->count(),
            'today_weight' => Order::whereDate('created_at', today())->sum('weight_kg'),
        ];

        return view('admin.orders.index', compact('orders', 'services', 'counts'));
    }

    public function create(): View
    {
        $services = Service::where('is_active', true)->orderBy('id')->get();
        $customers = User::where('role', 'customer')
            ->withCount('orders')
            ->orderBy('name')
            ->get();

        return view('admin.orders.create', compact('services', 'customers'));
    }

    public function store(StoreOrderRequest $request): RedirectResponse
    {
        $order = $this->orderService->createOrder($request->user(), $request->validated());

        return redirect()
            ->route('admin.orders.show', $order)
            ->with('success', 'Pesanan baru #ORD-' . str_pad((string) $order->id, 4, '0', STR_PAD_LEFT) . ' berhasil dicatat.');
    }

    public function show(Order $order): View
    {
        $order->load(['service', 'customer.orders', 'creator', 'histories.changer']);

        return view('admin.orders.show', compact('order'));
    }

    public function editStatus(Order $order): View
    {
        $order->load(['service', 'customer', 'histories.changer']);

        $nextStatus = match ($order->current_status) {
            OrderStatus::Diterima => OrderStatus::Dicuci,
            OrderStatus::Dicuci   => OrderStatus::Setrika,
            OrderStatus::Setrika  => OrderStatus::Selesai,
            OrderStatus::Selesai  => OrderStatus::Diambil,
            OrderStatus::Diambil  => null,
        };

        return view('admin.orders.status', compact('order', 'nextStatus'));
    }

    public function updateStatus(UpdateOrderStatusRequest $request, Order $order): RedirectResponse
    {
        $validated = $request->validated();
        $targetStatus = OrderStatus::from($validated['status']);
        $note = $validated['note'] ?? null;

        try {
            if ($targetStatus === OrderStatus::Diambil) {
                $this->orderService->markPickedUp($order, $request->user(), $note);
            } else {
                $this->orderService->updateStatus($order, $request->user(), $targetStatus, $note);
            }

            return redirect()
                ->route('admin.orders.show', $order)
                ->with('success', "Status pesanan berhasil diperbarui menjadi {$targetStatus->value}.");
        } catch (InvalidOrderTransitionException $e) {
            return back()
                ->withInput()
                ->withErrors(['status' => $e->getMessage()]);
        }
    }
}
