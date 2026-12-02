@extends('layouts.admin')

@section('title', 'Laundry Operations Deck')

@section('content')
<div class="d-flex flex-wrap justify-content-between align-items-end gap-3 mb-4">
    <div>
        <div class="breadcrumb-tag">Control Hub • Telemetry Online</div>
        <h1 class="page-heading">Laundry Operations Deck</h1>
        <p class="text-muted mb-0 mt-1" style="font-size: 13.5px;">
            Real-time intake tracking, workflow lifecycle monitoring, and client order fulfillment.
        </p>
    </div>

    <div class="d-flex flex-wrap align-items-center gap-2">
        <div class="btn-group bg-white p-1 border" style="border-radius: 10px; border-color: #d7ebf7 !important;">
            <a href="{{ route('admin.dashboard', ['period' => 'all']) }}" class="btn btn-sm {{ $period === 'all' ? 'btn-primary' : 'btn-light bg-transparent border-0 text-muted' }}" style="border-radius: 7px; font-weight: 600;">All Time</a>
            <a href="{{ route('admin.dashboard', ['period' => 'today']) }}" class="btn btn-sm {{ $period === 'today' ? 'btn-primary' : 'btn-light bg-transparent border-0 text-muted' }}" style="border-radius: 7px; font-weight: 600;">Today</a>
            <a href="{{ route('admin.dashboard', ['period' => 'week']) }}" class="btn btn-sm {{ $period === 'week' ? 'btn-primary' : 'btn-light bg-transparent border-0 text-muted' }}" style="border-radius: 7px; font-weight: 600;">This Week</a>
            <a href="{{ route('admin.dashboard', ['period' => 'month']) }}" class="btn btn-sm {{ $period === 'month' ? 'btn-primary' : 'btn-light bg-transparent border-0 text-muted' }}" style="border-radius: 7px; font-weight: 600;">This Month</a>
        </div>

        <a href="{{ route('admin.services.index') }}" class="btn-sesarana-secondary">
            Manage Services ({{ $activeServicesCount }})
        </a>
        <a href="{{ route('admin.orders.create') }}" class="btn-sesarana">
            + Record New Order
        </a>
    </div>
</div>

<div class="row g-3 mb-4">
    <div class="col-sm-6 col-xl-3">
        <div class="kpi-tile">
            <div class="d-flex justify-content-between align-items-center">
                <span class="kpi-label">All-Time Intake</span>
                <span class="kpi-icon-box">
                    <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/></svg>
                </span>
            </div>
            <div class="kpi-value">{{ number_format($stats['all_time']) }}</div>
            <div style="font-size: 12px; color: #1e8449; font-weight: 600;">
                Rp {{ number_format($stats['total_revenue'], 0, ',', '.') }} <span class="text-muted fw-normal">total omzet</span>
            </div>
        </div>
    </div>

    <div class="col-sm-6 col-xl-3">
        <div class="kpi-tile">
            <div class="d-flex justify-content-between align-items-center">
                <span class="kpi-label">New Drop-Offs</span>
                <span class="kpi-icon-box" style="background: #e4f3fc; color: #00658f;">
                    <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><line x1="12" y1="8" x2="12" y2="16"/><line x1="8" y1="12" x2="16" y2="12"/></svg>
                </span>
            </div>
            <div class="kpi-value">{{ $stats['new_dropoffs'] }}</div>
            <div style="font-size: 12px;">
                <span class="badge rounded-pill" style="background: #eaf7fc; color: #00658f;">Action Needed</span>
                <span class="text-muted ms-1">Status: Diterima</span>
            </div>
        </div>
    </div>

    <div class="col-sm-6 col-xl-3">
        <div class="kpi-tile">
            <div class="d-flex justify-content-between align-items-center">
                <span class="kpi-label">In Active Wash / Iron</span>
                <span class="kpi-icon-box" style="background: #fef5e7; color: #d68910;">
                    <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M21 12a9 9 0 1 1-6.219-8.56"/></svg>
                </span>
            </div>
            <div class="kpi-value">{{ $stats['in_active'] }}</div>
            <div style="font-size: 12px; color: #627d90;">
                <strong>{{ $stats['count_dicuci'] }}</strong> Dicuci • <strong>{{ $stats['count_setrika'] }}</strong> Setrika
            </div>
        </div>
    </div>

    <div class="col-sm-6 col-xl-3">
        <div class="kpi-tile">
            <div class="d-flex justify-content-between align-items-center">
                <span class="kpi-label">Fulfilled &amp; Picked Up</span>
                <span class="kpi-icon-box" style="background: #eafaf1; color: #27ae60;">
                    <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"/><polyline points="22 4 12 14.01 9 11.01"/></svg>
                </span>
            </div>
            <div class="kpi-value">{{ $stats['fulfilled'] }}</div>
            <div style="font-size: 12px; color: #1e8449; font-weight: 600;">
                {{ $stats['count_selesai'] }} Siap Diambil • {{ $stats['count_diambil'] }} Diambil
            </div>
        </div>
    </div>
