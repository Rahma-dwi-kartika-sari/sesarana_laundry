@extends('layouts.admin')

@section('title', 'Laundry Service Management')

@section('content')
<div class="d-flex flex-wrap justify-content-between align-items-end gap-3 mb-4">
    <div>
        <div class="breadcrumb-tag">Operations Console / Services Catalog</div>
        <h1 class="page-heading">Laundry Service Management</h1>
        <p class="text-muted mb-0 mt-1" style="font-size: 13.5px;">
            Configure laundry offerings, per-kilogram pricing tiers, turnaround SLA, and mobile app catalog visibility.
        </p>
    </div>

    <a href="{{ route('admin.services.create') }}" class="btn-sesarana">
        + Add New Service
    </a>
</div>

<div class="row g-3 mb-4">
    <div class="col-md-4">
        <div class="kpi-tile">
            <div class="kpi-label">Service Availability</div>
            <div class="kpi-value">{{ $activeCount }} Active Services</div>
            <small class="text-muted">{{ $inactiveCount }} archived / inactive • Total {{ $allCount }} paket</small>
        </div>
    </div>
    <div class="col-md-4">
        <div class="kpi-tile">
            <div class="kpi-label">Most Popular Service</div>
            <div class="kpi-value" style="font-size: 22px;">{{ $mostPopular->name ?? '-' }}</div>
            <small style="color: #00658f;">{{ $mostPopular->orders_count ?? 0 }} pesanan tercatat</small>
        </div>
    </div>
    <div class="col-md-4">
        <div class="kpi-tile">
            <div class="kpi-label">Average Turnaround SLA</div>
            <div class="kpi-value">{{ $avgTurnaround }} Hours</div>
            <small class="text-muted">Rata-rata estimasi penyelesaian layanan aktif</small>
        </div>
    </div>
</div>

<div class="pure-card overflow-hidden">
    <div class="p-3 px-4 border-bottom d-flex flex-wrap justify-content-between align-items-center gap-2" style="border-color: #edf6fb !important;">
        <div class="d-flex gap-2">
            <a href="{{ route('admin.services.index', ['status' => 'all']) }}"
               class="btn btn-sm rounded-pill px-3 fw-semibold {{ $filter === 'all' ? 'btn-primary' : 'btn-light border text-muted' }}"
               style="{{ $filter === 'all' ? 'background:#132c3d; border-color:#132c3d;' : '' }}">
                All Services ({{ $allCount }})
            </a>
            <a href="{{ route('admin.services.index', ['status' => 'active']) }}"
               class="btn btn-sm rounded-pill px-3 fw-semibold {{ $filter === 'active' ? 'btn-primary' : 'btn-light border text-muted' }}"
               style="{{ $filter === 'active' ? 'background:#132c3d; border-color:#132c3d;' : '' }}">
                Active ({{ $activeCount }})
            </a>
            <a href="{{ route('admin.services.index', ['status' => 'inactive']) }}"
               class="btn btn-sm rounded-pill px-3 fw-semibold {{ $filter === 'inactive' ? 'btn-primary' : 'btn-light border text-muted' }}"
               style="{{ $filter === 'inactive' ? 'background:#132c3d; border-color:#132c3d;' : '' }}">
                Inactive ({{ $inactiveCount }})
            </a>
        </div>

        <form method="GET" action="{{ route('admin.services.index') }}" class="d-flex gap-2">
            <input type="hidden" name="status" value="{{ $filter }}">
            <input type="text" name="q" value="{{ request('q') }}" class="form-control form-control-sesarana form-control-sm"
                   placeholder="Search service name or description...">
        </form>
    </div>

    <div class="table-responsive">
        <table class="table-sesarana">
            <thead>
                <tr>
                    <th>Service Name</th>
                    <th>Description</th>
                    <th class="text-end">Unit Pricing</th>
                    <th>Processing SLA</th>
                    <th>Status</th>
                    <th class="text-end">Actions</th>
                </tr>
            </thead>
            <tbody>
                @forelse($services as $service)
                    <tr>
                        <td>
                            <div class="fw-bold text-dark">{{ $service->name }}</div>
                            <div class="text-muted tabular-nums" style="font-size: 11px;">CODE: SRV-{{ str_pad((string) $service->id, 3, '0', STR_PAD_LEFT) }}</div>
                        </td>
                        <td style="max-width: 320px;">
                            <span class="text-muted">{{ $service->description ?: '-' }}</span>
                        </td>
                        <td class="text-end tabular-nums fw-bold text-dark">
                            Rp {{ number_format($service->price_per_kg, 0, ',', '.') }} <span class="fw-normal text-muted">/ kg</span>
                        </td>
                        <td>
                            <span class="badge rounded-pill" style="background: #eaf5fc; color: #00658f;">
                                {{ $service->estimated_duration_hours }} Hours ({{ round($service->estimated_duration_hours / 24, 1) }} Days)
                            </span>
                        </td>
                        <td>
                            <form method="POST" action="{{ route('admin.services.toggle', $service) }}" class="d-inline">
                                @csrf
                                @method('PATCH')
                                <button type="submit" class="btn btn-sm rounded-pill px-3 fw-semibold border-0"
                                        style="background: {{ $service->is_active ? '#eafaf1' : '#f2f4f7' }}; color: {{ $service->is_active ? '#1e8449' : '#627d90' }};">
                                    ● {{ $service->is_active ? 'Active' : 'Inactive' }}
                                </button>
                            </form>
                        </td>
                        <td class="text-end">
                            <a href="{{ route('admin.services.edit', $service) }}" class="btn btn-sm btn-sesarana-secondary">
                                Edit
                            </a>
                        </td>
                    </tr>
                @empty
                    <tr>
                        <td colspan="6" class="text-center py-5 text-muted">
                            Belum ada data layanan laundry.
                        </td>
                    </tr>
                @endforelse
            </tbody>
        </table>
    </div>
</div>
@endsection
