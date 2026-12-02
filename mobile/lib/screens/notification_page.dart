
import 'package:flutter/material.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  static const Color primary = Color(0xFF00658F);
  static const Color dark = Color(0xFF021E2D);
  static const Color grey = Color(0xFF687780);

  final List<Map<String, dynamic>> notifications = [
    {
      'title': 'Pesanan Diterima',
      'message': 'Pesanan laundry kamu berhasil diterima oleh SESARANA.',
      'time': 'Hari ini, 09:30',
      'icon': Icons.inventory_2_outlined,
      'read': false,
    },
    {
      'title': 'Laundry Sedang Dicuci',
      'message': 'Pakaian kamu sedang dalam proses pencucian.',
      'time': 'Hari ini, 11:00',
      'icon': Icons.local_laundry_service_outlined,
      'read': false,
    },
    {
      'title': 'Pesanan Selesai',
      'message': 'Laundry kamu sudah selesai dan siap diambil.',
      'time': 'Kemarin, 15:30',
      'icon': Icons.check_circle_outline,
      'read': true,
    },
  ];

  int get unreadCount =>
      notifications.where((item) => item['read'] == false).length;

  void markAsRead(int index) {
    setState(() {
      notifications[index]['read'] = true;
    });
  }

  void markAllAsRead() {
    setState(() {
      for (final item in notifications) {
        item['read'] = true;
      }
    });
  }

  void deleteNotification(int index) {
    setState(() {
      notifications.removeAt(index);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Notifikasi berhasil dihapus.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6FAFF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: dark,
        elevation: 0,
        title: const Text(
          'Notifikasi',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          if (unreadCount > 0)
            TextButton(
              onPressed: markAllAsRead,
              child: const Text(
                'Baca semua',
                style: TextStyle(
                  color: primary,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
      body: notifications.isEmpty
          ? _emptyState()
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                  child: Text(
                    '$unreadCount notifikasi belum dibaca',
                    style: const TextStyle(
                      color: grey,
                      fontSize: 13,
                    ),
                  ),
                ),

                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                    ),
                    itemCount: notifications.length,
                    itemBuilder: (context, index) {
                      final item = notifications[index];
                      final isRead = item['read'] as bool;

                      return Dismissible(
                        key: ValueKey(
                          '${item['title']}_${item['time']}',
                        ),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.only(right: 22),
                          alignment: Alignment.centerRight,
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.delete_outline,
                            color: Colors.white,
                          ),
                        ),
                        onDismissed: (_) => deleteNotification(index),
                        child: GestureDetector(
                          onTap: () => markAsRead(index),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: isRead
                                  ? Colors.white
                                  : const Color(0xFFE6F4FC),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isRead
                                    ? Colors.transparent
                                    : const Color(0xFFB9DEEF),
                              ),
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
                                    item['icon'] as IconData,
                                    color: primary,
                                    size: 23,
                                  ),
                                ),

                                const SizedBox(width: 13),

                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              item['title'] as String,
                                              style: const TextStyle(
                                                color: dark,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 14,
                                              ),
                                            ),
                                          ),
                                          if (!isRead)
                                            Container(
                                              width: 9,
                                              height: 9,
                                              decoration: const BoxDecoration(
                                                color: primary,
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                        ],
                                      ),

                                      const SizedBox(height: 7),

                                      Text(
                                        item['message'] as String,
                                        style: const TextStyle(
                                          color: grey,
                                          fontSize: 12,
                                          height: 1.5,
                                        ),
                                      ),

                                      const SizedBox(height: 9),

                                      Text(
                                        item['time'] as String,
                                        style: const TextStyle(
                                          color: grey,
                                          fontSize: 10,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }

  Widget _emptyState() {
    return const Center(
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
            'Belum Ada Notifikasi',
            style: TextStyle(
              color: dark,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 7),
          Text(
            'Notifikasi pesanan akan muncul di sini.',
            style: TextStyle(
              color: grey,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
