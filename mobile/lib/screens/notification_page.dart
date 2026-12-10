import 'package:flutter/material.dart';

typedef OrderMap = Map<String, dynamic>;

class NotificationPage extends StatelessWidget {
  final List<OrderMap> orders;
  final Future<void> Function() onRefresh;
  final bool isLoading;
  final String? errorMessage;

  const NotificationPage({
    super.key,
    required this.orders,
    required this.onRefresh,
    this.isLoading = false,
    this.errorMessage,
  });

  static const Color primary = Color(0xFF00658F);
  static const Color background = Color(0xFFF6FAFF);
  static const Color dark = Color(0xFF021E2D);
  static const Color grey = Color(0xFF40484E);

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

  String _statusLabel(OrderMap order) {
    final raw =
        (order['status'] ?? order['current_status'] ?? 'Diproses').toString();
    final s = raw.toLowerCase().replaceAll('_', ' ').trim();
    if (s.contains('selesai') || s.contains('completed')) return 'Selesai';
    if (s.contains('diambil') || s.contains('picked up')) {
      return 'Selesai (Diambil)';
    }
    if (s.contains('setrika') || s.contains('iron')) return 'Sedang Disetrika';
    if (s.contains('cuci') || s.contains('wash')) return 'Sedang Dicuci';
    if (s.contains('terima') || s.contains('received')) return 'Diterima';
    return raw;
  }

  String _formatDate(dynamic isoDate) {
    if (isoDate == null) return '';
    final parsed = DateTime.tryParse(isoDate.toString())?.toLocal();
    if (parsed == null) return isoDate.toString();
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    final hour = parsed.hour.toString().padLeft(2, '0');
    final minute = parsed.minute.toString().padLeft(2, '0');
    return '${parsed.day} ${months[parsed.month - 1]} ${parsed.year}, $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: RefreshIndicator(
        onRefresh: onRefresh,
        color: primary,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Notifikasi',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: dark,
                  ),
                ),
                IconButton(
                  onPressed: onRefresh,
                  icon: const Icon(Icons.refresh, color: primary),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (isLoading && orders.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(color: primary),
                ),
              )
            else if (errorMessage != null && orders.isEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  'Gagal memuat notifikasi: $errorMessage',
                  style: const TextStyle(color: Colors.red, fontSize: 12),
                ),
              )
            else if (orders.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Column(
                  children: [
                    Icon(Icons.notifications_none, size: 40, color: grey),
                    SizedBox(height: 8),
                    Text(
                      'Belum ada notifikasi pesanan',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: dark,
                      ),
                    ),
                  ],
                ),
              )
            else
              ...orders.map((order) {
                final code = _orderCode(order);
                final status = _statusLabel(order);
                final service = _serviceName(order);
                final date =
                    _formatDate(order['updated_at'] ?? order['created_at']);

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEBF5FF),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.local_laundry_service,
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
                              'Update Status: $status',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: dark,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Pesanan $code ($service) saat ini berstatus $status.',
                              style: const TextStyle(fontSize: 12, color: grey),
                            ),
                            if (date.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                date,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}