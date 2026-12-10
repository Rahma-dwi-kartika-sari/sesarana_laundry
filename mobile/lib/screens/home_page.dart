import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/foundation.dart';

import '../core/api_client.dart';
import '../repositories/auth_repository.dart';
import '../repositories/customer_repository.dart';
import '../storage/token_storage.dart';
import 'laundry_tracking_page.dart';
import 'login_page.dart';
import 'notification_page.dart';
import 'orders_page.dart';

typedef OrderMap = Map<String, dynamic>;

class HomePage extends StatefulWidget {
  final Map user;
  final CustomerRepository? customerRepository;

  const HomePage({
    super.key,
    required this.user,
    this.customerRepository,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const Color primary = Color(0xFF00658F);
  static const Color background = Color(0xFFF6FAFF);
  static const Color dark = Color(0xFF021E2D);
  static const Color grey = Color(0xFF40484E);

  final ApiClient _apiClient = ApiClient();
  final AuthRepository _authRepository = AuthRepository();
  final TokenStorage _tokenStorage = TokenStorage();
  final GlobalKey<OrdersPageState> _ordersPageKey =
      GlobalKey<OrdersPageState>();

  late OrderMap _userData;
  int selectedIndex = 0;
  bool isLoadingOrders = true;
  bool _notifEnabled = true;
  String? ordersError;
  List<OrderMap> userOrders = [];

  String get customerName =>
      _userData['name']?.toString().trim().isNotEmpty == true
          ? _userData['name'].toString()
          : 'Pelanggan';

  String get customerPhone =>
      _userData['phone']?.toString().trim().isNotEmpty == true
          ? _userData['phone'].toString()
          : '-';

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

  @override
  void initState() {
    super.initState();
    _userData = OrderMap.from(widget.user);
    _loadUserOrders();
  }

  Future<void> _loadUserOrders() async {
    setState(() {
      isLoadingOrders = true;
      ordersError = null;
    });

    try {
      final response = await _apiClient.get(
        'orders/me',
        authenticated: true,
      );

      final rawList = response['data'];
      final List<OrderMap> parsedOrders = [];
      if (rawList is List) {
        for (final item in rawList) {
          if (item is Map) {
            parsedOrders.add(OrderMap.from(item));
          }
        }
      }

      if (!mounted) return;

      setState(() {
        userOrders = parsedOrders;
        isLoadingOrders = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        ordersError = e.toString().replaceFirst('Exception: ', '');
        isLoadingOrders = false;
      });
    }
  }

  bool _isCompletedOrder(OrderMap order) {
    final status =
        (order['status'] ?? order['current_status'] ?? '')
            .toString()
            .toLowerCase();

    return status == 'completed' ||
        status == 'picked_up' ||
        status == 'done' ||
        status == 'selesai' ||
        status.contains('selesai') ||
        status.contains('diambil') ||
        order['picked_up_at'] != null;
  }

  List<OrderMap> get _activeOrders =>
      userOrders.where((order) => !_isCompletedOrder(order)).toList();

  List<OrderMap> get _completedOrders =>
      userOrders.where((order) => _isCompletedOrder(order)).toList();

  OrderMap? get _primaryActiveOrder =>
      _activeOrders.isNotEmpty ? _activeOrders.first : null;

  double _parseWeight(dynamic rawWeight) {
    if (rawWeight == null) return 0;
    if (rawWeight is num) return rawWeight.toDouble();
    final cleaned = rawWeight
        .toString()
        .replaceAll(RegExp(r'[^0-9.,]'), '')
        .replaceAll(',', '.');
    return double.tryParse(cleaned) ?? 0;
  }

  String _formatWeight(double kg) {
    final isWhole = kg % 1 == 0;
    return isWhole ? '${kg.toInt()} kg' : '${kg.toStringAsFixed(1)} kg';
  }

  String _formatRupiah(dynamic rawPrice) {
    final numValue = rawPrice is num
        ? rawPrice.toInt()
        : int.tryParse(
              (rawPrice ?? '0')
                  .toString()
                  .replaceAll(RegExp(r'[^0-9-]'), ''),
            ) ??
            0;

    final formatted = numValue.toString().replaceAllMapped(
          RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
          (match) => '${match[1]}.',
        );

    return 'Rp $formatted';
  }

  String _formatDateLabel(dynamic isoDate) {
    if (isoDate == null) return '-';
    final parsed = DateTime.tryParse(isoDate.toString())?.toLocal();
    if (parsed == null) return isoDate.toString();

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];

    return '${parsed.day} ${months[parsed.month - 1]} ${parsed.year}';
  }

  String _formatStatusLabel(String rawStatus) {
    final status = rawStatus
        .toLowerCase()
        .replaceAll('_', ' ')
        .replaceAll('-', ' ')
        .trim();

    if (status.isEmpty) return 'Diproses';
    if (status.contains('menunggu') ||
        status.contains('pending') ||
        status.contains('waiting')) {
      return 'Menunggu Konfirmasi';
    }
    if (status.contains('diterima') || status.contains('received')) {
      return 'Diterima';
    }
    if (status.contains('cuci') || status.contains('wash')) {
      return 'Sedang Dicuci';
    }
    if (status.contains('kering') || status.contains('dry')) {
      return 'Sedang Dikeringkan';
    }
    if (status.contains('setrika') || status.contains('iron')) {
      return 'Sedang Disetrika';
    }
    if (status.contains('siap') || status.contains('ready')) {
      return 'Siap Diambil';
    }
    if (status.contains('diambil') || status.contains('picked up')) {
      return 'Selesai (Diambil)';
    }
    if (status.contains('selesai') ||
        status.contains('completed') ||
        status.contains('done')) {
      return 'Selesai';
    }

    return rawStatus.replaceAll('_', ' ');
  }

  int _progressStepFromStatus(String rawStatus) {
    final status = rawStatus
        .toLowerCase()
        .replaceAll('_', ' ')
        .replaceAll('-', ' ')
        .trim();

    if (status.contains('selesai') ||
        status.contains('completed') ||
        status.contains('diambil') ||
        status.contains('picked up')) {
      return 4;
    }

    if (status.contains('setrika') ||
        status.contains('iron') ||
        status.contains('siap') ||
        status.contains('ready')) {
      return 3;
    }

    if (status.contains('cuci') ||
        status.contains('wash') ||
        status.contains('kering') ||
        status.contains('dry')) {
      return 2;
    }

    return 1;
  }

  String _serviceName(OrderMap order) {
    final serviceObj = order['service'];
    if (serviceObj is Map && serviceObj['name'] != null) {
      return serviceObj['name'].toString();
    }
    if (order['service_name'] != null) {
      return order['service_name'].toString();
    }
    return 'Layanan Laundry';
  }

  String _orderCode(OrderMap order) {
    if (order['order_number'] != null &&
        order['order_number'].toString().isNotEmpty) {
      return order['order_number'].toString();
    }
    if (order['code'] != null && order['code'].toString().isNotEmpty) {
      return order['code'].toString();
    }
    return '#${order['id'] ?? '-'}';
  }

  Future<void> openTracking(OrderMap order) async {
    final rawStatus =
        (order['status'] ?? order['current_status'] ?? '').toString();

    final trackingOrder = {
      'id': _orderCode(order),
      'service': _serviceName(order),
      'weight': _formatWeight(_parseWeight(order['weight_kg'])),
      'price': order['total_price'] ?? 0,
      'date': _formatDateLabel(order['created_at']),
      'status': _formatStatusLabel(rawStatus),
      'step': _progressStepFromStatus(rawStatus),
      'raw': order,
    };

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LaundryTrackingPage(
          order: trackingOrder,
        ),
      ),
    );
    await _loadUserOrders();
  }

  Future<void> _editProfileDialog() async {
    final nameCtrl = TextEditingController(
      text: _userData['name']?.toString() ?? '',
    );
    final addressCtrl = TextEditingController(
      text: _userData['address']?.toString() ?? '',
    );
    final rawGender = _userData['gender']?.toString().toUpperCase();
    String selectedGender =
        (rawGender == 'L' || rawGender == 'MALE') ? 'L' : 'P';

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Edit Profil Pengguna'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nama Lengkap',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: addressCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Alamat Antar-Jemput',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: selectedGender,
                  decoration: const InputDecoration(
                    labelText: 'Jenis Kelamin',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'P', child: Text('Perempuan')),
                    DropdownMenuItem(value: 'L', child: Text('Laki-laki')),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      setDialogState(() => selectedGender = val);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );

    if (saved != true || !mounted) return;

    final updatedName = nameCtrl.text.trim();
    final updatedAddress = addressCtrl.text.trim();

    setState(() {
      if (updatedName.isNotEmpty) {
        _userData['name'] = updatedName;
      }
      _userData['address'] = updatedAddress;
      _userData['gender'] = selectedGender;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: Color(0xFF159B78),
        content: Text('Profil berhasil diperbarui!'),
      ),
    );
  }

  Future<void> _openWhatsAppCustomerCare() async {
    const String adminWhatsApp = '6283146854255';
    final String message = Uri.encodeComponent(
      'Halo Customer Care SESARANA Laundry, saya $customerName ($customerPhone) ingin menanyakan informasi pesanan laundry saya.',
    );
    final Uri waUri = Uri.parse('https://wa.me/$adminWhatsApp?text=$message');

    try {
      final launched = await launchUrl(
        waUri,
        mode: kIsWeb
          ? LaunchMode.platformDefault
          : LaunchMode.externalApplication,
        webOnlyWindowName: '_blank',
      );

      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tidak dapat membuka WhatsApp di perangkat ini.'),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal membuka WhatsApp. Pastikan browser/WA tersedia.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildHomeContent(),
      OrdersPage(
        key: _ordersPageKey,
        isActiveTab: selectedIndex == 1,
      ),
      NotificationPage(
        orders: userOrders,
        isLoading: isLoadingOrders,
        errorMessage: ordersError,
        onRefresh: _loadUserOrders,
      ),
      _buildProfileContent(),
    ];

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: IndexedStack(
          index: selectedIndex,
          children: pages,
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: selectedIndex,
        onTap: (index) {
          setState(() {
            selectedIndex = index;
          });
          if (index == 0 || index == 2 || index == 3) {
            _loadUserOrders();
          } else if (index == 1) {
            _ordersPageKey.currentState?.loadOrders(silent: true);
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

  Widget _buildHomeContent() {
    final activeOrder = _primaryActiveOrder;
    final activeCount = _activeOrders.length;
    final activeWeight = _activeOrders.fold<double>(
      0,
      (sum, item) => sum + _parseWeight(item['weight_kg']),
    );
    final completedCount = _completedOrders.length;
    final recentOrders = userOrders.take(3).toList();

    return RefreshIndicator(
      onRefresh: _loadUserOrders,
      color: primary,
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
                      Icon(
                        Icons.circle,
                        size: 8,
                        color: primary,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Pelanggan Aktif',
                        style: TextStyle(
                          fontSize: 11,
                          color: primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  currentDate,
                  style: const TextStyle(
                    color: grey,
                    fontSize: 11,
                  ),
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
              style: TextStyle(
                color: grey,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 22),
            if (isLoadingOrders && userOrders.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Center(
                  child: CircularProgressIndicator(color: primary),
                ),
              )
            else if (ordersError != null && userOrders.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Gagal memuat data pesanan: $ordersError',
                      style: const TextStyle(
                        color: Colors.red,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: _loadUserOrders,
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              )
            else if (activeOrder != null) ...[
              _buildActiveOrderCard(activeOrder),
              const SizedBox(height: 22),
            ] else ...[
              Container(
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
                    const Text(
                      'PESANAN AKTIF',
                      style: TextStyle(
                        fontSize: 11,
                        color: primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Belum ada cucian yang sedang diproses',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: dark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Halo $customerName, pesanan baru kamu akan tampil otomatis di sini.',
                      style: const TextStyle(
                        fontSize: 12,
                        color: grey,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
            ],
            Row(
              children: [
                Expanded(
                  child: _statCard(
                    icon: Icons.local_laundry_service,
                    title: 'Cucian Aktif',
                    value: '$activeCount Pesanan',
                    subtitle: '${_formatWeight(activeWeight)} diproses',
                    color: const Color(0xFFB0E1FD),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _statCard(
                    icon: Icons.check_circle_outline,
                    title: 'Total Selesai',
                    value: '$completedCount Selesai',
                    subtitle: 'Selalu wangi',
                    color: const Color(0xFFD4EBFF),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: const Color(0xFFEBF5FF),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.verified_user_outlined,
                    color: primary,
                    size: 35,
                  ),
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
                          style: TextStyle(
                            color: grey,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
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
                    _ordersPageKey.currentState?.loadOrders(silent: true);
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
            if (recentOrders.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Text(
                  'Belum ada riwayat pesanan untuk akun ini.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: grey,
                    fontSize: 12,
                  ),
                ),
              )
            else
              ...recentOrders.asMap().entries.map((entry) {
                final idx = entry.key;
                final order = entry.value;
                final rawStatus =
                    (order['status'] ?? order['current_status'] ?? '')
                        .toString();
                final weightText =
                    _formatWeight(_parseWeight(order['weight_kg']));
                final dateText = _formatDateLabel(
                  order['picked_up_at'] ?? order['created_at'],
                );

                return Column(
                  children: [
                    if (idx > 0) const SizedBox(height: 12),
                    _orderCard(
                      orderId: _orderCode(order),
                      status: _formatStatusLabel(rawStatus),
                      service: _serviceName(order),
                      detail: '$weightText • $dateText',
                      price: _formatRupiah(order['total_price']),
                    ),
                  ],
                );
              }),
            const SizedBox(height: 18),
            const Center(
              child: Text(
                'Status diperbarui oleh admin SESARANA.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: grey,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveOrderCard(OrderMap activeOrder) {
    final rawStatus =
        (activeOrder['status'] ?? activeOrder['current_status'] ?? '')
            .toString();
    final statusLabel = _formatStatusLabel(rawStatus);
    final step = _progressStepFromStatus(rawStatus);
    final weightText = _formatWeight(_parseWeight(activeOrder['weight_kg']));
    final estimatedText = activeOrder['estimated_completion_at'] != null
        ? _formatDateLabel(activeOrder['estimated_completion_at'])
        : 'Menunggu estimasi admin';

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
              _statusBadge(statusLabel),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            _orderCode(activeOrder),
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: dark,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            _serviceName(activeOrder),
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: dark,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            '${_formatRupiah(activeOrder['total_price'])} • $weightText',
            style: const TextStyle(
              fontSize: 12,
              color: grey,
            ),
          ),
          const SizedBox(height: 22),
          _buildProgress(activeStep: step),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFEBF5FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.access_time,
                  color: primary,
                  size: 23,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Estimasi Selesai',
                        style: TextStyle(
                          fontSize: 11,
                          color: grey,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        estimatedText,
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
              onPressed: () => openTracking(activeOrder),
              icon: const Icon(
                Icons.location_searching,
              ),
              label: const Text(
                'Lacak Progres',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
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

  Widget _buildProfileContent() {
    final rawAddress = _userData['address']?.toString().trim();
    final address = (rawAddress == null || rawAddress.isEmpty)
        ? 'Belum diisi'
        : rawAddress;

    final rawGender = _userData['gender']?.toString().toUpperCase();
    final gender = rawGender == 'P' || rawGender == 'FEMALE'
        ? 'Perempuan'
        : rawGender == 'L' || rawGender == 'MALE'
            ? 'Laki-laki'
            : 'Belum diisi';

    final totalOrdersCount = userOrders.length;
    final totalWeightKg = userOrders.fold<double>(
      0,
      (sum, item) => sum + _parseWeight(item['weight_kg']),
    );
    final pointReward =
        (_userData['points'] ?? _userData['point_reward'] ?? 0).toString();

    return RefreshIndicator(
      onRefresh: _loadUserOrders,
      color: primary,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                InkWell(
                  onTap: _editProfileDialog,
                  borderRadius: BorderRadius.circular(25),
                  child: Container(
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
                        Icon(
                          Icons.edit_outlined,
                          size: 15,
                          color: primary,
                        ),
                        SizedBox(width: 5),
                        Text(
                          'Edit Profil',
                          style: TextStyle(
                            color: primary,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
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
                        child: Icon(
                          Icons.person,
                          size: 40,
                          color: primary,
                        ),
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
                          style: const TextStyle(
                            fontSize: 13,
                            color: grey,
                          ),
                        ),
                        const SizedBox(height: 7),
                        const Row(
                          children: [
                            Icon(
                              Icons.verified,
                              size: 14,
                              color: primary,
                            ),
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
            Row(
              children: [
                _profileStat('$totalOrdersCount', 'Total Pesanan'),
                const SizedBox(width: 9),
                _profileStat(_formatWeight(totalWeightKg), 'Total Cucian'),
                const SizedBox(width: 9),
                _profileStat(pointReward, 'Point Reward'),
              ],
            ),
            const SizedBox(height: 22),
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
                  onTap: _editProfileDialog,
                  showEditIcon: true,
                ),
                _profileDetail(
                  Icons.store_outlined,
                  'Outlet Langganan',
                  'SESARANA Laundry',
                ),
              ],
            ),
            const SizedBox(height: 20),
            _profileSection(
              title: 'Informasi Pribadi',
              children: [
                _profileDetail(
                  Icons.person_outline,
                  'Nama Lengkap',
                  customerName,
                  onTap: _editProfileDialog,
                  showEditIcon: true,
                ),
                _profileDetail(
                  Icons.wc_outlined,
                  'Jenis Kelamin',
                  gender,
                  onTap: _editProfileDialog,
                  showEditIcon: true,
                ),
              ],
            ),
            const SizedBox(height: 20),
            _profileSection(
              title: 'Preferensi & Bantuan',
              children: [
                _profileMenu(
                  Icons.notifications_active_outlined,
                  'Notifikasi WhatsApp & Aplikasi',
                  _notifEnabled ? 'Aktif' : 'Nonaktif',
                  onTap: () {
                    setState(() {
                      _notifEnabled = !_notifEnabled;
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          _notifEnabled
                              ? 'Notifikasi WhatsApp & Aplikasi diaktifkan'
                              : 'Notifikasi WhatsApp & Aplikasi dinonaktifkan',
                        ),
                      ),
                    );
                  },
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
                  'Chat langsung via WhatsApp',
                  onTap: _openWhatsAppCustomerCare,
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
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: const Color(0xFFEBF5FF),
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline,
                    color: primary,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Ketuk ikon pensil atau tombol Edit Profil di atas untuk memperbarui nama, alamat antar-jemput, atau jenis kelamin Anda.',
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
                    try {
                      await _authRepository.logout();
                    } catch (_) {
                      await _tokenStorage.clearSession();
                    }

                    if (!mounted) return;

                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const LoginPage()),
                      (route) => false,
                    );
                  }
                },
                icon: const Icon(Icons.logout),
                label: const Text(
                  'Keluar Akun',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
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
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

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
              style: const TextStyle(
                color: grey,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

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

  Widget _profileDetail(
    IconData icon,
    String title,
    String value, {
    VoidCallback? onTap,
    bool showEditIcon = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(11),
      child: Container(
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
                  Text(
                    title,
                    style: const TextStyle(
                      color: grey,
                      fontSize: 11,
                    ),
                  ),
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
            if (showEditIcon)
              const Icon(
                Icons.edit_outlined,
                size: 18,
                color: primary,
              ),
          ],
        ),
      ),
    );
  }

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
          border: Border(
            bottom: BorderSide(
              color: Colors.grey.shade200,
            ),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: const Color(0xFFEBF5FF),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(
                icon,
                color: primary,
                size: 22,
              ),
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
                      style: const TextStyle(
                        color: grey,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: Colors.grey,
            ),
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

  Widget _buildProgress({required int activeStep}) {
    const labels = [
      'Diterima',
      'Dicuci',
      'Disetrika',
      'Selesai',
    ];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(labels.length * 2 - 1, (idx) {
        if (idx.isOdd) {
          final stepBefore = (idx ~/ 2) + 1;
          final isLineActive = stepBefore < activeStep;
          return Expanded(
            child: Container(
              height: 2.5,
              margin: const EdgeInsets.only(top: 9),
              color: isLineActive ? primary : Colors.grey.shade300,
            ),
          );
        }

        final stepIndex = idx ~/ 2;
        final completed = (stepIndex + 1) <= activeStep;

        return SizedBox(
          width: 56,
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
                labels[stepIndex],
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 9,
                  color: completed ? primary : grey,
                  fontWeight:
                      completed ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _statusBadge(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 5,
      ),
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
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 5,
          ),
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
            child: Icon(
              icon,
              color: primary,
              size: 21,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 10,
                    color: grey,
                  ),
                ),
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
                  style: const TextStyle(
                    fontSize: 9,
                    color: primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _orderCard({
    required String orderId,
    required String status,
    required String service,
    required String detail,
    required String price,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 5,
          ),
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
          Text(
            detail,
            style: const TextStyle(
              color: grey,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Pembayaran',
                style: TextStyle(
                  fontSize: 11,
                  color: grey,
                ),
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