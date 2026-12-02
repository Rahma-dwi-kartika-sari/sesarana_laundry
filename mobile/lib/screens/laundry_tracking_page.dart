
import 'package:flutter/material.dart';

class LaundryTrackingPage extends StatelessWidget {
  final Map<String, dynamic> order;

  const LaundryTrackingPage({
    super.key,
    required this.order,
  });

  static const Color primary = Color(0xFF00658F);
  static const Color dark = Color(0xFF021E2D);
  static const Color grey = Color(0xFF687780);

  final List<Map<String, dynamic>> steps = const [
    {
      'title': 'Pesanan Diterima',
      'description': 'Pesanan telah diterima oleh pihak SESARANA.',
      'icon': Icons.inventory_2_outlined,
    },
    {
      'title': 'Sedang Dicuci',
      'description': 'Pakaian sedang melalui proses pencucian.',
      'icon': Icons.local_laundry_service_outlined,
    },
    {
      'title': 'Proses Setrika',
      'description': 'Pakaian sedang disetrika dan dirapikan.',
      'icon': Icons.iron_outlined,
    },
    {
      'title': 'Pesanan Selesai',
      'description': 'Pakaian selesai dan siap diambil.',
      'icon': Icons.check_circle_outline,
    },
  ];

  int getCurrentStep() {
    final status = (order['status'] ?? '').toString().toLowerCase();

    if (status.contains('selesai')) return 4;
    if (status.contains('setrika')) return 3;
    if (status.contains('cuci')) return 2;
    if (status.contains('proses')) return 2;
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    final currentStep = getCurrentStep();

    return Scaffold(
      backgroundColor: const Color(0xFFF6FAFF),
      appBar: AppBar(
        title: const Text(
          'Lacak Laundry',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: dark,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: primary,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Nomor Pesanan',
                    style: TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    order['id']?.toString() ?? '-',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    order['service']?.toString() ?? '-',
                    style: const TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            const Text(
              'Progres Pesanan',
              style: TextStyle(
                color: dark,
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 22),

            ...List.generate(steps.length, (index) {
              final step = steps[index];
              final completed = index < currentStep;
              final active = index == currentStep - 1;

              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 48,
                      child: Column(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: completed
                                  ? primary
                                  : Colors.grey.shade200,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              step['icon'] as IconData,
                              color: completed
                                  ? Colors.white
                                  : Colors.grey,
                              size: 21,
                            ),
                          ),
                          if (index != steps.length - 1)
                            Expanded(
                              child: Container(
                                width: 3,
                                margin: const EdgeInsets.symmetric(
                                  vertical: 5,
                                ),
                                color: completed
                                    ? primary
                                    : Colors.grey.shade300,
                              ),
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 14),

                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 25),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: active
                              ? const Color(0xFFE2F2FC)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: active
                                ? primary
                                : Colors.transparent,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              step['title'] as String,
                              style: TextStyle(
                                color: completed ? primary : grey,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 7),
                            Text(
                              step['description'] as String,
                              style: const TextStyle(
                                color: grey,
                                fontSize: 12,
                              ),
                            ),
                            if (active) ...[
                              const SizedBox(height: 10),
                              const Text(
                                'Status saat ini',
                                style: TextStyle(
                                  color: primary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),

            const SizedBox(height: 10),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: primary,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Status pesanan diperbarui oleh admin SESARANA.',
                      style: TextStyle(
                        color: grey,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
