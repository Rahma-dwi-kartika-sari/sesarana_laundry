import 'package:flutter/material.dart';

import '../repositories/customer_repository.dart';
import '../utils/customer_order_formatters.dart';
import 'orders_page.dart';
import 'notification_page.dart';
import 'laundry_tracking_page.dart';

class HomePage extends StatefulWidget {
  final Map<String, dynamic> user;
  final CustomerRepository? customerRepository;

  const HomePage({super.key, required this.user, this.customerRepository});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  static const Color primary = Color(0xFF00658F);
  static const Color background = Color(0xFFF6FAFF);
  static const Color dark = Color(0xFF021E2D);
  static const Color grey = Color(0xFF40484E);

  int selectedIndex = 0;
  late final CustomerRepository _customerRepository =
      widget.customerRepository ?? CustomerRepository();
  List<Map<String, dynamic>> _orders = [];
  List<Map<String, dynamic>> _services = [];
  bool _isLoading = true;
  bool _isRequestRunning = false;
  String? _loadError;

  String get customerName => widget.user['name']?.toString() ?? 'Pelanggan';

  String get customerPhone => widget.user['phone']?.toString() ?? '-';

  Map<String, dynamic>? get activeOrder {
    for (final order in _orders) {
      if (!{'Selesai', 'Diambil'}.contains(customerOrderStatus(order))) {
        return order;
      }
    }

    return null;
  }

  List<Map<String, dynamic>> get completedOrders => _orders
      .where(
        (order) => {'Selesai', 'Diambil'}.contains(customerOrderStatus(order)),
      )
      .toList();

