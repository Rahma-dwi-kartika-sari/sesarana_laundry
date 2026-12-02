# Panduan Integrasi Web Admin SESARANA Laundry

Paket ini berisi halaman Web Admin lengkap yang disesuaikan dengan desain **Sesarana Pure Flow** serta terhubung langsung ke Model, FormRequest, Policy, dan `OrderService` pada proyek `sesarana-api`.

## Struktur File di Dalam ZIP
- `routes/web.php`
- `app/Http/Controllers/Web/Admin/AuthController.php`
- `app/Http/Controllers/Web/Admin/DashboardController.php`
- `app/Http/Controllers/Web/Admin/OrderController.php`
- `app/Http/Controllers/Web/Admin/ServiceController.php`
- `resources/views/layouts/admin.blade.php`
- `resources/views/admin/login.blade.php`
- `resources/views/admin/dashboard.blade.php`
- `resources/views/admin/orders/index.blade.php`
- `resources/views/admin/orders/create.blade.php`
- `resources/views/admin/orders/show.blade.php`
- `resources/views/admin/orders/status.blade.php`
- `resources/views/admin/services/index.blade.php`
- `resources/views/admin/services/create.blade.php`
- `resources/views/admin/services/edit.blade.php`

## Cara Pemasangan
1. Ekstrak seluruh isi folder `sesarana-web-admin.zip` langsung ke root folder proyek Laravel `sesarana-api/` (timpa `routes/web.php` bila diminta).
2. Pastikan sudah menjalankan migrasi dan seeder:
   ```bash
   php artisan migrate --seed
   ```
3. Jalankan server Laravel:
   ```bash
   php artisan serve
   ```
4. Buka browser ke `http://127.0.0.1:8000/admin/login` dan login dengan akun seeder:
   - **Phone Number:** `081111111111`
   - **Password:** `password123`
