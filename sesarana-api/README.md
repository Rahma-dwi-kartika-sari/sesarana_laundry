# SESARANA Laundry - Backend REST API (Laravel 13 + Sanctum)

Sistem Informasi Pelacakan Status Laundry Berbasis Flutter dan Laravel REST API.
Disusun oleh **Kelompok 5** — Mata Kuliah Sistem Web dan Seluler Lanjut, Universitas Tidar (2026).

## Anggota Kelompok 5
- **Rahma Dwi Kartika Sari (2410506008)** — Ketua, Database Developer, Backend Developer
- **Salwa Fijri Rahayu (2420506019)** — System Analyst, Backend Developer
- **Senandung Marimby Zahira Malika (2430506050)** — Mobile Developer & API Contract
- **Nawang Riyana Putri (2410506002)** — Web Developer

## Cara Menjalankan Proyek (Lokal)
1. Buat proyek Laravel 13 baru dan install API (Sanctum):
   ```bash
   composer create-project laravel/laravel sesarana-api
   cd sesarana-api
   php artisan install:api
   ```
2. Salin seluruh isi folder dari paket ZIP ini (`app/`, `bootstrap/`, `database/`, `routes/`, `tests/`, `.github/`, `docs/`) ke dalam direktori proyek `sesarana-api/`.
3. Konfigurasi file `.env` untuk database MySQL:
   ```env
   DB_CONNECTION=mysql
   DB_HOST=127.0.0.1
   DB_PORT=3306
   DB_DATABASE=sesarana_laundry
   DB_USERNAME=root
   DB_PASSWORD=
   ```
4. Jalankan migrasi dan seeder:
   ```bash
   php artisan migrate:fresh --seed
   ```
5. Jalankan server lokal dan pengujian otomatis:
   ```bash
   php artisan serve
   php artisan test
   ```

## Akun Uji Bawaan (Seeder)
| Peran | Nama | Nomor HP (`phone`) | Password |
| :--- | :--- | :--- | :--- |
| **Admin / Petugas** | Admin SESARANA | `081111111111` | `password123` |
| **Pelanggan (Customer)** | Alya Putri | `081234567890` | `password123` |
