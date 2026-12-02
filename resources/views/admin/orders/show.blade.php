@extends('layouts.admin')

@section('title', 'Order #ORD-' . str_pad((string) $order->id, 4, '0', STR_PAD_LEFT))

@section('content')
@php
    $orderCode = '#ORD-' . str_pad((string) $order->id, 4, '0', STR_PAD_LEFT);
@endphp

<div class="d-flex flex-wrap justify-content-between align-items-end gap-3 mb-4">
    <div>
        <div class="breadcrumb-tag">Operations Console / Orders / {{ $orderCode }}</div>
        <div class="d-flex align-items-center gap-3">
            <h1 class="page-heading tabular-nums">Order {{ $orderCode }}</h1>
            <span class="status-pill status-{{ $order->current_status->value }}">
                <span class="status-dot"></span>
                {{ $order->current_status->value }}
            </span>
        </div>
    </div>

    <div class="d-flex gap-2">
        <a href="{{ route('admin.orders.index') }}" class="btn-sesarana-secondary">
            &larr; Back to Orders
        </a>
        <button type="button" onclick="window.print()" class="btn-sesarana-secondary">
            Print Receipt
        </button>
        @if($order->current_status !== \App\Enums\OrderStatus::Diambil)
            <a href="{{ route('admin.orders.status.edit', $order) }}" class="btn-sesarana">
                Update Status
            </a>
        @endif
    </div>
</div>

<div class="row g-3 mb-4">
    <div class="col-6 col-xl-3">
        <div class="kpi-tile">
            <div class="kpi-label">Total Net Weight</div>
            <div class="kpi-value">{{ number_format($order->weight_kg, 1) }} <span class="fs-6 fw-normal text-muted">kg</span></div>
            <small class="text-muted">Verified counter scale</small>
        </div>
    </div>
    <div class="col-6 col-xl-3">
        <div class="kpi-tile">
            <div class="kpi-label">Total Bill &amp; Rate</div>
            <div class="kpi-value">Rp {{ number_format($order->total_price, 0, ',', '.') }}</div>
            <small class="text-muted tabular-nums">Rate: Rp {{ number_format($order->unit_price, 0, ',', '.') }} / kg</small>
        </div>
    </div>
    <div class="col-6 col-xl-3">
        <div class="kpi-tile">
            <div class="kpi-label">Intake Timestamp</div>
            <div class="kpi-value" style="font-size: 22px;">{{ $order->created_at?->format('H:i') }} <span class="fs-6 fw-normal text-muted">WIB</span></div>
            <small class="text-muted">{{ $order->created_at?->format('d M Y') }}</small>
        </div>
    </div>
    <div class="col-6 col-xl-3">
        <div class="kpi-tile">
            <div class="kpi-label">Target Completion</div>
            <div class="kpi-value" style="font-size: 22px;">{{ $order->estimated_completion_at?->format('d M, H:i') }}</div>
            <small style="color: #1e8449;">SLA {{ $order->estimated_duration_hours }} Hours</small>
        </div>
    </div>
</div>

