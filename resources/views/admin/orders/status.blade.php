@extends('layouts.admin')

@section('title', 'Update Order Status')

@section('content')
@php
    $orderCode = '#ORD-' . str_pad((string) $order->id, 4, '0', STR_PAD_LEFT);
    $allStatuses = \App\Enums\OrderStatus::cases();
@endphp

<div class="d-flex flex-wrap justify-content-between align-items-end gap-3 mb-4">
    <div>
        <div class="breadcrumb-tag">Operations Console / Orders / {{ $orderCode }} / Update Status</div>
        <h1 class="page-heading">Update Order Status</h1>
        <p class="text-muted mb-0 mt-1" style="font-size: 13.5px;">
            Modify operational lifecycle stage and record handling notes for staff and customer tracking.
        </p>
    </div>

    <a href="{{ route('admin.orders.show', $order) }}" class="btn-sesarana-secondary">
        &larr; Back to Order Dossier
    </a>
</div>

<div class="row g-4">
    <div class="col-lg-8">
        <div class="pure-card p-4">
            <div class="p-3 rounded-3 mb-4 d-flex flex-wrap justify-content-between align-items-center gap-2"
                 style="background: #f2f9fe; border: 1px solid #d1e9f6;">
                <div class="d-flex align-items-center gap-3">
                    <div class="kpi-icon-box" style="background: #4b9bcb; color: #fff;">
                        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="22 12 18 12 15 21 9 3 6 12 2 12"/></svg>
                    </div>
                    <div>
                        <div class="text-uppercase fw-bold text-muted" style="font-size: 10.5px;">Current Active Status</div>
                        <div class="fw-bold text-dark fs-6">{{ $order->current_status->value }}</div>
                    </div>
                </div>
                <div class="text-end" style="font-size: 12px;">
                    <div class="text-muted">Order: <strong>{{ $orderCode }}</strong> • {{ $order->customer_name }}</div>
                    <div class="text-muted">{{ $order->service->name ?? '-' }} ({{ number_format($order->weight_kg, 1) }} kg)</div>
                </div>
            </div>

            @if($nextStatus)
                <form method="POST" action="{{ route('admin.orders.status.update', $order) }}">
                    @csrf
                    @method('PATCH')

                    <h2 class="h6 fw-bold text-dark mb-1">Select Target Operational Lifecycle Stage</h2>
                    <p class="text-muted mb-3" style="font-size: 12.5px;">
                        Sesuai aturan state machine SESARANA, tahap berikutnya yang valid dari <strong>{{ $order->current_status->value }}</strong> adalah <strong>{{ $nextStatus->value }}</strong>.
                    </p>

                    <div class="row g-3 mb-4">
                        @foreach($allStatuses as $index => $st)
                            @php
                                $isCurrent = $st === $order->current_status;
                                $isValidNext = $st === $nextStatus;
                                $desc = match($st) {
                                    \App\Enums\OrderStatus::Diterima => 'Pesanan diterima di loket & ditimbang.',
                                    \App\Enums\OrderStatus::Dicuci => 'Cucian sedang diproses di mesin cuci.',
                                    \App\Enums\OrderStatus::Setrika => 'Proses pengeringan & setrika uap.',
                                    \App\Enums\OrderStatus::Selesai => 'Selesai dikemas & siap di rak ambil.',
                                    \App\Enums\OrderStatus::Diambil => 'Diserahkan ke pelanggan (Pickup).',
                                };
                            @endphp
                            <div class="col-md-4">
                                <label class="d-block p-3 rounded-3 border h-100"
                                       style="cursor: {{ $isValidNext ? 'pointer' : 'not-allowed' }};
                                              background: {{ $isValidNext ? '#eaf7fc' : ($isCurrent ? '#f8fcff' : '#f9fbfc') }};
                                              border-color: {{ $isValidNext ? '#4b9bcb' : '#e1eef6' }} !important;
                                              opacity: {{ ($isValidNext || $isCurrent) ? '1' : '0.55' }};">
                                    <div class="d-flex justify-content-between align-items-center mb-2">
                                        <span class="fw-bold text-dark">{{ $index + 1 }}. {{ $st->value }}</span>
                                        @if($isValidNext)
                                            <input type="radio" name="status" value="{{ $st->value }}" checked class="form-check-input">
                                        @elseif($isCurrent)
                                            <span class="badge rounded-pill bg-secondary" style="font-size: 10px;">Current</span>
                                        @endif
                                    </div>
                                    <p class="text-muted mb-0" style="font-size: 12px;">{{ $desc }}</p>
                                </label>
                            </div>
                        @endforeach
                    </div>

                    <div class="mb-4">
                        <label for="note" class="form-label fw-semibold" style="font-size: 13px;">Handling Notes &amp; Operational Remark</label>
                        <textarea id="note" name="note" rows="3" class="form-control form-control-sesarana"
                                  placeholder="Contoh: Cucian masuk mesin #02, noda sudah dibersihkan...">{{ old('note') }}</textarea>
                        <div class="d-flex gap-2 mt-2">
                            <button type="button" onclick="appendNote('Masuk mesin cuci standar')" class="btn btn-sm btn-light border">+ Mesin Cuci</button>
                            <button type="button" onclick="appendNote('Setrika uap & parfum selesai')" class="btn btn-sm btn-light border">+ Setrika &amp; Parfum</button>
                            <button type="button" onclick="appendNote('Siap diambil di rak loket')" class="btn btn-sm btn-light border">+ Rak Loket</button>
                        </div>
                    </div>

                    <div class="d-flex justify-content-end gap-2">
                        <a href="{{ route('admin.orders.show', $order) }}" class="btn btn-light border px-4">Cancel and Return</a>
                        <button type="submit" class="btn-sesarana px-4">
                            Save &amp; Update Status &rarr;
                        </button>
                    </div>
                </form>
            @else
                <div class="alert alert-success mb-0">
                    Pesanan ini sudah berstatus <strong>Diambil</strong> (tahap akhir) dan tidak dapat diubah lagi.
                </div>
            @endif
        </div>
    </div>

    <div class="col-lg-4">
        <div class="pure-card p-4">
            <h3 class="h6 fw-bold text-dark mb-3">Lifecycle Progress</h3>
            @foreach($allStatuses as $index => $st)
                @php
                    $done = $index <= array_search($order->current_status, $allStatuses, true);
                @endphp
                <div class="d-flex align-items-center gap-3 mb-3">
                    <span class="badge rounded-circle d-flex align-items-center justify-content-center"
                          style="width: 26px; height: 26px; background: {{ $done ? '#27ae60' : '#d5e5f0' }};">
                        {{ $done ? '✓' : $index + 1 }}
                    </span>
                    <div>
                        <div class="fw-semibold {{ $done ? 'text-dark' : 'text-muted' }}">{{ $st->value }}</div>
                        <div class="text-muted" style="font-size: 11px;">
                            {{ $st === $order->current_status ? 'Status saat ini' : ($done ? 'Selesai dilewati' : 'Menunggu giliran') }}
                        </div>
                    </div>
                </div>
            @endforeach
        </div>
    </div>
</div>

@push('scripts')
<script>
    function appendNote(text) {
        const el = document.getElementById('note');
        el.value = el.value ? (el.value + '. ' + text) : text;
    }
</script>
@endpush
@endsection
