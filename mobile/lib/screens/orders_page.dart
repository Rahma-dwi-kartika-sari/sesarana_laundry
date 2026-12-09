import 'dart:async';

import 'package:flutter/material.dart';

import '../core/api_client.dart';

class OrdersPage extends StatefulWidget {
  final bool isActiveTab;

  const OrdersPage({
    super.key,
    this.isActiveTab = true,
  });

  @override
  State<OrdersPage> createState() => OrdersPageState();
}

class OrdersPageState extends State<OrdersPage>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late TabController _tabController;

  final ApiClient _apiClient = ApiClient();

  final Color primaryBlue = const Color(0xFF1976D2);
  final Color backgroundColor = const Color(0xFFF5F7FB);

  bool isLoading = true;
  bool isRefreshingSilent = false;
  String? errorMessage;
  List orders = [];
  Timer? _pollTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _tabController = TabController(length: 3, vsync: this);
    loadOrders();
    _startPolling();
  }

  @override
  void didUpdateWidget(covariant OrdersPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActiveTab && !oldWidget.isActiveTab) {
      loadOrders(silent: orders.isNotEmpty);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && widget.isActiveTab) {
      loadOrders(silent: orders.isNotEmpty);
    }
  }

  void _startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      if (!mounted || !widget.isActiveTab) return;
      loadOrders(silent: true);
    });
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _tabController.dispose();
    super.dispose();
  }

  Future<void> loadOrders({bool silent = false}) async {
    if (!mounted) return;

    if (!silent) {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });
    } else {
      isRefreshingSilent = true;
    }

    try {
      final response = await _apiClient.get(
        'orders/me',
        authenticated: true,
      );

      final rawList = response['data'];
      final parsed = [];
      if (rawList is List) {
        for (final item in rawList) {
          if (item is Map) {
            parsed.add(Map.from(item));
          }
        }
      }

      if (!mounted) return;

      setState(() {
        orders = parsed;
        isLoading = false;
        isRefreshingSilent = false;
        errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        if (!silent || orders.isEmpty) {
          errorMessage = e.toString().replaceFirst('Exception: ', '');
        }
        isLoading = false;
        isRefreshingSilent = false;
      });
    }
  }

  String _rawStatus(dynamic rawOrder) {
    if (rawOrder is! Map) return '';
    return (rawOrder['status'] ?? rawOrder['current_status'] ?? '')
        .toString();
  }

  bool _isCompletedOrder(dynamic rawOrder) {
    if (rawOrder is! Map) return false;
    final status = _rawStatus(rawOrder).toLowerCase();

    return status == 'completed' ||
        status == 'picked_up' ||
        status == 'done' ||
        status == 'selesai' ||
        status.contains('selesai') ||
        status.contains('diambil') ||
        rawOrder['picked_up_at'] != null;
  }

  String _statusLabel(String rawStatus) {
    switch (rawStatus.toLowerCase()) {
      case 'pending':
      case 'waiting_confirmation':
      case 'menunggu_konfirmasi':
        return 'Menunggu Konfirmasi';
      case 'received':
      case 'diterima':
        return 'Diterima';
      case 'washing':
      case 'dicuci':
        return 'Sedang Dicuci';
      case 'drying':
      case 'dikeringkan':
        return 'Sedang Dikeringkan';
      case 'ironing':
      case 'disetrika':
        return 'Sedang Disetrika';
      case 'ready':
      case 'siap_diambil':
        return 'Siap Diambil';
      case 'picked_up':
      case 'diambil':
        return 'Selesai (Diambil)';
      case 'completed':
      case 'selesai':
        return 'Selesai';
      default:
        return rawStatus.isEmpty
            ? 'Diproses'
            : rawStatus.replaceAll('_', ' ');
    }
  }

  String _statusDescription(String rawStatus, dynamic rawOrder) {
    if (rawOrder is Map &&
        rawOrder['status_description'] != null &&
        rawOrder['status_description'].toString().trim().isNotEmpty) {
      return rawOrder['status_description'].toString();
    }

    switch (rawStatus.toLowerCase()) {
      case 'pending':
      case 'waiting_confirmation':
      case 'menunggu_konfirmasi':
        return 'Pesanan sedang menunggu konfirmasi.';
      case 'received':
      case 'diterima':
        return 'Pesanan telah diterima di outlet dan siap diproses.';
      case 'washing':
      case 'dicuci':
        return 'Pakaian sedang dalam proses pencucian.';
      case 'drying':
      case 'dikeringkan':
        return 'Pakaian sedang dalam proses pengeringan.';
      case 'ironing':
      case 'disetrika':
        return 'Pakaian sedang dalam proses penyetrikaan.';
      case 'ready':
      case 'siap_diambil':
        return 'Pesanan sudah selesai dan siap diambil.';
      case 'picked_up':
      case 'diambil':
      case 'completed':
      case 'selesai':
        return 'Pesanan telah selesai diproses.';
      default:
        return 'Status pesanan diperbarui oleh petugas.';
    }
  }

  String _orderCode(dynamic rawOrder) {
    if (rawOrder is! Map) return '-';
    if (rawOrder['order_number'] != null &&
        rawOrder['order_number'].toString().isNotEmpty) {
      return rawOrder['order_number'].toString();
    }
    if (rawOrder['code'] != null && rawOrder['code'].toString().isNotEmpty) {
      return rawOrder['code'].toString();
    }
    return '#${rawOrder['id'] ?? '-'}';
  }

  String _serviceName(dynamic rawOrder) {
    if (rawOrder is! Map) return 'Layanan Laundry';
    final serviceObj = rawOrder['service'];
    if (serviceObj is Map && serviceObj['name'] != null) {
      return serviceObj['name'].toString();
    }
    if (rawOrder['service_name'] != null) {
      return rawOrder['service_name'].toString();
    }
    return 'Layanan Laundry';
  }

  String _formatDate(dynamic isoDate) {
    if (isoDate == null) return '-';
    final parsed = DateTime.tryParse(isoDate.toString())?.toLocal();
    if (parsed == null) return isoDate.toString();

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

    final day = parsed.day.toString().padLeft(2, '0');
    return '$day ${months[parsed.month - 1]} ${parsed.year}';
  }

  String _formatWeight(dynamic rawWeight) {
    if (rawWeight == null) return '0 kg';
    if (rawWeight is num) {
      final isWhole = rawWeight % 1 == 0;
      return isWhole
          ? '${rawWeight.toInt()} kg'
          : '${rawWeight.toStringAsFixed(1)} kg';
    }
    final text = rawWeight.toString().trim();
    if (text.toLowerCase().endsWith('kg')) return text;
    return '$text kg';
  }

  String formatRupiah(dynamic price) {
    final value = price is num
        ? price.toInt()
        : int.tryParse(
              (price ?? '0').toString().replaceAll(RegExp(r'[^0-9-]'), ''),
            ) ??
            0;
    final result = value.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    );
    return 'Rp$result';
  }

  List getOrdersByTab(int tabIndex) {
    if (tabIndex == 0) {
      return orders;
    }

    if (tabIndex == 1) {
      return orders.where((order) => !_isCompletedOrder(order)).toList();
    }

    return orders.where((order) => _isCompletedOrder(order)).toList();
  }

  Color getStatusColor(String statusLabel) {
    switch (statusLabel) {
      case 'Selesai':
      case 'Selesai (Diambil)':
        return Colors.green;
      case 'Sedang Disetrika':
      case 'Sedang Dikeringkan':
      case 'Siap Diambil':
        return Colors.orange;
      case 'Menunggu Konfirmasi':
      case 'Diterima':
        return Colors.blue;
      case 'Sedang Dicuci':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  IconData getStatusIcon(String statusLabel) {
    switch (statusLabel) {
      case 'Selesai':
      case 'Selesai (Diambil)':
        return Icons.check_circle;
      case 'Sedang Disetrika':
        return Icons.iron;
      case 'Sedang Dikeringkan':
        return Icons.air;
      case 'Siap Diambil':
        return Icons.inventory_2_outlined;
      case 'Menunggu Konfirmasi':
        return Icons.hourglass_empty;
      case 'Diterima':
        return Icons.assignment_turned_in_outlined;
      case 'Sedang Dicuci':
        return Icons.local_laundry_service;
      default:
        return Icons.info_outline;
    }
  }

  void showOrderDetail(dynamic rawOrder) {
    if (rawOrder is! Map) return;
    final rawStatus = _rawStatus(rawOrder);
    final status = _statusLabel(rawStatus);
    final statusColor = getStatusColor(status);
    final description = _statusDescription(rawStatus, rawOrder);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(24),
            ),
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 45,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Detail Pesanan',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                _detailRow('Kode Pesanan', _orderCode(rawOrder)),
                _detailRow('Layanan', _serviceName(rawOrder)),
                _detailRow('Tanggal', _formatDate(rawOrder['created_at'])),
                _detailRow('Berat', _formatWeight(rawOrder['weight_kg'])),
                _detailRow(
                  'Total Harga',
                  formatRupiah(rawOrder['total_price']),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        getStatusIcon(status),
                        color: statusColor,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              status,
                              style: TextStyle(
                                color: statusColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              description,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryBlue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Tutup'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildOrderCard(dynamic rawOrder) {
    final rawStatus = _rawStatus(rawOrder);
    final status = _statusLabel(rawStatus);
    final statusColor = getStatusColor(status);

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 1,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => showOrderDetail(rawOrder),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: primaryBlue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.local_laundry_service,
                      color: primaryBlue,
                      size: 25,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _serviceName(rawOrder),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _orderCode(rawOrder),
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right,
                    color: Colors.grey,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(height: 1),
              const SizedBox(height: 14),
              Row(
                children: [
                  const Icon(
                    Icons.calendar_today_outlined,
                    size: 15,
                    color: Colors.grey,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _formatDate(rawOrder['created_at']),
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.black54,
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Icon(
                    Icons.scale_outlined,
                    size: 16,
                    color: Colors.grey,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    _formatWeight(rawOrder['weight_kg']),
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          getStatusIcon(status),
                          size: 14,
                          color: statusColor,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          status,
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    formatRupiah(rawOrder['total_price']),
                    style: TextStyle(
                      color: primaryBlue,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildOrderList(int tabIndex) {
    final filteredOrders = getOrdersByTab(tabIndex);

    Widget content;
    if (isLoading && orders.isEmpty) {
      content = ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.55,
            child: Center(
              child: CircularProgressIndicator(color: primaryBlue),
            ),
          ),
        ],
      );
    } else if (errorMessage != null && orders.isEmpty) {
      content = ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.15),
          Center(
            child: Column(
              children: [
                Text(
                  'Gagal memuat pesanan: $errorMessage',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red, fontSize: 13),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => loadOrders(),
                  child: const Text('Coba Lagi'),
                ),
              ],
            ),
          ),
        ],
      );
    } else if (filteredOrders.isEmpty) {
      content = ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.18),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.receipt_long_outlined,
                  size: 65,
                  color: Colors.grey.shade400,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Belum ada pesanan',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    } else {
      content = ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        itemCount: filteredOrders.length,
        itemBuilder: (context, index) {
          return buildOrderCard(filteredOrders[index]);
        },
      );
    }

    return RefreshIndicator(
      onRefresh: () => loadOrders(),
      color: primaryBlue,
      child: content,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Pesanan Saya',
          style: TextStyle(
            color: Color(0xFF222222),
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => loadOrders(),
            icon: const Icon(Icons.refresh, color: Color(0xFF222222)),
            tooltip: 'Muat ulang',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: primaryBlue,
          unselectedLabelColor: Colors.grey,
          indicatorColor: primaryBlue,
          indicatorWeight: 3,
          labelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
          tabs: const [
            Tab(text: 'Semua'),
            Tab(text: 'Diproses'),
            Tab(text: 'Selesai'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          buildOrderList(0),
          buildOrderList(1),
          buildOrderList(2),
        ],
      ),
    );
  }
}