<div class="row g-4">
    <div class="col-lg-7">
        <div class="pure-card p-4 mb-4">
            <div class="d-flex justify-content-between align-items-center mb-3">
                <h2 class="h6 fw-bold text-dark mb-0">Customer Identification</h2>
                <span class="badge rounded-pill" style="background: #eaf5fc; color: #00658f;">
                    {{ $order->user_id ? 'ACCOUNT ID: #CUST-' . str_pad((string) $order->user_id, 4, '0', STR_PAD_LEFT) : 'WALK-IN GUEST' }}
                </span>
            </div>

            <div class="d-flex align-items-center gap-3 mb-3">
                <div class="admin-avatar" style="width: 48px; height: 48px; font-size: 16px;">
                    {{ strtoupper(substr($order->customer_name, 0, 2)) }}
                </div>
                <div>
                    <div class="fw-bold text-dark fs-6">
                        {{ $order->customer_name }}
                        @if($order->user_id)
                            <span class="badge rounded-pill ms-1" style="background:#eafaf1; color:#1e8449; font-size:11px;">Registered Member</span>
                        @endif
                    </div>
                    <div class="text-muted tabular-nums">{{ $order->customer_phone }}</div>
                    @if($order->customer?->address)
                        <div class="text-muted" style="font-size: 12.5px;">{{ $order->customer->address }}</div>
                    @endif
                </div>
            </div>

            <div class="row g-2 pt-3 border-top text-center" style="border-color: #edf6fb !important;">
                <div class="col-4">
                    <div class="text-muted" style="font-size: 11px;">TOTAL ORDERS</div>
                    <div class="fw-bold text-dark">{{ $order->customer ? $order->customer->orders->count() : 1 }} Orders</div>
                </div>
                <div class="col-4">
                    <div class="text-muted" style="font-size: 11px;">INTAKE OPERATOR</div>
                    <div class="fw-bold text-dark">{{ $order->creator->name ?? 'Admin' }}</div>
                </div>
                <div class="col-4">
                    <div class="text-muted" style="font-size: 11px;">PICKED UP AT</div>
                    <div class="fw-bold text-dark">{{ $order->picked_up_at ? $order->picked_up_at->format('d M, H:i') : 'Belum diambil' }}</div>
                </div>
            </div>
        </div>

        <div class="pure-card p-4">
            <div class="d-flex justify-content-between align-items-center mb-3">
                <h2 class="h6 fw-bold text-dark mb-0">Service Specification</h2>
                <span class="badge rounded-pill" style="background: #eaf5fc; color: #00658f;">SERVICE #{{ $order->service_id }}</span>
            </div>

            <div class="row g-3 mb-3">
                <div class="col-md-6">
                    <div class="text-muted" style="font-size: 11px;">SERVICE CATEGORY</div>
                    <div class="fw-bold text-dark fs-6">{{ $order->service->name ?? '-' }}</div>
                    <p class="text-muted mb-0 mt-1" style="font-size: 12.5px;">
                        {{ $order->service->description ?? 'Standard laundry processing' }}
                    </p>
                </div>
                <div class="col-md-6">
                    <div class="p-3 rounded-3" style="background: #f4fafe; border: 1px solid #d7ebf7;">
                        <div class="d-flex justify-content-between mb-1">
                            <span class="text-muted" style="font-size: 12px;">Unit Weight</span>
                            <span class="fw-bold text-dark tabular-nums">{{ number_format($order->weight_kg, 2) }} kg</span>
                        </div>
                        <div class="d-flex justify-content-between mb-1">
                            <span class="text-muted" style="font-size: 12px;">Unit Pricing</span>
                            <span class="fw-bold text-dark tabular-nums">Rp {{ number_format($order->unit_price, 0, ',', '.') }} / kg</span>
                        </div>
                        <div class="d-flex justify-content-between">
                            <span class="text-muted" style="font-size: 12px;">Turnaround SLA</span>
                            <span class="fw-bold text-primary">{{ $order->estimated_duration_hours }} Hours</span>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <div class="col-lg-5">
        <div class="pure-card p-4">
            <div class="d-flex justify-content-between align-items-center mb-4">
                <h2 class="h6 fw-bold text-dark mb-0">Order Progression History</h2>
                <span class="badge rounded-pill" style="background: #eaf5fc; color: #00658f;">
                    {{ $order->histories->count() }} Logs
                </span>
            </div>

            <div class="position-relative ps-4" style="border-left: 2px solid #d1e9f6;">
                @foreach($order->histories as $history)
                    <div class="mb-4 position-relative">
                        <span class="position-absolute rounded-circle"
                              style="width: 12px; height: 12px; background: #4b9bcb; border: 2px solid #fff; left: -31px; top: 4px; box-shadow: 0 0 0 2px #a9d9f5;"></span>
                        <div class="d-flex justify-content-between align-items-center">
                            <span class="fw-bold text-dark">{{ $history->status->value }}</span>
                            <span class="text-muted tabular-nums" style="font-size: 11.5px;">
                                {{ $history->changed_at?->format('d M Y, H:i') }} WIB
                            </span>
                        </div>
                        <div class="p-2 px-3 rounded-3 mt-1" style="background: #f7fbff; border: 1px solid #e3f1fa; font-size: 12.5px;">
                            <div>{{ $history->note ?: 'Status diperbarui oleh petugas.' }}</div>
                            <div class="text-muted mt-1" style="font-size: 11px;">
                                Operator: {{ $history->changer->name ?? 'System' }}
                            </div>
                        </div>
                    </div>
                @endforeach
            </div>

            @if($order->current_status !== \App\Enums\OrderStatus::Diambil)
                <div class="d-grid mt-3">
                    <a href="{{ route('admin.orders.status.edit', $order) }}" class="btn-sesarana justify-content-center py-2">
                        Advance / Update Status &rarr;
                    </a>
                </div>
            @endif
        </div>
    </div>
</div>
@endsection
