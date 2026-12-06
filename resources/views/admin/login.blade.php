<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Login — SESARANA Laundry Management</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        body {
            font-family: 'Inter', sans-serif;
            background: radial-gradient(circle at 20% 20%, #e4f3fc 0%, #f6faff 48%, #ebf5ff 100%);
            min-height: 100vh;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            color: #132c3d;
            padding: 24px;
        }
        .login-logo-wrap {
            position: relative;
            width: 58px;
            height: 58px;
            background: #ffffff;
            border: 1px solid #d1e9f6;
            border-radius: 16px;
            display: flex;
            align-items: center;
            justify-content: center;
            margin: 0 auto 14px;
            box-shadow: 0 8px 20px rgba(75, 155, 203, 0.14);
            color: #00658f;
        }
        .online-badge-dot {
            position: absolute;
            top: -3px;
            right: -3px;
            width: 13px;
            height: 13px;
            background: #27ae60;
            border: 2px solid #fff;
            border-radius: 50%;
        }
        .login-card {
            width: 100%;
            max-width: 430px;
            background: #ffffff;
            border: 1px solid #d7ebf7;
            border-radius: 20px;
            padding: 34px 32px;
            box-shadow: 0 18px 40px -10px rgba(51, 75, 92, 0.12);
        }
        .session-pill {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            background: #eaf5fc;
            color: #00658f;
            font-size: 11px;
            font-weight: 600;
            padding: 4px 12px;
            border-radius: 9999px;
            margin-bottom: 14px;
        }
        .form-label-custom {
            font-size: 12.5px;
            font-weight: 600;
            color: #132c3d;
            margin-bottom: 6px;
        }
        .input-group-custom {
            position: relative;
        }
        .input-icon {
            position: absolute;
            left: 13px;
            top: 50%;
            transform: translateY(-50%);
            color: #627d90;
        }
        .form-control-login {
            height: 44px;
            padding-left: 40px;
            padding-right: 40px;
            border-radius: 10px;
            border: 1px solid #d1e9f6;
            font-size: 13.5px;
            color: #132c3d;
        }
        .form-control-login:focus {
            border-color: #4b9bcb;
            box-shadow: 0 0 0 3px rgba(75, 155, 203, 0.18);
        }
        .btn-login-submit {
            width: 100%;
            height: 44px;
            background: #4b9bcb;
            border: none;
            border-radius: 10px;
            color: #fff;
            font-weight: 600;
            font-size: 14px;
            transition: background 0.15s ease;
        }
        .btn-login-submit:hover {
            background: #3d89b6;
        }
    </style>
</head>
<body>
    <div class="text-center mb-4">
        <div class="login-logo-wrap">
            <span class="online-badge-dot"></span>
            <svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                <rect x="3" y="2" width="18" height="20" rx="3"/>
                <circle cx="12" cy="13" r="5"/>
                <path d="M7 6h.01M10 6h.01"/>
            </svg>
        </div>
        <h1 class="h4 fw-bold mb-1" style="letter-spacing: 0.03em;">
            SESARANA <span style="color: #00658f; font-weight: 500;">LAUNDRY</span>
        </h1>
        <div class="text-uppercase fw-semibold" style="font-size: 10.5px; letter-spacing: 0.08em; color: #33647c;">
            Admin Management Portal • Laravel REST API &amp; Database
        </div>
    </div>

    <div class="login-card">
        <div class="session-pill">
            <span style="width: 6px; height: 6px; border-radius: 50%; background: #00658f;"></span>
            Encrypted Session • Role-based Access
        </div>

        <h2 class="h5 fw-bold mb-1">Welcome back, Administrator</h2>
        <p class="text-muted mb-4" style="font-size: 13px;">
            Sign in with your admin credentials to manage laundry operations and orders.
        </p>

        @if($errors->any())
            <div class="alert alert-danger py-2 px-3 mb-3" style="font-size: 12.5px; border-radius: 10px;">
                {{ $errors->first() }}
            </div>
        @endif

        <form method="POST" action="{{ route('admin.login.submit') }}">
            @csrf
            <div class="mb-3">
                <label for="phone" class="form-label-custom">Phone Number</label>
                <div class="input-group-custom">
                    <span class="input-icon">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8">
                            <rect x="5" y="2" width="14" height="20" rx="2"/><line x1="12" y1="18" x2="12.01" y2="18"/>
                        </svg>
                    </span>
                    <input type="text" id="phone" name="phone" value="{{ old('phone', '081111111111') }}"
                           class="form-control form-control-login" placeholder="081111111111" required autofocus>
                </div>
            </div>

            <div class="mb-3">
                <div class="d-flex justify-content-between align-items-center mb-1">
                    <label for="password" class="form-label-custom mb-0">Security Password</label>
                    <span class="text-primary" style="font-size: 11.5px; font-weight: 500;">Default: password123</span>
                </div>
                <div class="input-group-custom">
                    <span class="input-icon">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8">
                            <rect x="3" y="11" width="18" height="11" rx="2"/><path d="M7 11V7a5 5 0 0 1 10 0v4"/>
                        </svg>
                    </span>
                    <input type="password" id="password" name="password" value="password123"
                           class="form-control form-control-login" placeholder="••••••••" required>
                    <button type="button" onclick="togglePassword()" class="btn btn-link p-0 text-muted"  aria-label="Tampilkan password" aria-pressed="false"
                            style="position: absolute; right: 12px; top: 50%; transform: translateY(-50%);">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8">
                            <path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/><circle cx="12" cy="12" r="3"/>
                        </svg>
                    </button>
                </div>
            </div>

            <div class="form-check mb-4">
                <input class="form-check-input" type="checkbox" name="remember" id="remember">
                <label class="form-check-label text-muted" for="remember" style="font-size: 12.5px;">
                    Remember this session on this machine
                </label>
            </div>

            <button type="submit" class="btn-login-submit">
                Sign In &rarr;
            </button>
        </form>
    </div>

    <div class="text-center mt-4 text-muted" style="font-size: 11.5px;">
        <div>SESARANA Laundry Management System v0.4.0 • Admin Web Engine</div>
        <div style="font-size: 10.5px; opacity: 0.8;">Authorized personnel only. Role-based session &amp; audit logging enabled.</div>
    </div>

    <script>
        function togglePassword() {
            const input = document.getElementById('password');
            input.type = input.type === 'password' ? 'text' : 'password';
        }
    </script>
</body>
</html>
