import 'package:flutter/material.dart';

import '../utils/customer_order_formatters.dart';

class NotificationPage extends StatelessWidget {
  const NotificationPage({
    super.key,
    required this.orders,
    required this.isLoading,
    required this.errorMessage,
    required this.onRefresh,
  });

  final List<Map<String, dynamic>> orders;
  final bool isLoading;
  final String? errorMessage;
  final Future<void> Function() onRefresh;

  static const Color primary = Color(0xFF00658F);
  static const Color dark = Color(0xFF021E2D);
  static const Color grey = Color(0xFF687780);

  List<Map<String, dynamic>> _activities() {
    final activities = <Map<String, dynamic>>[];

    for (final order in orders) {
      for (final history in customerOrderHistories(order)) {
        final status = history['status']?.toString() ?? 'Status diperbarui';
        final note = history['note']?.toString();
        final changedAt = history['changed_at'];

        activities.add({
          'id': '${order['id']}_${history['id'] ?? changedAt}',
          'title': 'Status pesanan #${order['id']}',
          'message':
              '${customerOrderServiceName(order)} — '
              '${note == null || note.isEmpty ? status : note}',
          'status': status,
          'time': formatCustomerDateTime(changedAt),
          'sortDate': DateTime.tryParse(changedAt?.toString() ?? ''),
        });
      }
    }

    activities.sort((first, second) {
      final firstDate = first['sortDate'] as DateTime?;
      final secondDate = second['sortDate'] as DateTime?;
      if (firstDate == null) return 1;
      if (secondDate == null) return -1;
      return secondDate.compareTo(firstDate);
    });

    return activities;
  }

  IconData _iconForStatus(String status) {
    switch (status) {
      case 'Diterima':
        return Icons.inventory_2_outlined;
      case 'Dicuci':
        return Icons.local_laundry_service_outlined;
      case 'Setrika':
        return Icons.iron_outlined;
      case 'Selesai':
      case 'Diambil':
        return Icons.check_circle_outline;
      default:
        return Icons.notifications_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final activities = _activities();

    return Scaffold(
      backgroundColor: const Color(0xFFF6FAFF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: dark,
        elevation: 0,
        title: const Text(
          'Aktivitas Pesanan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: onRefresh,
        child: isLoading && activities.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(
                    height: 320,
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ],
              )
            : errorMessage != null && activities.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(
                    height: 320,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(errorMessage!, textAlign: TextAlign.center),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: onRefresh,
                              child: const Text('Coba lagi'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              )
            : activities.isEmpty
            ? _emptyList()
            : ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                itemCount: activities.length + 1,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return const Padding(
                      padding: EdgeInsets.only(left: 4, bottom: 12),
                      child: Text(
                        'Pembaruan dari riwayat status pesanan Anda.',
                        style: TextStyle(color: grey, fontSize: 13),
                      ),
                    );
                  }

                  final activity = activities[index - 1];
                  return _activityCard(activity);
                },
              ),
      ),
    );
  }

  Widget _emptyList() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: const [
        SizedBox(
          height: 380,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.notifications_none,
                  size: 75,
                  color: Color(0xFF9ABACB),
                ),
                SizedBox(height: 15),
                Text(
                  'Belum Ada Aktivitas',
                  style: TextStyle(
                    color: dark,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 7),
                Text(
                  'Pembaruan status pesanan akan muncul di sini.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: grey, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _activityCard(Map<String, dynamic> activity) {
    return Container(
      key: ValueKey(activity['id']),
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: const Color(0xFFD5EDFC),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              _iconForStatus(activity['status'] as String),
              color: primary,
              size: 23,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activity['title'] as String,
                  style: const TextStyle(
                    color: dark,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  activity['message'] as String,
                  style: const TextStyle(
                    color: grey,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 9),
                Text(
                  activity['time'] as String,
                  style: const TextStyle(color: grey, fontSize: 10),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