  double get activeWeight => _orders
      .where(
        (order) => !{'Selesai', 'Diambil'}.contains(customerOrderStatus(order)),
      )
      .fold<double>(
        0,
        (total, order) =>
            total + ((order['weight_kg'] as num?)?.toDouble() ?? 0),
      );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadDashboard();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadDashboard();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _loadDashboard() async {
    if (_isRequestRunning) return;
    _isRequestRunning = true;

    if (!_isLoading) {
      setState(() {
        _isLoading = true;
        _loadError = null;
      });
    }

    try {
      final results = await Future.wait([
        _customerRepository.getOrders(),
        _customerRepository.getServices(),
      ]);

      if (!mounted) return;
      setState(() {
        _orders = results[0];
        _services = results[1];
        _isLoading = false;
        _loadError = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _loadError = error.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      _isRequestRunning = false;
    }
  }

  String get currentDate {
    final now = DateTime.now();

    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    return '${now.day} ${months[now.month - 1]} ${now.year}';
  }

  void openTracking(Map<String, dynamic> order) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => LaundryTrackingPage(order: order)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildHomeContent(),
      OrdersPage(
        orders: _orders,
        isLoading: _isLoading,
        errorMessage: _loadError,
        onRefresh: _loadDashboard,
      ),
      NotificationPage(
        orders: _orders,
        isLoading: _isLoading,
        errorMessage: _loadError,
        onRefresh: _loadDashboard,
      ),
      _buildProfileContent(),
    ];

    return Scaffold(
      backgroundColor: background,

      body: SafeArea(
        child: IndexedStack(index: selectedIndex, children: pages),
      ),

      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: selectedIndex,
        onTap: (index) {
          setState(() {
            selectedIndex = index;
          });
          if (index < 3) {
            _loadDashboard();
          }
        },
        selectedItemColor: primary,
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.white,
        selectedFontSize: 11,
        unselectedFontSize: 11,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            label: 'Orders',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications_none),
            label: 'Notifications',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  // =========================
  // HOME CONTENT
  // =========================

  Widget _buildHomeContent() {
    final order = activeOrder;
    final activeOrders = _orders.length - completedOrders.length;

    return RefreshIndicator(
      onRefresh: _loadDashboard,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFB0E1FD),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.circle, size: 8, color: primary),
                      SizedBox(width: 6),
                      Text(
                        'Akun Pelanggan',
                        style: TextStyle(
                          fontSize: 11,
                          color: primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      currentDate,
                      style: const TextStyle(color: grey, fontSize: 11),
                    ),
                    IconButton(
                      tooltip: 'Muat ulang data',
                      onPressed: _loadDashboard,
                      icon: const Icon(Icons.refresh, size: 20),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 22),

            Text(
              'Halo, $customerName 👋',
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: dark,
              ),
            ),

            const SizedBox(height: 6),

            const Text(
              'Pakaian Anda dirawat dengan higienis & rapi.',
              style: TextStyle(color: grey, fontSize: 14),
            ),

            const SizedBox(height: 22),

            if (_isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (_loadError != null)
              _buildLoadError()
            else if (order != null)
              _buildActiveOrderCard(order)
            else
              _buildNoActiveOrder(),

            const SizedBox(height: 22),

            // STATISTICS
            Row(
              children: [
                Expanded(
                  child: _statCard(
                    icon: Icons.local_laundry_service,
                    title: 'Cucian Aktif',
                    value: _isLoading ? 'Memuat...' : '$activeOrders Pesanan',
                    subtitle: _isLoading
                        ? 'Memuat data pesanan'
                        : '${activeWeight.toStringAsFixed(1)} kg diproses',
                    color: const Color(0xFFB0E1FD),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _statCard(
                    icon: Icons.check_circle_outline,
                    title: 'Total Selesai',
                    value: _isLoading
                        ? 'Memuat...'
                        : '${completedOrders.length} Pesanan',
                    subtitle: _isLoading
                        ? 'Memuat data pesanan'
                        : '${_orders.length} total pesanan',
                    color: const Color(0xFFD4EBFF),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 22),

            _buildServicesSection(),

            const SizedBox(height: 22),

            // HYGIENE INFORMATION
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: const Color(0xFFEBF5FF),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Row(
                children: [
                  Icon(Icons.verified_user_outlined, color: primary, size: 35),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Standar Higienis SESARANA',
                          style: TextStyle(
                            color: dark,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'Pencucian 1 mesin 1 pelanggan + air bersih untuk menjaga kebersihan pakaian.',
                          style: TextStyle(color: grey, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // LAST ORDERS
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Pesanan Terakhir',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: dark,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      selectedIndex = 1;
                    });
                    _loadDashboard();
                  },
                  child: const Text(
                    'Lihat Semua',
                    style: TextStyle(
                      color: primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            if (!_isLoading && _loadError == null && _orders.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 18),
                child: Center(child: Text('Belum ada pesanan.')),
              )
            else
              for (final order in _orders.take(2)) ...[
                _orderCard(order: order),
                const SizedBox(height: 12),
              ],

            const SizedBox(height: 18),

            const Center(
              child: Text(
                'Status diperbarui oleh admin SESARANA.',
                textAlign: TextAlign.center,
                style: TextStyle(color: grey, fontSize: 11),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadError() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Icon(Icons.cloud_off_outlined, color: grey, size: 32),
          const SizedBox(height: 8),
          Text(
            _loadError ?? 'Data tidak dapat dimuat.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: grey),
          ),
          const SizedBox(height: 10),
          TextButton(onPressed: _loadDashboard, child: const Text('Coba lagi')),
        ],
      ),
    );
  }

  Widget _buildNoActiveOrder() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Column(
        children: [
          Icon(Icons.local_laundry_service_outlined, color: primary, size: 34),
          SizedBox(height: 8),
          Text(
            'Belum ada cucian yang sedang diproses.',
            textAlign: TextAlign.center,
            style: TextStyle(color: grey),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveOrderCard(Map<String, dynamic> order) {
    final status = customerOrderStatus(order);
    final completionTime = order['estimated_completion_at'];
    final statusStep = switch (status) {
      'Diterima' => 1,
      'Dicuci' => 2,
      'Setrika' => 3,
      'Selesai' || 'Diambil' => 4,
      _ => 1,
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'PESANAN AKTIF',
                style: TextStyle(
                  fontSize: 11,
                  color: primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              _statusBadge(status),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            '#${order['id']}',
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: dark,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            customerOrderServiceName(order),
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: dark,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            formatCustomerWeight(order['weight_kg']),
            style: const TextStyle(fontSize: 12, color: grey),
          ),
          const SizedBox(height: 22),
          _buildProgress(statusStep),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFEBF5FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.access_time, color: primary, size: 23),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Estimasi Selesai',
                        style: TextStyle(fontSize: 11, color: grey),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        completionTime == null
                            ? 'Belum ditentukan'
                            : formatCustomerDateTime(completionTime),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: dark,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton.icon(
              onPressed: () => openTracking(order),
              icon: const Icon(Icons.location_searching),
              label: const Text(
                'Lacak Progres',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServicesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Layanan Tersedia',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: dark,
          ),
        ),
        const SizedBox(height: 10),
        if (_isLoading)
          const Center(child: CircularProgressIndicator())
        else if (_loadError != null)
          Text(_loadError!, style: const TextStyle(color: grey))
        else if (_services.isEmpty)
          const Text(
            'Belum ada layanan yang tersedia.',
            style: TextStyle(color: grey),
          )
        else
          for (final service in _services)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    service['name']?.toString() ?? 'Layanan',
                    style: const TextStyle(
                      color: dark,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (service['description'] != null) ...[
                    const SizedBox(height: 5),
                    Text(
                      service['description'].toString(),
                      style: const TextStyle(color: grey, fontSize: 12),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    '${formatCustomerPrice(service['price_per_kg'])}/kg • '
                    '${service['estimated_duration_hours'] ?? '-'} jam',
                    style: const TextStyle(
                      color: primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
      ],
    );
  }

  // =========================
  // PROFILE CONTENT
  // =========================

  Widget _buildProfileContent() {
    final address = widget.user['address']?.toString() ?? 'Belum diisi';

    final gender = widget.user['gender']?.toString() == 'P'
        ? 'Perempuan'
        : widget.user['gender']?.toString() == 'L'
        ? 'Laki-laki'
        : 'Belum diisi';

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // HEADER
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Profil Pelanggan',
                style: TextStyle(
                  color: dark,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFD4EBFF),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.verified, size: 15, color: primary),
                    SizedBox(width: 5),
                    Text(
                      'Pelanggan',
                      style: TextStyle(
                        color: primary,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // PROFILE CARD
          Container(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 10,
                ),
              ],
            ),
            child: Row(
              children: [
                Stack(
                  children: [
                    const CircleAvatar(
                      radius: 34,
                      backgroundColor: Color(0xFFD4EBFF),
                      child: Icon(Icons.person, size: 40, color: primary),
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check,
                          size: 12,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        customerName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: dark,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        customerPhone,
                        style: const TextStyle(fontSize: 13, color: grey),
                      ),
                      const SizedBox(height: 7),
                      const Row(
                        children: [
                          Icon(Icons.verified, size: 14, color: primary),
                          SizedBox(width: 5),
                          Text(
                            'Pelanggan SESARANA',
                            style: TextStyle(
                              fontSize: 11,
                              color: primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // STATISTICS
          Row(
            children: [
              _profileStat('—', 'Total Pesanan'),
              const SizedBox(width: 9),
              _profileStat('— kg', 'Total Cucian'),
              const SizedBox(width: 9),
              _profileStat('—', 'Point Reward'),
            ],
          ),

          const SizedBox(height: 22),

          // CONTACT INFORMATION
          _profileSection(
            title: 'Informasi Kontak & Pengiriman',
            children: [
              _profileDetail(
                Icons.phone_outlined,
                'Nomor Telepon',
                customerPhone,
              ),
              _profileDetail(
                Icons.location_on_outlined,
                'Alamat Antar-Jemput',
                address,
              ),
              _profileDetail(
                Icons.store_outlined,
                'Outlet Langganan',
                'SESARANA Laundry',
              ),
            ],
          ),

          const SizedBox(height: 20),

          // PERSONAL INFORMATION
          _profileSection(
            title: 'Informasi Pribadi',
            children: [
              _profileDetail(
                Icons.person_outline,
                'Nama Lengkap',
                customerName,
              ),
              _profileDetail(Icons.wc_outlined, 'Jenis Kelamin', gender),
            ],
          ),

          const SizedBox(height: 20),

          // PREFERENCES
          _profileSection(
            title: 'Preferensi & Bantuan',
            children: [
              _profileMenu(
                Icons.notifications_active_outlined,
                'Notifikasi WhatsApp & Aplikasi',
                'Aktif',
                onTap: () {},
              ),
              _profileMenu(
                Icons.help_outline,
                'Bantuan & FAQ Laundry',
                'Panduan penggunaan layanan',
                onTap: () => _showProfileInfo(
                  'Bantuan & FAQ',
                  'Hubungi petugas SESARANA untuk mendapatkan bantuan.',
                ),
              ),
              _profileMenu(
                Icons.support_agent,
                'Hubungi Customer Care Outlet',
                'Layanan bantuan pelanggan',
                onTap: () => _showProfileInfo(
                  'Customer Care',
                  'Silakan hubungi petugas outlet SESARANA.',
                ),
              ),
              _profileMenu(
                Icons.security_outlined,
                'Syarat & Kebijakan Layanan',
                '',
                onTap: () => _showProfileInfo(
                  'Syarat & Kebijakan',
                  'Informasi ketentuan layanan SESARANA.',
                ),
              ),
              _profileMenu(
                Icons.info_outline,
                'Tentang Aplikasi SESARANA',
                'v1.2.0',
                onTap: () => _showProfileInfo(
                  'Tentang SESARANA',
                  'Aplikasi layanan laundry SESARANA.',
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // INFORMATION NOTICE
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: const Color(0xFFEBF5FF),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline, color: primary),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Pembaruan data pribadi dapat dilakukan dengan mengonfirmasi ke kasir laundry saat kunjungan berikutnya demi keamanan pesanan Anda.',
                    style: TextStyle(
                      color: Color(0xFF33647C),
                      fontSize: 11,
                      height: 1.6,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // LOGOUT
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Keluar Akun'),
                    content: const Text(
                      'Apakah kamu yakin ingin keluar dari akun SESARANA?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Batal'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text(
                          'Keluar',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                );

                if (confirm == true && mounted) {
                  // Hubungkan dengan fungsi logout
                  // yang sudah kamu gunakan di aplikasi.
                  setState(() {
                    selectedIndex = 0;
                  });
                }
              },
              icon: const Icon(Icons.logout),
              label: const Text(
                'Keluar Akun',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFDAD6),
                foregroundColor: const Color(0xFF93000A),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          const SizedBox(height: 15),

          const Center(
            child: Text(
              'SESARANA Laundry',
              style: TextStyle(color: Colors.grey, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }

  // PROFILE STATISTIC
  Widget _profileStat(String value, String label) {
    return Expanded(
      child: Container(
        height: 105,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(13),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              value,
              style: const TextStyle(
                color: primary,
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(color: grey, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }

  // PROFILE SECTION
  Widget _profileSection({
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: dark,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 15),
          ...children,
        ],
      ),
    );
  }

  // PROFILE DETAIL
  Widget _profileDetail(IconData icon, String title, String value) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFEBF5FF),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Row(
        children: [
          Icon(icon, color: primary, size: 24),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: grey, fontSize: 11)),
                const SizedBox(height: 5),
                Text(
                  value,
                  style: const TextStyle(
                    color: dark,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // PROFILE MENU
  Widget _profileMenu(
    IconData icon,
    String title,
    String subtitle, {
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: const Color(0xFFEBF5FF),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icon, color: primary, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: dark,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(color: grey, fontSize: 11),
                    ),
                  ],
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  void _showProfileInfo(String title, String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  // =========================
  // PROGRESS
  // =========================

  Widget _buildProgress(int currentStep) {
    const labels = ['Diterima', 'Dicuci', 'Disetrika', 'Selesai'];

    return Row(
      children: List.generate(4, (index) {
        final completed = index < currentStep;

        return Expanded(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    Icon(
                      completed
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      size: 20,
                      color: completed ? primary : Colors.grey.shade300,
                    ),
                    const SizedBox(height: 5),
                    Text(
                      labels[index],
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 9,
                        color: completed ? primary : grey,
                        fontWeight: completed
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
              if (index != 3)
                Container(
                  width: 7,
                  height: 2,
                  margin: const EdgeInsets.only(bottom: 18),
                  color: index < currentStep - 1
                      ? primary
                      : Colors.grey.shade300,
                ),
            ],
          ),
        );
      }),
    );
  }

  // =========================
  // STATUS BADGE
  // =========================

  Widget _statusBadge(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFDFF0FF),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: const TextStyle(
          fontSize: 10,
          color: primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // =========================
  // STATISTIC CARD
  // =========================

  Widget _statCard({
    required IconData icon,
    required String title,
    required String value,
    required String subtitle,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 5),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: primary, size: 21),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 10, color: grey)),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 13,
                    color: dark,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 9, color: primary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =========================
  // ORDER CARD
  // =========================

  Widget _orderCard({required Map<String, dynamic> order}) {
    final orderId = '#${order['id']}';
    final status = customerOrderStatus(order);
    final service = customerOrderServiceName(order);
    final detail =
        '${formatCustomerWeight(order['weight_kg'])} • '
        '${formatCustomerDate(order['created_at'])}';
    final price = formatCustomerPrice(order['total_price']);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 5),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                orderId,
                style: const TextStyle(
                  color: dark,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDFF5E8),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFF16834A),
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Text(
            service,
            style: const TextStyle(
              color: dark,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),

          const SizedBox(height: 5),

          Text(detail, style: const TextStyle(color: grey, fontSize: 11)),

          const SizedBox(height: 12),

          const Divider(height: 1),

          const SizedBox(height: 10),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Pembayaran',
                style: TextStyle(fontSize: 11, color: grey),
              ),
              Text(
                price,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
