<?php

namespace Tests\Feature;

use App\Enums\OrderStatus;
use App\Models\Order;
use App\Models\Service;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class SesaranaApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_01_customer_dapat_registrasi_dan_login(): void
    {
        $this->postJson('/api/v1/register', [
            'name' => 'Naila Putri',
            'phone' => '081299998888',
            'address' => 'Jl. Mawar No. 10',
            'gender' => 'P',
            'password' => 'rahasia123',
            'password_confirmation' => 'rahasia123',
        ])->assertCreated()
            ->assertJsonPath('data.user.address', 'Jl. Mawar No. 10')
            ->assertJsonPath('data.user.gender', 'P');

        $this->postJson('/api/v1/login', [
            'phone' => '081299998888',
            'password' => 'rahasia123',
        ])->assertOk()
            ->assertJsonStructure(['data' => ['token', 'user']])
            ->assertJsonPath('data.user.address', 'Jl. Mawar No. 10')
            ->assertJsonPath('data.user.gender', 'P');
    }

    public function test_02_login_kredensial_salah_mengembalikan_401(): void
    {
        User::factory()->create(['phone' => '081200001111', 'password' => bcrypt('benar123')]);

        $this->postJson('/api/v1/login', [
            'phone' => '081200001111',
            'password' => 'salah123',
        ])->assertUnauthorized();
    }

    public function test_03_admin_dapat_membuat_pesanan_berakun_dan_menghitung_harga_otomatis(): void
    {
        $admin = User::factory()->create(['role' => 'admin']);
        $customer = User::factory()->create(['role' => 'customer', 'name' => 'Alya', 'phone' => '081234567890']);
        $service = Service::factory()->create(['price_per_kg' => 7000, 'estimated_duration_hours' => 48]);

        Sanctum::actingAs($admin);

        $this->postJson('/api/v1/admin/orders', [
            'user_id' => $customer->id,
            'service_id' => $service->id,
            'weight_kg' => 3.5,
        ])->assertCreated()
            ->assertJsonPath('data.total_price', 24500)
            ->assertJsonPath('data.status', 'Diterima');
    }

    public function test_04_admin_dapat_membuat_pesanan_pelanggan_tanpa_akun(): void
    {
        $admin = User::factory()->create(['role' => 'admin']);
        $service = Service::factory()->create(['price_per_kg' => 7000]);

        Sanctum::actingAs($admin);

        $this->postJson('/api/v1/admin/orders', [
            'user_id' => null,
            'customer_name' => 'Budi Walk-in',
            'customer_phone' => '089988776655',
            'service_id' => $service->id,
            'weight_kg' => 2.0,
        ])->assertCreated()
            ->assertJsonPath('data.user_id', null)
            ->assertJsonPath('data.total_price', 14000);
    }

    public function test_05_validasi_input_tidak_valid_mengembalikan_422(): void
    {
        $admin = User::factory()->create(['role' => 'admin']);
        Sanctum::actingAs($admin);

        $this->postJson('/api/v1/admin/orders', [
            'weight_kg' => -5,
        ])->assertUnprocessable();
    }

    public function test_06_pelanggan_dilarang_mengakses_endpoint_admin_403(): void
    {
        $customer = User::factory()->create(['role' => 'customer']);
        Sanctum::actingAs($customer);

        $this->getJson('/api/v1/admin/orders')->assertForbidden();
    }

    public function test_07_pelanggan_tidak_bisa_melihat_pesanan_milik_orang_lain_404(): void
    {
        $customerA = User::factory()->create(['role' => 'customer']);
        $customerB = User::factory()->create(['role' => 'customer']);
        $orderB = Order::factory()->create(['user_id' => $customerB->id]);

        Sanctum::actingAs($customerA);

        $this->getJson("/api/v1/orders/{$orderB->id}")->assertNotFound();
    }

    public function test_08_transisi_status_melompat_tahapan_ditolak_409(): void
    {
        $admin = User::factory()->create(['role' => 'admin']);
        $order = Order::factory()->create(['current_status' => OrderStatus::Diterima]);

        Sanctum::actingAs($admin);

        $this->patchJson("/api/v1/admin/orders/{$order->id}/status", [
            'status' => 'Selesai',
        ])->assertStatus(409);
    }

    public function test_09_alur_lengkap_status_hingga_pickup_berhasil(): void
    {
        $admin = User::factory()->create(['role' => 'admin']);
        $order = Order::factory()->create(['current_status' => OrderStatus::Diterima]);

        Sanctum::actingAs($admin);

        $this->patchJson("/api/v1/admin/orders/{$order->id}/status", ['status' => 'Dicuci'])->assertOk();
        $this->patchJson("/api/v1/admin/orders/{$order->id}/status", ['status' => 'Setrika'])->assertOk();
        $this->patchJson("/api/v1/admin/orders/{$order->id}/status", ['status' => 'Selesai'])->assertOk();
        $this->patchJson("/api/v1/admin/orders/{$order->id}/pickup", ['note' => 'Diambil sendiri'])
            ->assertOk()
            ->assertJsonPath('data.status', 'Diambil');
    }

    public function test_10_pelanggan_dapat_melihat_daftar_pesanan_miliknya_dan_logout(): void
    {
        $customer = User::factory()->create(['role' => 'customer']);
        $order = Order::factory()->create(['user_id' => $customer->id]);
        $order->histories()->create([
            'changed_by' => $order->created_by,
            'status' => OrderStatus::Diterima,
            'changed_at' => now(),
            'note' => 'Pesanan diterima',
        ]);

        Sanctum::actingAs($customer);

        $this->getJson('/api/v1/orders/me')
            ->assertOk()
            ->assertJsonPath('data.0.id', $order->id)
            ->assertJsonPath('data.0.status', 'Diterima')
            ->assertJsonPath('data.0.service.id', $order->service_id)
            ->assertJsonPath('data.0.histories.0.note', 'Pesanan diterima');
        $this->postJson('/api/v1/logout')->assertNoContent();
    }

    public function test_11_admin_dapat_membuat_dan_memperbarui_layanan(): void
    {
        $admin = User::factory()->create(['role' => 'admin']);
        Sanctum::actingAs($admin);

        $createResponse = $this->postJson('/api/v1/admin/services', [
            'name' => 'Cuci Komplit Express',
            'price_per_kg' => 10000,
            'estimated_duration_hours' => 24,
        ])->assertCreated()
            ->assertJsonPath('data.name', 'Cuci Komplit Express')
            ->assertJsonPath('data.price_per_kg', 10000);

        $serviceId = $createResponse->json('data.id');

        $this->patchJson("/api/v1/admin/services/{$serviceId}", [
            'price_per_kg' => 12000,
        ])->assertOk()
            ->assertJsonPath('data.price_per_kg', 12000);
    }

    public function test_12_pickup_sebelum_status_selesai_ditolak_409(): void
    {
        $admin = User::factory()->create(['role' => 'admin']);
        $order = Order::factory()->create(['current_status' => OrderStatus::Dicuci]);

        Sanctum::actingAs($admin);

        $this->patchJson("/api/v1/admin/orders/{$order->id}/pickup", [
            'note' => 'Diambil lebih awal',
        ])->assertStatus(409);
    }

    public function test_13_daftar_layanan_hanya_menampilkan_layanan_aktif(): void
    {
        $activeService = Service::factory()->create(['is_active' => true]);
        Service::factory()->create(['is_active' => false]);

        $this->getJson('/api/v1/services')
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.id', $activeService->id);
    }
}
