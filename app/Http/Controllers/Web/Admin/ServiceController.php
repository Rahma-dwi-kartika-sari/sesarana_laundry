<?php

namespace App\Http\Controllers\Web\Admin;

use App\Http\Controllers\Controller;
use App\Http\Requests\StoreServiceRequest;
use App\Http\Requests\UpdateServiceRequest;
use App\Models\Order;
use App\Models\Service;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\View\View;

class ServiceController extends Controller
{
    public function index(Request $request): View
    {
        $query = Service::withCount('orders')->withSum('orders', 'weight_kg')->orderBy('id');

        $filter = $request->query('status', 'all');
        if ($filter === 'active') {
            $query->where('is_active', true);
        } elseif ($filter === 'inactive') {
            $query->where('is_active', false);
        }

        if ($search = $request->query('q')) {
            $query->where(function ($q) use ($search) {
                $q->where('name', 'like', "%{$search}%")
                    ->orWhere('description', 'like', "%{$search}%");
            });
        }

        $services = $query->get();

        $allCount = Service::count();
        $activeCount = Service::where('is_active', true)->count();
        $inactiveCount = Service::where('is_active', false)->count();
        $mostPopular = Service::withCount('orders')->orderByDesc('orders_count')->first();
        $avgTurnaround = round((float) Service::where('is_active', true)->avg('estimated_duration_hours'));
        $completedOrdersCount = Order::count();

        return view('admin.services.index', compact(
            'services',
            'filter',
            'allCount',
            'activeCount',
            'inactiveCount',
            'mostPopular',
            'avgTurnaround',
            'completedOrdersCount'
        ));
    }

    public function create(): View
    {
        return view('admin.services.create');
    }

    public function store(StoreServiceRequest $request): RedirectResponse
    {
        $data = $request->validated();
        $data['is_active'] = $request->boolean('is_active', true);

        Service::create($data);

        return redirect()
            ->route('admin.services.index')
            ->with('success', 'Layanan laundry baru berhasil ditambahkan.');
    }

    public function edit(Service $service): View
    {
        $service->loadCount('orders')->loadSum('orders', 'weight_kg');
        $totalOrdersAll = max(1, Order::count());
        $revenueShare = round(($service->orders_count / $totalOrdersAll) * 100, 1);

        return view('admin.services.edit', compact('service', 'revenueShare'));
    }

    public function update(UpdateServiceRequest $request, Service $service): RedirectResponse
    {
        $data = $request->validated();
        $data['is_active'] = $request->boolean('is_active');

        $service->update($data);

        return redirect()
            ->route('admin.services.index')
            ->with('success', "Perubahan pada layanan \"{$service->name}\" berhasil disimpan.");
    }

    public function toggle(Service $service): RedirectResponse
    {
        $service->update(['is_active' => ! $service->is_active]);

        return back()->with('success', "Status layanan \"{$service->name}\" diperbarui.");
    }
}