</div>

<div class="pure-card p-4 mb-4">
    <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
        <div class="fw-bold text-dark">
            Order Lifecycle Breakdown
            <span class="text-muted fw-normal ms-1" style="font-size: 12.5px;">({{ $stats['all_time'] }} Total Orders)</span>
        </div>
        <div class="d-flex flex-wrap gap-3" style="font-size: 12px;">
            <span><i class="status-dot d-inline-block me-1" style="background:#4b9bcb;"></i>Diterima ({{ $stats['count_diterima'] }})</span>
            <span><i class="status-dot d-inline-block me-1" style="background:#f39c12;"></i>Dicuci ({{ $stats['count_dicuci'] }})</span>
            <span><i class="status-dot d-inline-block me-1" style="background:#8e44ad;"></i>Setrika ({{ $stats['count_setrika'] }})</span>
            <span><i class="status-dot d-inline-block me-1" style="background:#2980b9;"></i>Selesai ({{ $stats['count_selesai'] }})</span>
            <span><i class="status-dot d-inline-block me-1" style="background:#27ae60;"></i>Diambil ({{ $stats['count_diambil'] }})</span>
        </div>
    </div>

    <div class="row g-2">
        @php
            $stages = [
                ['step' => '1', 'name' => 'Diterima', 'sub' => $stats['count_diterima'] . ' antrean loket', 'active' => $stats['count_diterima'] > 0],
                ['step' => '2', 'name' => 'Dicuci', 'sub' => $stats['count_dicuci'] . ' dalam proses cuci', 'active' => $stats['count_dicuci'] > 0],
                ['step' => '3', 'name' => 'Setrika', 'sub' => $stats['count_setrika'] . ' tahap setrika', 'active' => $stats['count_setrika'] > 0],
                ['step' => '4', 'name' => 'Selesai', 'sub' => $stats['count_selesai'] . ' siap diambil', 'active' => $stats['count_selesai'] > 0],
                ['step' => '5', 'name' => 'Diambil', 'sub' => $stats['count_diambil'] . ' telah diserahkan', 'active' => $stats['count_diambil'] > 0],
            ];
        @endphp
        @foreach($stages as $st)
            <div class="col-6 col-md">
                <div class="p-2 px-3 rounded-3 border d-flex align-items-center gap-2 stage-box {{ $st['active'] ? 'is-active' : '' }}">
                    <span class="badge rounded-circle d-flex align-items-center justify-content-center stage-badge">
                        {{ $st['step'] }}
                    </span>
                    <div>
                        <div class="fw-semibold text-dark" style="font-size: 12.5px;">{{ $st['name'] }}</div>
                        <div class="text-muted" style="font-size: 11px;">{{ $st['sub'] }}</div>
                    </div>
                </div>
            </div>
        @endforeach
    </div>
</div>

