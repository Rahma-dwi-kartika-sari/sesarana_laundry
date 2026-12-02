@extends('layouts.admin')

@section('title', 'Order Management')

@section('content')
<div class="d-flex flex-wrap justify-content-between align-items-end gap-3 mb-4">
    <div>
        <div class="breadcrumb-tag">Operations Hub • Store Dispatch</div>
        <h1 class="page-heading">Order Management</h1>
        <p class="text-muted mb-0 mt-1" style="font-size: 13.5px;">
            Monitor customer orders, track washing workflows, and record laundry intake.
        </p>
    </div>

    <div class="d-flex gap-2">
        <a href="{{ route('admin.orders.create') }}" class="btn-sesarana">
            + Record New Order
        </a>
    </div>
</div>

<div class="row g-3 mb-4">
    <div class="col-6 col-xl-3">
        <div class="kpi-tile">
            <div class="kpi-label">Active Workflow</div>
            <div class="kpi-value">{{ $counts['Diterima'] + $counts['Dicuci'] + $counts['Setrika'] }}</div>
            <small class="text-muted">{{ $counts['Diterima'] }} baru • {{ $counts['Dicuci'] + $counts['Setrika'] }} diproses</small>
        </div>
    </div>
    <div class="col-6 col-xl-3">
        <div class="kpi-tile">
            <div class="kpi-label">Ready Shelf (Selesai)</div>
            <div class="kpi-value">{{ $counts['Selesai'] }} <span class="fs-6 fw-normal text-muted">parcels</span></div>
            <small style="color: #1f618d;">Menunggu pengambilan pelanggan</small>
        </div>
    </div>
    <div class="col-6 col-xl-3">
        <div class="kpi-tile">
            <div class="kpi-label">Today's Intake Weight</div>
            <div class="kpi-value">{{ number_format($counts['today_weight'], 1) }} <span class="fs-6 fw-normal text-muted">kg</span></div>
            <small class="text-muted">Total berat masuk hari ini</small>
        </div>
    </div>
    <div class="col-6 col-xl-3">
        <div class="kpi-tile">
            <div class="kpi-label">Completed &amp; Picked Up</div>
            <div class="kpi-value">{{ $counts['Diambil'] }}</div>
            <small style="color: #1e8449;">Selesai diserahkan ke pelanggan</small>
        </div>
    </div>
</div>

