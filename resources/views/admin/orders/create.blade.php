@extends('layouts.admin')

@section('title', 'Record New Laundry Order')

@section('content')
<div class="d-flex flex-wrap justify-content-between align-items-end gap-3 mb-4">
    <div>
        <div class="breadcrumb-tag">Operations Console / Orders / Create Order</div>
        <h1 class="page-heading">Record New Laundry Order</h1>
        <p class="text-muted mb-0 mt-1" style="font-size: 13.5px;">
            Enter customer details, weigh laundry batch, and calculate service estimates for counter intake.
        </p>
    </div>

    <a href="{{ route('admin.orders.index') }}" class="btn-sesarana-secondary">
        &larr; Back to Orders
    </a>
</div>

<form method="POST" action="{{ route('admin.orders.store') }}" id="createOrderForm">
    @csrf
    <div class="row g-4">
        <div class="col-lg-8">
            <div class="pure-card p-4 mb-4">
                <div class="d-flex justify-content-between align-items-center mb-3">
                    <h2 class="h6 fw-bold text-dark mb-0">
                        <span class="text-primary me-1">•</span> 1. Customer Identification
                    </h2>
                    <span class="badge rounded-pill" style="background: #eaf5fc; color: #00658f;">INTAKE STEP 1</span>
                </div>

                <div class="mb-3">
                    <label for="user_id" class="form-label fw-semibold" style="font-size: 13px;">Pilih Pelanggan Terdaftar (Opsional)</label>
                    <select name="user_id" id="user_id" class="form-select form-select-sesarana" onchange="handleCustomerSelect()">
                        <option value="">-- Pelanggan Baru / Walk-In (Isi Manual di Bawah) --</option>
                        @foreach($customers as $cust)
                            <option value="{{ $cust->id }}"
                                    data-name="{{ $cust->name }}"
                                    data-phone="{{ $cust->phone }}"
                                    data-orders="{{ $cust->orders_count }}"
                                    {{ (string) old('user_id') === (string) $cust->id ? 'selected' : '' }}>
                                {{ $cust->name }} ({{ $cust->phone }}) — {{ $cust->orders_count }} pesanan
                            </option>
                        @endforeach
                    </select>
                </div>

                <div id="memberBanner" class="p-3 rounded-3 mb-3 d-none" style="background: #eafaf1; border: 1px solid #bcead0;">
                    <div class="d-flex justify-content-between align-items-center">
                        <div>
                            <div class="fw-bold text-success" style="font-size: 13px;">Existing Member Selected</div>
                            <div class="text-muted" id="memberBannerText" style="font-size: 12px;"></div>
                        </div>
                        <button type="button" onclick="resetCustomerToWalkIn()" class="btn btn-sm btn-light border">Switch to Walk-In</button>
                    </div>
                </div>

                <div class="row g-3">
                    <div class="col-md-6">
                        <label for="customer_name" class="form-label fw-semibold" style="font-size: 13px;">Customer Full Name *</label>
                        <input type="text" id="customer_name" name="customer_name" value="{{ old('customer_name') }}"
                               class="form-control form-control-sesarana" placeholder="Contoh: Budi Santoso" oninput="updateSlip()">
                    </div>
                    <div class="col-md-6">
                        <label for="customer_phone" class="form-label fw-semibold" style="font-size: 13px;">WhatsApp / Phone Number *</label>
                        <input type="text" id="customer_phone" name="customer_phone" value="{{ old('customer_phone') }}"
                               class="form-control form-control-sesarana tabular-nums" placeholder="081234567890" oninput="updateSlip()">
                    </div>
                </div>
            </div>

            <div class="pure-card p-4 mb-4">
                <div class="d-flex justify-content-between align-items-center mb-3">
                    <h2 class="h6 fw-bold text-dark mb-0">
                        <span class="text-primary me-1">•</span> 2. Service &amp; Laundry Batch
                    </h2>
                    <span class="badge rounded-pill" style="background: #eaf5fc; color: #00658f;">INTAKE STEP 2</span>
                </div>

                <label class="form-label fw-semibold mb-2" style="font-size: 13px;">Select Laundry Service Package *</label>
                <div class="row g-3 mb-4">
                    @foreach($services as $index => $service)
                        @php
                            $checked = old('service_id') ? (string) old('service_id') === (string) $service->id : $index === 0;
                        @endphp
                        <div class="col-md-6">
                            <label class="d-block p-3 rounded-3 border h-100 service-option-card" style="cursor: pointer; border-color: #d7ebf7; background: #fafdff;">
                                <div class="d-flex justify-content-between align-items-start mb-1">
                                    <div class="form-check">
                                        <input class="form-check-input service-radio" type="radio" name="service_id"
                                               value="{{ $service->id }}"
                                               data-name="{{ $service->name }}"
                                               data-price="{{ $service->price_per_kg }}"
                                               data-hours="{{ $service->estimated_duration_hours }}"
                                               onchange="updateSlip()"
                                               {{ $checked ? 'checked' : '' }} required>
                                        <span class="fw-bold text-dark">{{ $service->name }}</span>
                                    </div>
                                    <span class="badge rounded-pill" style="background: #eaf5fc; color: #00658f; font-size: 10.5px;">
                                        {{ $service->estimated_duration_hours }} Hours
                                    </span>
                                </div>
                                <p class="text-muted mb-2 ps-4" style="font-size: 12px;">
                                    {{ $service->description ?: 'Layanan standar kebersihan dan higienitas SESARANA.' }}
                                </p>
                                <div class="ps-4 fw-bold tabular-nums" style="color: #00658f;">
                                    Rp {{ number_format($service->price_per_kg, 0, ',', '.') }} / kg
                                </div>
                            </label>
                        </div>
                    @endforeach
                </div>

                <div class="row g-3 align-items-end">
                    <div class="col-md-6">
                        <label for="weight_kg" class="form-label fw-semibold" style="font-size: 13px;">Batch Weight (kg) *</label>
                        <div class="input-group">
                            <input type="number" step="0.1" min="0.1" max="500" id="weight_kg" name="weight_kg"
                                   value="{{ old('weight_kg', '3.0') }}"
                                   class="form-control form-control-sesarana tabular-nums fw-bold" oninput="updateSlip()" required>
                            <span class="input-group-text bg-light border-start-0">kg</span>
                            <button type="button" class="btn btn-outline-secondary" onclick="adjustWeight(0.5)">+0.5</button>
                            <button type="button" class="btn btn-outline-secondary" onclick="adjustWeight(1.0)">+1.0</button>
                        </div>
                    </div>
                    <div class="col-md-6">
                        <div class="p-2 px-3 rounded-3" style="background: #f4fafe; border: 1px solid #d7ebf7;">
                            <div class="text-muted" style="font-size: 11px;">Rate Base &amp; Turnaround</div>
                            <div class="fw-bold text-dark tabular-nums" id="rateInfoText">-</div>
                        </div>
                    </div>
                </div>
            </div>

            <div class="pure-card p-4">
                <div class="d-flex justify-content-between align-items-center mb-3">
                    <h2 class="h6 fw-bold text-dark mb-0">
                        <span class="text-primary me-1">•</span> 3. Operational Instructions &amp; Notes
                    </h2>
                    <span class="badge rounded-pill" style="background: #eaf5fc; color: #00658f;">INTAKE STEP 3</span>
                </div>

                <label for="note" class="form-label fw-semibold" style="font-size: 13px;">Special Handling &amp; Washer Notes (Optional)</label>
                <textarea id="note" name="note" rows="3" class="form-control form-control-sesarana"
                          placeholder="Contoh: Pisahkan kemeja putih, noda kerah, atau pewangi lembut...">{{ old('note') }}</textarea>
            </div>
        </div>

        <div class="col-lg-4">
            <div class="pure-card p-4 position-sticky" style="top: 86px;">
                <div class="d-flex justify-content-between align-items-center pb-3 mb-3 border-bottom" style="border-color: #edf6fb !important;">
                    <span class="fw-bold text-dark">Order Intake Slip</span>
                    <span class="badge rounded-pill" style="background: #eaf5fc; color: #00658f;">#ORD-NEW</span>
                </div>

                <div class="mb-3">
                    <div class="text-uppercase text-muted fw-bold" style="font-size: 10.5px;">Counter Customer</div>
                    <div class="fw-bold text-dark fs-6" id="slipCustomerName">-</div>
                    <div class="text-muted tabular-nums" style="font-size: 12.5px;" id="slipCustomerPhone">-</div>
                </div>

                <div class="p-3 rounded-3 mb-3" style="background: #f6fbff; border: 1px solid #e1f0fa;">
                    <div class="d-flex justify-content-between mb-1">
                        <span class="fw-semibold text-dark" id="slipServiceName">-</span>
                        <span class="fw-bold text-dark tabular-nums" id="slipSubtotal">Rp 0</span>
                    </div>
                    <div class="text-muted tabular-nums" style="font-size: 12px;" id="slipCalcDetail">0 kg × Rp 0</div>
                    <hr class="my-2" style="border-color: #d7ebf7;">
                    <div class="d-flex justify-content-between" style="font-size: 12px;">
                        <span class="text-muted">Estimated Duration</span>
                        <span class="fw-semibold text-dark" id="slipDuration">-</span>
                    </div>
                </div>

                <div class="p-3 rounded-3 mb-4" style="background: #eaf7fc;">
                    <div class="text-uppercase fw-bold" style="font-size: 10.5px; color: #00658f;">Estimated Amount Due</div>
                    <div class="fw-bold tabular-nums" style="font-size: 28px; color: #132c3d;" id="slipTotal">Rp 0</div>
                    <div class="text-muted" style="font-size: 11.5px;">Pembayaran dilakukan saat pengambilan atau konfirmasi loket.</div>
                </div>

                <div class="d-grid gap-2">
                    <button type="submit" class="btn-sesarana justify-content-center py-2 fs-6">
                        Save &amp; Record Order
                    </button>
                    <a href="{{ route('admin.orders.index') }}" class="btn btn-light border text-muted">
                        Cancel &amp; Discard Entry
                    </a>
                </div>
            </div>
        </div>
    </div>
