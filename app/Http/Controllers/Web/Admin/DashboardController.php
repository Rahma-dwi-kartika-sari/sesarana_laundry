<?php

namespace App\Http\Controllers\Web\Admin;

use App\Enums\OrderStatus;
use App\Http\Controllers\Controller;
use App\Models\Order;
use App\Models\Service;
use Illuminate\Http\Request;
use Illuminate\View\View;

class DashboardController extends Controller
{
    public function index(Request $request): View
    {
        $period = $request->query('period', 'all');

        $baseQuery = Order::query();
        if ($period === 'today') {
            $baseQuery->whereDate('created_at', today());
        } elseif ($period === 'week') {
            $baseQuery->whereBetween('created_at', [now()->startOfWeek(), now()->endOfWeek()]);
        } elseif ($period === 'month') {
            $baseQuery->whereMonth('created_at', now()->month)->whereYear('created_at', now()->year);
        }

        $stats = [
            'all_time' => (clone $baseQuery)->count(),
            'new_dropoffs' => Order::where('current_status', OrderStatus::Diterima)->count(),
            'in_active' => Order::whereIn('current_status', [OrderStatus::Dicuci, OrderStatus::Setrika])->count(),
            'fulfilled' => Order::whereIn('current_status', [OrderStatus::Selesai, OrderStatus::Diambil])->count(),
            'count_diterima' => Order::where('current_status', OrderStatus::Diterima)->count(),
            'count_dicuci' => Order::where('current_status', OrderStatus::Dicuci)->count(),
            'count_setrika' => Order::where('current_status', OrderStatus::Setrika)->count(),
            'count_selesai' => Order::where('current_status', OrderStatus::Selesai)->count(),
            'count_diambil' => Order::where('current_status', OrderStatus::Diambil)->count(),
            'total_revenue' => (clone $baseQuery)->sum('total_price'),
        ];

        $recentOrdersQuery = Order::with(['service', 'customer'])->latest();

        if ($search = $request->query('q')) {
            $numericId = preg_replace('/[^0-9]/', '', $search);
            $recentOrdersQuery->where(function ($q) use ($search, $numericId) {
                $q->where('customer_name', 'like', "%{$search}%")
                    ->orWhere('customer_phone', 'like', "%{$search}%");
                if ($numericId !== '') {
                    $q->orWhere('id', (int) $numericId);
                }
            });
        }

        if ($status = $request->query('status')) {
            $recentOrdersQuery->where('current_status', $status);
        }

        $recentOrders = $recentOrdersQuery->paginate(6)->withQueryString();
        $activeServicesCount = Service::where('is_active', true)->count();

        return view('admin.dashboard', compact('stats', 'recentOrders', 'period', 'activeServicesCount'));
    }
}