<div class="pure-card overflow-hidden">
    <div class="p-3 px-4 border-bottom" style="border-color: #edf6fb !important;">
        <div class="d-flex flex-wrap gap-2 mb-3">
            @php
                $tabs = [
                    '' => ['label' => 'All Orders', 'count' => $counts['all']],
                    'Diterima' => ['label' => 'Diterima', 'count' => $counts['Diterima']],
                    'Dicuci' => ['label' => 'Dicuci', 'count' => $counts['Dicuci']],
                    'Setrika' => ['label' => 'Setrika', 'count' => $counts['Setrika']],
                    'Selesai' => ['label' => 'Selesai', 'count' => $counts['Selesai']],
                    'Diambil' => ['label' => 'Diambil', 'count' => $counts['Diambil']],
                ];
                $activeStatus = request('status', '');
            @endphp
            @foreach($tabs as $val => $tab)
                <a href="{{ route('admin.orders.index', array_filter(['status' => $val, 'q' => request('q'), 'service_id' => request('service_id')])) }}"
                   class="btn btn-sm rounded-pill px-3 fw-semibold {{ $activeStatus === $val ? 'btn-primary' : 'btn-light text-muted border' }}"
                   style="{{ $activeStatus === $val ? 'background:#132c3d; border-color:#132c3d;' : 'background:#f8fcff;' }}">
                    {{ $tab['label'] }} <span class="ms-1 opacity-75">{{ $tab['count'] }}</span>
                </a>
            @endforeach
        </div>

        <form method="GET" action="{{ route('admin.orders.index') }}" class="row g-2">
            @if(request('status'))
                <input type="hidden" name="status" value="{{ request('status') }}">
            @endif
            <div class="col-md-7">
                <input type="text" name="q" value="{{ request('q') }}" class="form-control form-control-sesarana"
                       placeholder="Search by Order ID (#ORD-0001), Customer Name, or Phone...">
            </div>
            <div class="col-md-3">
                <select name="service_id" onchange="this.form.submit()" class="form-select form-select-sesarana">
                    <option value="">All Services</option>
                    @foreach($services as $svc)
                        <option value="{{ $svc->id }}" {{ (string) request('service_id') === (string) $svc->id ? 'selected' : '' }}>
                            {{ $svc->name }}
                        </option>
                    @endforeach
                </select>
            </div>
            <div class="col-md-2 d-grid">
                <button type="submit" class="btn-sesarana-secondary justify-content-center">Filter</button>
            </div>
        </form>
    </div>

    <div class="table-responsive">
        <table class="table-sesarana">
            <thead>
                <tr>
                    <th>Order ID</th>
                    <th>Customer</th>
                    <th>Contact</th>
                    <th>Service Type</th>
                    <th class="text-end">Weight</th>
                    <th class="text-end">Total Price</th>
                    <th>Status</th>
                    <th>Order Date</th>
                    <th class="text-end">Actions</th>
                </tr>
            </thead>
            <tbody>
                @forelse($orders as $order)
                    <tr>
                        <td class="tabular-nums fw-bold">
                            <a href="{{ route('admin.orders.show', $order) }}" class="text-decoration-none" style="color: #00658f;">
                                #ORD-{{ str_pad((string) $order->id, 4, '0', STR_PAD_LEFT) }}
                            </a>
                        </td>
                        <td>
                            <div class="fw-semibold text-dark">{{ $order->customer_name }}</div>
                            @if($order->user_id)
                                <span class="badge rounded-pill" style="background:#eafaf1; color:#1e8449; font-size:10px;">Member</span>
                            @else
                                <span class="badge rounded-pill" style="background:#f2f4f7; color:#627d90; font-size:10px;">Walk-In</span>
                            @endif
                        </td>
                        <td class="tabular-nums text-muted">{{ $order->customer_phone }}</td>
                        <td class="fw-medium text-dark">{{ $order->service->name ?? '-' }}</td>
                        <td class="text-end tabular-nums">{{ number_format($order->weight_kg, 1) }} kg</td>
                        <td class="text-end tabular-nums fw-bold text-dark">Rp {{ number_format($order->total_price, 0, ',', '.') }}</td>
                        <td>
                            <span class="status-pill status-{{ $order->current_status->value }}">
                                <span class="status-dot"></span>
                                {{ $order->current_status->value }}
                            </span>
                        </td>
                        <td class="tabular-nums text-muted" style="font-size: 12px;">
                            {{ $order->created_at?->format('d M Y, H:i') }}
                        </td>
                        <td class="text-end">
                            <div class="d-inline-flex gap-1">
                                <a href="{{ route('admin.orders.show', $order) }}" class="btn btn-sm btn-light border" title="Detail">
                                    Detail
                                </a>
                                @if($order->current_status !== \App\Enums\OrderStatus::Diambil)
                                    <a href="{{ route('admin.orders.status.edit', $order) }}" class="btn btn-sm btn-sesarana py-1 px-2">
                                        {{ $order->current_status === \App\Enums\OrderStatus::Selesai ? 'Pickup' : 'Advance >' }}
                                    </a>
                                @endif
                            </div>
                        </td>
                    </tr>
                @empty
                    <tr>
                        <td colspan="9" class="text-center py-5 text-muted">
                            Tidak ada pesanan ditemukan. Klik <strong>+ Record New Order</strong> untuk mencatat transaksi baru.
                        </td>
                    </tr>
                @endforelse
            </tbody>
        </table>
    </div>

    @if($orders->hasPages())
        <div class="p-3 px-4 border-top d-flex justify-content-between align-items-center" style="border-color: #edf6fb !important;">
            <small class="text-muted">Showing {{ $orders->firstItem() }} to {{ $orders->lastItem() }} of {{ $orders->total() }} orders</small>
            {{ $orders->links('pagination::bootstrap-5') }}
        </div>
    @endif
</div>
@endsection
