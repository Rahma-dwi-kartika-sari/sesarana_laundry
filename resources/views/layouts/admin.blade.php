<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="csrf-token" content="{{ csrf_token() }}">
    <title>@yield('title', 'Operations Console') — SESARANA Laundry Portal</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        :root {
            --surface-canvas: #f2f8fd;
            --surface-white: #ffffff;
            --ice-neutral: #eaf7fc;
            --primary-action: #4b9bcb;
            --primary-hover: #3d89b6;
            --primary-deep: #00658f;
            --secondary-accent: #a9d9f5;
            --text-primary: #132c3d;
            --text-slate: #334b5c;
            --text-subdued: #627d90;
            --border-crisp: #d7ebf7;
        }

        * { box-sizing: border-box; }
        body {
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, sans-serif;
            background-color: var(--surface-canvas);
            color: var(--text-slate);
            margin: 0;
            font-size: 14px;
            -webkit-font-smoothing: antialiased;
        }

        .tabular-nums { font-variant-numeric: tabular-nums; }

        .app-shell {
            display: flex;
            min-height: 100vh;
        }

        .sidebar-rail {
            width: 248px;
            background: var(--surface-white);
            border-right: 1px solid var(--border-crisp);
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            position: fixed;
            top: 0;
            bottom: 0;
            left: 0;
            z-index: 1030;
            padding: 20px 16px;
            transition: width 0.25s cubic-bezier(0.4, 0, 0.2, 1), padding 0.25s cubic-bezier(0.4, 0, 0.2, 1), transform 0.25s ease;
            overflow-x: hidden;
        }

        .brand-box {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 4px 8px 20px;
            border-bottom: 1px solid var(--border-crisp);
            margin-bottom: 18px;
            text-decoration: none;
            white-space: nowrap;
        }

        .brand-logo-icon {
            width: 38px;
            height: 38px;
            border-radius: 10px;
            background: linear-gradient(135deg, #4b9bcb 0%, #00658f 100%);
            color: #fff;
            display: flex;
            align-items: center;
            justify-content: center;
            flex-shrink: 0;
            box-shadow: 0 4px 12px rgba(75, 155, 203, 0.25);
        }

        .brand-title {
            font-weight: 700;
            font-size: 15px;
            letter-spacing: 0.02em;
            color: var(--text-primary);
            line-height: 1.1;
        }

        .brand-subtitle {
            font-size: 10px;
            font-weight: 600;
            letter-spacing: 0.08em;
            color: var(--text-subdued);
            text-transform: uppercase;
            margin-top: 2px;
        }

        .nav-section-label {
            font-size: 10px;
            font-weight: 700;
            letter-spacing: 0.08em;
            color: #8ba3b5;
            text-transform: uppercase;
            padding: 0 12px;
            margin-bottom: 8px;
            white-space: nowrap;
        }

        .sidebar-nav-link {
            display: flex;
            align-items: center;
            gap: 11px;
            padding: 10px 14px;
            border-radius: 10px;
            color: var(--text-subdued);
            font-weight: 500;
            font-size: 13.5px;
            text-decoration: none;
            margin-bottom: 4px;
            transition: all 0.15s ease;
            white-space: nowrap;
        }

        .sidebar-nav-link svg {
            flex-shrink: 0;
        }

        .sidebar-nav-link:hover {
            background-color: var(--ice-neutral);
            color: var(--text-primary);
        }

        .sidebar-nav-link.active {
            background-color: #e4f3fc;
            color: var(--primary-deep);
            font-weight: 600;
        }

        .sidebar-footer {
            border-top: 1px solid var(--border-crisp);
            padding-top: 14px;
        }

        .branch-pill {
            display: flex;
            align-items: center;
            justify-content: space-between;
            background: #f4fafe;
            border: 1px solid var(--border-crisp);
            border-radius: 8px;
            padding: 7px 11px;
            font-size: 11.5px;
            font-weight: 600;
            color: var(--text-slate);
            margin-bottom: 10px;
            white-space: nowrap;
        }

        .dot-online {
            width: 7px;
            height: 7px;
            border-radius: 50%;
            background: #27ae60;
            display: inline-block;
            margin-right: 6px;
            flex-shrink: 0;
        }

        .main-wrapper {
            flex: 1;
            margin-left: 248px;
            display: flex;
            flex-direction: column;
            min-width: 0;
            transition: margin-left 0.25s cubic-bezier(0.4, 0, 0.2, 1);
        }

        /* State Sidebar Tertutup (Desktop) */
        body.sidebar-collapsed .sidebar-rail {
            width: 76px;
            padding: 20px 12px;
        }
        body.sidebar-collapsed .brand-box {
            justify-content: center;
            padding: 4px 0 20px;
        }
        body.sidebar-collapsed .brand-text,
        body.sidebar-collapsed .nav-section-label,
        body.sidebar-collapsed .nav-label-text,
        body.sidebar-collapsed .branch-pill span:last-child {
            display: none;
        }
        body.sidebar-collapsed .sidebar-nav-link {
            justify-content: center;
            padding: 11px;
        }
        body.sidebar-collapsed .branch-pill {
            justify-content: center;
            padding: 8px;
        }
        body.sidebar-collapsed .branch-pill .dot-online {
            margin-right: 0;
        }
        body.sidebar-collapsed .main-wrapper {
            margin-left: 76px;
        }

        .btn-sidebar-toggle {
            width: 36px;
            height: 36px;
            border-radius: 9px;
            border: 1px solid var(--border-crisp);
            background: #f7fcfe;
            color: var(--text-slate);
            display: inline-flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            transition: all 0.15s ease;
        }
        .btn-sidebar-toggle:hover {
            background: var(--ice-neutral);
            color: var(--primary-deep);
            border-color: var(--primary-action);
        }

        .top-utility-header {
            height: 64px;
            background: var(--surface-white);
            border-bottom: 1px solid var(--border-crisp);
            padding: 0 32px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            position: sticky;
            top: 0;
            z-index: 1020;
        }

        .status-chip-header {
            background: #eafaf1;
            color: #1e8449;
            border: 1px solid #c3ebd4;
            border-radius: 9999px;
            padding: 4px 12px;
            font-size: 11.5px;
            font-weight: 600;
            display: inline-flex;
            align-items: center;
            gap: 6px;
        }

        .admin-badge {
            background: #e4f3fc;
            color: var(--primary-deep);
            font-size: 10.5px;
            font-weight: 600;
            padding: 2px 8px;
            border-radius: 9999px;
        }

        .admin-avatar {
            width: 36px;
            height: 36px;
            border-radius: 50%;
            background: linear-gradient(135deg, #00658f, #4b9bcb);
            color: #fff;
            font-weight: 700;
            font-size: 13px;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .work-canvas {
            padding: 26px 32px 48px;
            max-width: 1440px;
            width: 100%;
            margin: 0 auto;
        }

        .pure-card {
            background: var(--surface-white);
            border: 1px solid var(--border-crisp);
            border-radius: 16px;
            box-shadow: 0 4px 20px -2px rgba(75, 155, 203, 0.07);
        }

        .kpi-tile {
            background: var(--surface-white);
            border: 1px solid var(--border-crisp);
            border-radius: 16px;
            padding: 18px 20px;
            box-shadow: 0 4px 16px -2px rgba(75, 155, 203, 0.06);
            height: 100%;
        }

        .kpi-label {
            font-size: 11px;
            font-weight: 700;
            letter-spacing: 0.05em;
            text-transform: uppercase;
            color: var(--text-subdued);
        }

        .kpi-value {
            font-size: 28px;
            font-weight: 700;
            color: var(--text-primary);
            line-height: 1.2;
            margin: 8px 0 6px;
            font-variant-numeric: tabular-nums;
        }

        .kpi-icon-box {
            width: 34px;
            height: 34px;
            border-radius: 10px;
            background: #eaf5fc;
            color: var(--primary-action);
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .btn-sesarana {
            background-color: var(--primary-action);
            border: 1px solid var(--primary-action);
            color: #fff;
            font-weight: 600;
            font-size: 13px;
            padding: 9px 16px;
            border-radius: 9px;
            display: inline-flex;
            align-items: center;
            gap: 7px;
            transition: all 0.15s ease;
            text-decoration: none;
        }
        .btn-sesarana:hover {
            background-color: var(--primary-hover);
            border-color: var(--primary-hover);
            color: #fff;
        }

        .btn-sesarana-secondary {
            background-color: #eaf7fc;
            border: 1px solid var(--border-crisp);
            color: var(--primary-deep);
            font-weight: 600;
            font-size: 13px;
            padding: 8px 14px;
            border-radius: 9px;
            display: inline-flex;
            align-items: center;
            gap: 7px;
            text-decoration: none;
            transition: all 0.15s ease;
        }
        .btn-sesarana-secondary:hover {
            background-color: #d9effa;
            color: var(--primary-deep);
        }

        .table-sesarana {
            margin-bottom: 0;
            width: 100%;
        }
        .table-sesarana thead th {
            background-color: #f7fcfe;
            color: var(--text-subdued);
            font-size: 11px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.05em;
            padding: 13px 16px;
            border-bottom: 1px solid var(--border-crisp);
            white-space: nowrap;
        }
        .table-sesarana tbody td {
            padding: 14px 16px;
            vertical-align: middle;
            border-bottom: 1px solid #edf6fb;
            font-size: 13.5px;
            color: var(--text-slate);
        }
        .table-sesarana tbody tr:hover {
            background-color: #f4fafe;
        }

        .status-pill {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 4px 11px;
            border-radius: 9999px;
            font-size: 11.5px;
            font-weight: 600;
            white-space: nowrap;
        }
        .status-dot {
            width: 7px;
            height: 7px;
            border-radius: 50%;
        }
        .status-Diterima { background: #eaf7fc; color: #00658f; }
        .status-Diterima .status-dot { background: #4b9bcb; }

        .status-Dicuci { background: #fef5e7; color: #b9770e; }
        .status-Dicuci .status-dot { background: #f39c12; }

        .status-Setrika { background: #f4ecf7; color: #7d3c98; }
        .status-Setrika .status-dot { background: #8e44ad; }

        .status-Selesai { background: #ebf5fb; color: #1f618d; }
        .status-Selesai .status-dot { background: #2980b9; }

        .status-Diambil { background: #eafaf1; color: #1e8449; }
        .status-Diambil .status-dot { background: #27ae60; }

        .form-control-sesarana {
            border: 1px solid var(--border-crisp);
            border-radius: 9px;
            padding: 9px 12px;
            font-size: 13.5px;
            color: var(--text-primary);
            background-color: #fff;
        }
        /* Padding kanan 36px agar teks dropdown tidak menabrak ikon panah */
        .form-select-sesarana {
            border: 1px solid var(--border-crisp);
            border-radius: 9px;
            padding: 9px 36px 9px 12px;
            font-size: 13.5px;
            color: var(--text-primary);
            background-color: #fff;
        }
        .form-control-sesarana:focus, .form-select-sesarana:focus {
            border-color: var(--primary-action);
            box-shadow: 0 0 0 3px rgba(75, 155, 203, 0.16);
            outline: none;
        }

        .breadcrumb-tag {
            font-size: 11px;
            font-weight: 700;
            letter-spacing: 0.06em;
            text-transform: uppercase;
            color: var(--primary-action);
            margin-bottom: 4px;
        }

        .page-heading {
            font-size: 24px;
            font-weight: 700;
            color: var(--text-primary);
            letter-spacing: -0.015em;
            margin: 0;
        }

        .sidebar-backdrop {
            display: none;
            position: fixed;
            inset: 0;
            background: rgba(19, 44, 61, 0.35);
            z-index: 1025;
        }

        @media (max-width: 991.98px) {
            .sidebar-rail {
                width: 248px;
                transform: translateX(-100%);
            }
            body.sidebar-mobile-open .sidebar-rail {
                transform: translateX(0);
            }
            body.sidebar-mobile-open .sidebar-backdrop {
                display: block;
            }
            .main-wrapper,
            body.sidebar-collapsed .main-wrapper {
                margin-left: 0;
            }
            .top-utility-header {
                padding: 0 16px;
            }
            .work-canvas {
                padding: 20px 16px;
            }
        }
    </style>
    @stack('styles')
</head>
<body>
<script>
    // Terapkan status sidebar segera agar tidak berkedip saat pindah halaman
    if (window.innerWidth >= 992 && localStorage.getItem('sesarana_sidebar_collapsed') === '1') {
        document.body.classList.add('sidebar-collapsed');
    }
</script>

<div class="sidebar-backdrop" id="sidebarBackdrop"></div>

<div class="app-shell">
    <aside class="sidebar-rail" id="sidebarRail">
        <div>
            <a href="{{ route('admin.dashboard') }}" class="brand-box" title="SESARANA Laundry Portal">
                <div class="brand-logo-icon">
                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                        <rect x="3" y="2" width="18" height="20" rx="3"/>
                        <circle cx="12" cy="13" r="5"/>
                        <path d="M7 6h.01M10 6h.01"/>
                    </svg>
                </div>
                <div class="brand-text">
                    <div class="brand-title">SESARANA</div>
                    <div class="brand-subtitle">Laundry Portal</div>
                </div>
            </a>

            <div class="nav-section-label">Main Navigation</div>
            <nav>
                <a href="{{ route('admin.dashboard') }}" title="Dashboard" class="sidebar-nav-link {{ request()->routeIs('admin.dashboard') ? 'active' : '' }}">
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8">
                        <rect x="3" y="3" width="7" height="7" rx="1.5"/><rect x="14" y="3" width="7" height="7" rx="1.5"/>
                        <rect x="14" y="14" width="7" height="7" rx="1.5"/><rect x="3" y="14" width="7" height="7" rx="1.5"/>
                    </svg>
                    <span class="nav-label-text">Dashboard</span>
                </a>
                <a href="{{ route('admin.orders.index') }}" title="Orders" class="sidebar-nav-link {{ request()->routeIs('admin.orders.*') ? 'active' : '' }}">
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8">
                        <path d="M9 5H7a2 2 0 0 0-2 2v12a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V7a2 2 0 0 0-2-2h-2"/>
                        <rect x="9" y="3" width="6" height="4" rx="1"/><path d="M9 12h6M9 16h4"/>
                    </svg>
                    <span class="nav-label-text">Orders</span>
                </a>
                <a href="{{ route('admin.services.index') }}" title="Services" class="sidebar-nav-link {{ request()->routeIs('admin.services.*') ? 'active' : '' }}">
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8">
                        <path d="M12 2L2 7l10 5 10-5-10-5z"/><path d="M2 17l10 5 10-5"/><path d="M2 12l10 5 10-5"/>
                    </svg>
                    <span class="nav-label-text">Services</span>
                </a>
            </nav>
        </div>

        <div class="sidebar-footer">
            <div class="branch-pill" title="Branch Hub #01 (v0.4)">
                <span><i class="dot-online"></i><span class="nav-label-text">Branch Hub #01</span></span>
                <span class="text-muted">v0.4</span>
            </div>
            <form method="POST" action="{{ route('admin.logout') }}">
                @csrf
                <button type="submit" title="Sign Out" class="sidebar-nav-link w-100 border-0 bg-transparent text-start text-danger">
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8">
                        <path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"/><polyline points="16 17 21 12 16 7"/><line x1="21" y1="12" x2="9" y2="12"/>
                    </svg>
                    <span class="nav-label-text">Sign Out</span>
                </button>
            </form>
        </div>
    </aside>

    <div class="main-wrapper">
        <header class="top-utility-header">
            <div class="d-flex align-items-center gap-3">
                <button type="button" class="btn-sidebar-toggle" id="sidebarToggleBtn" title="Buka / Tutup Sidebar" aria-label="Toggle Sidebar">
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <rect x="3" y="3" width="18" height="18" rx="2" ry="2"></rect>
                        <line x1="9" y1="3" x2="9" y2="21"></line>
                    </svg>
                </button>

                <span class="fw-semibold text-dark d-flex align-items-center gap-2">
                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#4b9bcb" stroke-width="2">
                        <path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/>
                    </svg>
                    Operations Console
                </span>
                <span class="status-chip-header d-none d-md-inline-flex">
                    <span class="dot-online m-0"></span> Store Open • Shift Active
                </span>
            </div>

            <div class="d-flex align-items-center gap-3">
                <div class="text-end d-none d-sm-block">
                    <div class="fw-semibold text-dark" style="font-size: 13px; line-height: 1.2;">
                        {{ auth()->user()->name ?? 'Admin SESARANA' }}
                    </div>
                    <div class="d-flex align-items-center justify-content-end gap-1 mt-1">
                        <span class="text-muted" style="font-size: 11px;">Laundry Operations Manager</span>
                        <span class="admin-badge">Super Admin</span>
                    </div>
                </div>
                <div class="admin-avatar">
                    {{ strtoupper(substr(auth()->user()->name ?? 'AD', 0, 2)) }}
                </div>
            </div>
        </header>

        <main class="work-canvas">
            @if(session('success'))
                <div class="alert alert-success border-0 shadow-sm d-flex align-items-center justify-content-between mb-4" style="border-radius: 12px; background: #eafaf1; color: #1e8449;">
                    <div class="d-flex align-items-center gap-2 fw-medium">
                        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2"><path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"/><polyline points="22 4 12 14.01 9 11.01"/></svg>
                        <span>{{ session('success') }}</span>
                    </div>
                    <button type="button" class="btn-close btn-sm" data-bs-dismiss="alert"></button>
                </div>
            @endif

            @if($errors->any())
                <div class="alert alert-danger border-0 shadow-sm mb-4" style="border-radius: 12px; background: #fdedec; color: #922b21;">
                    <div class="fw-semibold mb-1">Terjadi kesalahan input:</div>
                    <ul class="mb-0 ps-3" style="font-size: 13px;">
                        @foreach($errors->all() as $error)
                            <li>{{ $error }}</li>
                        @endforeach
                    </ul>
                </div>
            @endif

            @yield('content')
        </main>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
    document.addEventListener('DOMContentLoaded', function () {
        const toggleBtn = document.getElementById('sidebarToggleBtn');
        const backdrop = document.getElementById('sidebarBackdrop');

        if (toggleBtn) {
            toggleBtn.addEventListener('click', function () {
                if (window.innerWidth < 992) {
                    document.body.classList.toggle('sidebar-mobile-open');
                } else {
                    document.body.classList.toggle('sidebar-collapsed');
                    const isCollapsed = document.body.classList.contains('sidebar-collapsed');
                    localStorage.setItem('sesarana_sidebar_collapsed', isCollapsed ? '1' : '0');
                }
            });
        }

        if (backdrop) {
            backdrop.addEventListener('click', function () {
                document.body.classList.remove('sidebar-mobile-open');
            });
        }
    });

    // Jika user menekan tombol Back browser setelah logout, paksa reload agar langsung redirect ke halaman login
    window.addEventListener('pageshow', function (event) {
        if (event.persisted) {
            window.location.reload();
        }
    });
</script>

{{-- Offline support SESARANA Laundry --}}
<script src="{{ asset('js/admin-offline.js') }}" defer></script>

@stack('scripts')
</body>
</html>