<div class="row g-4">
    <div class="col-lg-8">
        <div class="pure-card overflow-hidden">
            <div class="p-4 pb-3 d-flex flex-wrap justify-content-between align-items-center gap-2 border-bottom" style="border-color: #edf6fb !important;">
                <div>
                    <h2 class="h6 fw-bold text-dark mb-0">Recent Orders</h2>
                    <small class="text-muted">Live laundry intake and status monitor across active counters</small>
                </div>

                <form method="GET" action="{{ route('admin.dashboard') }}" class="d-flex gap-2">
                    <input type="text" name="q" value="{{ request('q') }}" class="form-control form-control-sesarana form-control-sm" placeholder="Search Order ID, Customer...">
                    <select name="status" onchange="this.form.submit()" class="form-select form-select-sesarana form-select-sm" style="min-width: 165px;">
                        <option value="">All Statuses</option>
                        @foreach(\App\Enums\OrderStatus::cases() as $st)
                            <option value="{{ $st->value }}" {{ request('status') === $st->value ? 'selected' : '' }}>{{ $st->value }}</option>
                        @endforeach
                    </select>
                </form>
            </div>

            <div class="table-responsive">
                <table class="table-sesarana">
                    <thead>
                        <tr>
                            <th>Order ID</th>
                            <th>Customer &amp; Phone</th>
                            <th>Service Type</th>
                            <th class="text-end">Load</th>
                            <th class="text-end">Total Price</th>
                            <th>Status</th>
                            <th>Est. Finish</th>
                        </tr>
                    </thead>
                    <tbody>
                        @forelse($recentOrders as $order)
                            <tr>
                                <td class="tabular-nums fw-bold">
                                    <a href="{{ route('admin.orders.show', $order) }}" class="text-decoration-none" style="color: #00658f;">
                                        #ORD-{{ str_pad((string) $order->id, 4, '0', STR_PAD_LEFT) }}
                                    </a>
                                </td>
                                <td>
                                    <div class="fw-semibold text-dark">{{ $order->customer_name }}</div>
                                    <div class="text-muted tabular-nums" style="font-size: 12px;">{{ $order->customer_phone }}</div>
                                </td>
                                <td>
                                    <div class="fw-medium text-dark">{{ $order->service->name ?? '-' }}</div>
                                </td>
                                <td class="text-end tabular-nums fw-medium">{{ number_format($order->weight_kg, 1) }} kg</td>
                                <td class="text-end tabular-nums fw-bold text-dark">Rp {{ number_format($order->total_price, 0, ',', '.') }}</td>
                                <td>
                                    <span class="status-pill status-{{ $order->current_status->value }}">
                                        <span class="status-dot"></span>
                                        {{ $order->current_status->value }}
                                    </span>
                                </td>
                                <td class="text-muted tabular-nums" style="font-size: 12px;">
                                    {{ $order->estimated_completion_at?->format('d M, H:i') }}
                                </td>
                            </tr>
                        @empty
                            <tr>
                                <td colspan="7" class="text-center py-5 text-muted">
                                    Belum ada data pesanan yang sesuai filter.
                                </td>
                            </tr>
                        @endforelse
                    </tbody>
                </table>
            </div>

            @if($recentOrders->hasPages())
                <div class="p-3 border-top d-flex justify-content-between align-items-center" style="border-color: #edf6fb !important;">
                    <small class="text-muted">Showing {{ $recentOrders->firstItem() }}–{{ $recentOrders->lastItem() }} of {{ $recentOrders->total() }} records</small>
                    {{ $recentOrders->links('pagination::bootstrap-5') }}
                </div>
            @endif
        </div>
    </div>

    <div class="col-lg-4">
        <div class="pure-card p-4 mb-4">
            <div class="d-flex justify-content-between align-items-center mb-3">
                <h3 class="h6 fw-bold text-dark mb-0">Quick Operational Actions</h3>
                <span class="badge rounded-pill" style="background: #eafaf1; color: #1e8449;">API Synced</span>
            </div>
            <div class="d-grid gap-2">
                <a href="{{ route('admin.orders.create') }}" class="btn-sesarana justify-content-center py-2">
                    + Catat Pesanan Loket Baru
                </a>
                <a href="{{ route('admin.orders.index', ['status' => 'Selesai']) }}" class="btn-sesarana-secondary justify-content-center py-2">
                    Cek Pesanan Siap Diambil ({{ $stats['count_selesai'] }})
                </a>
                <a href="{{ route('admin.services.create') }}" class="btn-sesarana-secondary justify-content-center py-2">
                    + Tambah Paket Layanan Baru
                </a>
            </div>
        </div>

        <div class="pure-card p-4">
            <h3 class="h6 fw-bold text-dark mb-3">Shift Briefing &amp; SOP</h3>
            <div class="p-3 rounded-3 mb-2" style="background: #f4fafe; border-left: 3px solid #4b9bcb;">
                <div class="fw-semibold text-dark" style="font-size: 12.5px;">Urutan Status Wajib (State Machine)</div>
                <p class="text-muted mb-0 mt-1" style="font-size: 12px;">
                    Perubahan status mengikuti alur berurutan: <strong>Diterima &rarr; Dicuci &rarr; Setrika &rarr; Selesai &rarr; Diambil</strong>.
                </p>
            </div>
            <div class="p-3 rounded-3" style="background: #eafaf1; border-left: 3px solid #27ae60;">
                <div class="fw-semibold text-dark" style="font-size: 12.5px;">Sinkronisasi Aplikasi Pelanggan</div>
                <p class="text-muted mb-0 mt-1" style="font-size: 12px;">
                    Setiap pembaruan status dan layanan otomatis tercatat di tabel riwayat dan langsung terbaca di aplikasi Flutter pelanggan.
                </p>
            </div>
        </div>
    </div>
</div>
@endsection

@push('styles')
<style>
    .stage-box {
        background-color: #fafcfe;
        border-color: #e4f0f7 !important;
    }
    .stage-box.is-active {
        background-color: #f3fafe;
        border-color: #bce0f5 !important;
    }
    .stage-badge {
        width: 24px;
        height: 24px;
        background-color: #cbdbe6;
    }
    .stage-box.is-active .stage-badge {
        background-color: #4b9bcb;
    }
</style>
@endpush