import 'dart:async';
import 'package:flutter/material.dart';
import '../core/api_client.dart';

class LaundryTrackingPage extends StatefulWidget {
  final Map<String, dynamic> order;

  const LaundryTrackingPage({
    super.key,
    required this.order,
  });

  @override
  State<LaundryTrackingPage> createState() => _LaundryTrackingPageState();
}

class _LaundryTrackingPageState extends State<LaundryTrackingPage> {
  static const Color primary = Color(0xFF00658F);
  static const Color background = Color(0xFFF2F8FD);
  static const Color dark = Color(0xFF132C3D);
  static const Color grey = Color(0xFF627D90);

  final ApiClient _apiClient = ApiClient();
  late Map<String, dynamic> _currentOrder;
  Timer? _timer;
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    _currentOrder = Map<String, dynamic>.from(widget.order);
    _refreshOrder();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => _refreshOrder());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _extractCode(Map<String, dynamic> item) {
    if (item['order_number'] != null &&
        item['order_number'].toString().isNotEmpty) {
      return item['order_number'].toString();
    }
    if (item['code'] != null && item['code'].toString().isNotEmpty) {
      return item['code'].toString();
    }
    return '#${item['id'] ?? '-'}';
  }

  Future<void> _refreshOrder() async {
    if (_isRefreshing) return;
    _isRefreshing = true;

    try {
      final response = await _apiClient.get(
        'orders/me',
        authenticated: true,
      );

      final rawList = response['data'];
      if (rawList is List) {
        final rawMap = _currentOrder['raw'];
        final targetDbId =
            rawMap is Map ? rawMap['id']?.toString() : null;
        final targetCode = _currentOrder['id']?.toString();

        for (final item in rawList) {
          if (item is Map) {
            final mapItem = Map<String, dynamic>.from(item);
            final sameDbId = targetDbId != null &&
                mapItem['id']?.toString() == targetDbId;
            final sameCode = targetCode != null &&
                _extractCode(mapItem) == targetCode;

            if (sameDbId || sameCode) {
              final latestStatus =
                  (mapItem['status'] ?? mapItem['current_status'] ?? '')
                      .toString();
              if (mounted) {
                setState(() {
                  _currentOrder = {
                    ..._currentOrder,
                    'status': latestStatus,
                    'raw': mapItem,
                  };
                });
              }
              break;
            }
          }
        }
      }
    } catch (_) {
    } finally {
      _isRefreshing = false;
    }
  }

  int _resolveCurrentStep() {
    final rawMap = _currentOrder['raw'];
    final rawFromServer = rawMap is Map
        ? (rawMap['status'] ?? rawMap['current_status'] ?? '').toString()
        : '';
    final status = (rawFromServer.isNotEmpty
            ? rawFromServer
            : (_currentOrder['status'] ?? ''))
        .toString()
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
    if (status.contains('terima') || status.contains('received')) {
      return 1;
    }

    final step = int.tryParse(_currentOrder['step']?.toString() ?? '1') ?? 1;
    return step.clamp(1, 4);
  }

  @override
  Widget build(BuildContext context) {
    final currentStep = _resolveCurrentStep();

    final steps = [
      {
        'title': 'Pesanan Diterima',
        'desc': 'Pesanan telah diterima oleh pihak SESARANA.',
        'icon': Icons.inventory_2_outlined,
      },
      {
        'title': 'Sedang Dicuci',
        'desc': 'Pakaian sedang melalui proses pencucian.',
        'icon': Icons.local_laundry_service_outlined,
      },
      {
        'title': 'Proses Setrika',
        'desc': 'Pakaian sedang disetrika dan dirapikan.',
        'icon': Icons.iron_outlined,
      },
      {
        'title': 'Pesanan Selesai',
        'desc': 'Pakaian selesai dan siap diambil.',
        'icon': Icons.check_circle_outline,
      },
    ];

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        elevation: 0,
        foregroundColor: dark,
        title: const Text(
          'Lacak Laundry',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: _refreshOrder,
            icon: const Icon(Icons.refresh, color: primary),
            tooltip: 'Perbarui Status',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshOrder,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Progres Pesanan',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: dark,
                  ),
                ),
                Text(
                  _currentOrder['id']?.toString() ?? '-',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            ...List.generate(steps.length, (index) {
              final stepNumber = index + 1;
              final isCompleted = stepNumber < currentStep;
              final isCurrent = stepNumber == currentStep;
              final isActive = stepNumber <= currentStep;
              final item = steps[index];

              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: isActive ? primary : const Color(0xFFE3EBF1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            item['icon'] as IconData,
                            color: isActive ? Colors.white : grey,
                            size: 20,
                          ),
                        ),
                        if (index < steps.length - 1)
                          Expanded(
                            child: Container(
                              width: 2.5,
                              margin: const EdgeInsets.symmetric(vertical: 4),
                              color: isCompleted
                                  ? primary
                                  : const Color(0xFFD5E2EC),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isCurrent
                              ? const Color(0xFFE2F1FA)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isCurrent
                                ? primary
                                : const Color(0xFFD7EBF7),
                            width: isCurrent ? 1.4 : 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item['title'] as String,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: isActive ? primary : grey,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              item['desc'] as String,
                              style: TextStyle(
                                fontSize: 13,
                                color: isActive ? dark : grey,
                              ),
                            ),
                            if (isCurrent) ...[
                              const SizedBox(height: 8),
                              const Text(
                                'Status saat ini',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: primary,
                                ),
                              ),
                            ] else if (isCompleted) ...[
                              const SizedBox(height: 8),
                              const Text(
                                'Selesai diproses',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF159B78),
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
          ],
        ),
      ),
    );
  }
}