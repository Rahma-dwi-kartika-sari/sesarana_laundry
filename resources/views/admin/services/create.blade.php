@extends('layouts.admin')

@section('title', 'Add New Laundry Service')

@section('content')
<div class="d-flex justify-content-between align-items-end mb-4">
    <div>
        <div class="breadcrumb-tag">Operations Console / Services / Add New</div>
        <h1 class="page-heading">Add New Laundry Service</h1>
    </div>
    <a href="{{ route('admin.services.index') }}" class="btn-sesarana-secondary">&larr; Back to Services</a>
</div>

<div class="row">
    <div class="col-lg-8">
        <div class="pure-card p-4">
            <form method="POST" action="{{ route('admin.services.store') }}">
                @csrf
                <div class="mb-3">
                    <label for="name" class="form-label fw-semibold">Service Display Name *</label>
                    <input type="text" id="name" name="name" value="{{ old('name') }}" class="form-control form-control-sesarana"
                           placeholder="Contoh: Cuci Setrika Wangi Express" required>
                </div>

                <div class="mb-3">
                    <label for="description" class="form-label fw-semibold">Description &amp; Process Scope</label>
                    <textarea id="description" name="description" rows="3" class="form-control form-control-sesarana"
                              placeholder="Jelaskan cakupan layanan (cuci, kering, setrika uap, kemasan)...">{{ old('description') }}</textarea>
                </div>

                <div class="row g-3 mb-4">
                    <div class="col-md-6">
                        <label for="price_per_kg" class="form-label fw-semibold">Base Price per Kilogram (Rp) *</label>
                        <input type="number" step="500" min="0" id="price_per_kg" name="price_per_kg" value="{{ old('price_per_kg', '8000') }}"
                               class="form-control form-control-sesarana tabular-nums" required>
                    </div>
                    <div class="col-md-6">
                        <label for="estimated_duration_hours" class="form-label fw-semibold">Standard Turnaround Duration (Hours) *</label>
                        <input type="number" min="1" id="estimated_duration_hours" name="estimated_duration_hours" value="{{ old('estimated_duration_hours', '48') }}"
                               class="form-control form-control-sesarana tabular-nums" required>
                    </div>
                </div>

                <div class="form-check form-switch mb-4">
                    <input class="form-check-input" type="checkbox" id="is_active" name="is_active" value="1" checked>
                    <label class="form-check-label fw-semibold" for="is_active">Service is Active (Tampil di kasir &amp; aplikasi pelanggan)</label>
                </div>

                <div class="d-flex justify-content-end gap-2">
                    <a href="{{ route('admin.services.index') }}" class="btn btn-light border">Cancel</a>
                    <button type="submit" class="btn-sesarana">Save Service</button>
                </div>
            </form>
        </div>
    </div>
</div>
@endsection
