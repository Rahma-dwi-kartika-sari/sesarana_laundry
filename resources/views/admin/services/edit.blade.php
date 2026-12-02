@extends('layouts.admin')

@section('title', 'Edit Service: ' . $service->name)

@section('content')
<div class="d-flex flex-wrap justify-content-between align-items-end gap-3 mb-4">
    <div>
        <div class="breadcrumb-tag">Operations Console / Services / Edit Service #SRV-{{ str_pad((string) $service->id, 3, '0', STR_PAD_LEFT) }}</div>
        <h1 class="page-heading">Edit Laundry Service: {{ $service->name }}</h1>
        <p class="text-muted mb-0 mt-1" style="font-size: 13.5px;">
            Update pricing rates, turnaround duration, customer-facing description, and operational status.
        </p>
    </div>

    <a href="{{ route('admin.services.index') }}" class="btn-sesarana-secondary">
        &larr; Back to Catalog
    </a>
</div>

<div class="row g-4">
    <div class="col-lg-8">
        <div class="pure-card p-4">
            <form method="POST" action="{{ route('admin.services.update', $service) }}">
                @csrf
                @method('PATCH')

                <h2 class="h6 fw-bold text-dark mb-3">1. General Information</h2>
                <div class="mb-3">
                    <label for="name" class="form-label fw-semibold">Service Display Name *</label>
                    <input type="text" id="name" name="name" value="{{ old('name', $service->name) }}"
                           class="form-control form-control-sesarana" oninput="updatePreview()" required>
                </div>

                <div class="mb-4">
                    <label for="description" class="form-label fw-semibold">Detailed Operational Scope &amp; Customer Pitch</label>
                    <textarea id="description" name="description" rows="3"
                              class="form-control form-control-sesarana" oninput="updatePreview()">{{ old('description', $service->description) }}</textarea>
                </div>

                <h2 class="h6 fw-bold text-dark mb-3">2. Commercial &amp; Operational Parameters</h2>
                <div class="row g-3 mb-4">
                    <div class="col-md-6">
                        <label for="price_per_kg" class="form-label fw-semibold">Base Price per Kilogram (Rp) *</label>
                        <input type="number" step="500" min="0" id="price_per_kg" name="price_per_kg"
                               value="{{ old('price_per_kg', (int) $service->price_per_kg) }}"
                               class="form-control form-control-sesarana tabular-nums" oninput="updatePreview()" required>
                    </div>
                    <div class="col-md-6">
                        <label for="estimated_duration_hours" class="form-label fw-semibold">Standard Turnaround Duration (Hours) *</label>
                        <input type="number" min="1" id="estimated_duration_hours" name="estimated_duration_hours"
                               value="{{ old('estimated_duration_hours', $service->estimated_duration_hours) }}"
                               class="form-control form-control-sesarana tabular-nums" oninput="updatePreview()" required>
                    </div>
                </div>

                <h2 class="h6 fw-bold text-dark mb-3">3. Availability &amp; Status</h2>
                <div class="p-3 rounded-3 mb-4 d-flex justify-content-between align-items-center"
                     style="background: #f4fafe; border: 1px solid #d7ebf7;">
                    <div>
                        <div class="fw-bold text-dark">Service is Active</div>
                        <div class="text-muted" style="font-size: 12px;">
                            Jika dinonaktifkan, layanan tidak akan muncul di aplikasi pelanggan maupun pilihan transaksi baru.
                        </div>
                    </div>
                    <div class="form-check form-switch m-0">
                        <input class="form-check-input" type="checkbox" name="is_active" value="1"
                               style="width: 44px; height: 22px;" {{ old('is_active', $service->is_active) ? 'checked' : '' }}>
                    </div>
                </div>

                <div class="d-flex justify-content-end gap-2">
                    <a href="{{ route('admin.services.index') }}" class="btn btn-light border px-4">Discard Changes</a>
                    <button type="submit" class="btn-sesarana px-4">Save Service Changes</button>
                </div>
            </form>
        </div>
    </div>

    <div class="col-lg-4">
        <div class="pure-card p-4 mb-4">
            <div class="d-flex justify-content-between align-items-center mb-3">
                <span class="kpi-label">Customer App Card Preview</span>
                <span class="badge rounded-pill" style="background: #eaf5fc; color: #00658f;">Live Preview</span>
            </div>

            <div class="p-3 rounded-3" style="background: #f6fbff; border: 1px solid #d7ebf7;">
                <div class="fw-bold text-dark fs-6 mb-1" id="previewName">{{ $service->name }}</div>
                <p class="text-muted mb-3" style="font-size: 12px;" id="previewDesc">{{ $service->description ?: 'Layanan laundry SESARANA' }}</p>
                <div class="d-flex justify-content-between align-items-end">
                    <div>
                        <div class="text-muted" style="font-size: 10.5px;">Price rate</div>
                        <div class="fw-bold tabular-nums fs-5" style="color: #00658f;" id="previewPrice">
                            Rp {{ number_format($service->price_per_kg, 0, ',', '.') }} / kg
                        </div>
                    </div>
                    <div class="text-end">
                        <div class="text-muted" style="font-size: 10.5px;">Turnaround</div>
                        <div class="fw-bold text-dark" id="previewHours">{{ $service->estimated_duration_hours }} Hours</div>
                    </div>
                </div>
            </div>
        </div>

        <div class="pure-card p-4">
            <h3 class="h6 fw-bold text-dark mb-3">Service Performance</h3>
            <div class="row g-2">
                <div class="col-6">
                    <div class="p-3 rounded-3" style="background: #f7fbff;">
                        <div class="text-muted" style="font-size: 11px;">Total Processed</div>
                        <div class="fw-bold text-dark fs-5 tabular-nums">{{ number_format((float) $service->orders_sum_weight_kg, 1) }} kg</div>
                    </div>
                </div>
                <div class="col-6">
                    <div class="p-3 rounded-3" style="background: #f7fbff;">
                        <div class="text-muted" style="font-size: 11px;">Order Share</div>
                        <div class="fw-bold text-dark fs-5 tabular-nums">{{ $revenueShare }}%</div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

@push('scripts')
<script>
    function updatePreview() {
        const name = document.getElementById('name').value.trim() || '-';
        const desc = document.getElementById('description').value.trim() || 'Layanan laundry SESARANA';
        const price = parseFloat(document.getElementById('price_per_kg').value) || 0;
        const hours = document.getElementById('estimated_duration_hours').value || 0;

        document.getElementById('previewName').textContent = name;
        document.getElementById('previewDesc').textContent = desc;
        document.getElementById('previewPrice').textContent = 'Rp ' + Math.round(price).toLocaleString('id-ID') + ' / kg';
        document.getElementById('previewHours').textContent = hours + ' Hours';
    }
</script>
@endpush
@endsection