</form>

@push('scripts')
<script>
    function formatRupiah(num) {
        return 'Rp ' + Math.round(num).toLocaleString('id-ID');
    }

    function adjustWeight(delta) {
        const input = document.getElementById('weight_kg');
        const current = parseFloat(input.value) || 0;
        input.value = Math.max(0.1, (current + delta)).toFixed(1);
        updateSlip();
    }

    function handleCustomerSelect() {
        const select = document.getElementById('user_id');
        const opt = select.options[select.selectedIndex];
        const nameInput = document.getElementById('customer_name');
        const phoneInput = document.getElementById('customer_phone');
        const banner = document.getElementById('memberBanner');

        if (select.value) {
            nameInput.value = opt.dataset.name;
            phoneInput.value = opt.dataset.phone;
            nameInput.readOnly = true;
            phoneInput.readOnly = true;
            banner.classList.remove('d-none');
            document.getElementById('memberBannerText').textContent =
                opt.dataset.name + ' • Member terdaftar (' + opt.dataset.orders + ' pesanan sebelumnya)';
        } else {
            nameInput.readOnly = false;
            phoneInput.readOnly = false;
            banner.classList.add('d-none');
        }
        updateSlip();
    }

    function resetCustomerToWalkIn() {
        document.getElementById('user_id').value = '';
        document.getElementById('customer_name').value = '';
        document.getElementById('customer_phone').value = '';
        handleCustomerSelect();
    }

    function updateSlip() {
        const name = document.getElementById('customer_name').value.trim() || 'Walk-In Customer';
        const phone = document.getElementById('customer_phone').value.trim() || '-';
        const weight = parseFloat(document.getElementById('weight_kg').value) || 0;
        const selectedService = document.querySelector('.service-radio:checked');

        document.getElementById('slipCustomerName').textContent = name;
        document.getElementById('slipCustomerPhone').textContent = phone;

        if (selectedService) {
            const svcName = selectedService.dataset.name;
            const price = parseFloat(selectedService.dataset.price) || 0;
            const hours = selectedService.dataset.hours;
            const total = weight * price;

            document.getElementById('slipServiceName').textContent = svcName;
            document.getElementById('slipCalcDetail').textContent = weight.toFixed(1) + ' kg × ' + formatRupiah(price);
            document.getElementById('slipDuration').textContent = hours + ' Hours';
            document.getElementById('slipSubtotal').textContent = formatRupiah(total);
            document.getElementById('slipTotal').textContent = formatRupiah(total);
            document.getElementById('rateInfoText').textContent = formatRupiah(price) + ' / kg • Est. ' + hours + ' Jam';
        }
    }

    document.addEventListener('DOMContentLoaded', () => {
        if (document.getElementById('user_id').value) {
            handleCustomerSelect();
        }
        updateSlip();
    });
</script>
@endpush
@endsection
