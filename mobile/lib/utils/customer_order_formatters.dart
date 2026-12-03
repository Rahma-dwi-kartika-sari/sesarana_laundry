String customerOrderStatus(Map<String, dynamic> order) {
  return order['status']?.toString() ?? 'Status tidak tersedia';
}

String customerOrderServiceName(Map<String, dynamic> order) {
  final service = order['service'];
  if (service is Map<String, dynamic>) {
    return service['name']?.toString() ?? 'Layanan tidak tersedia';
  }

  return 'Layanan tidak tersedia';
}

String formatCustomerDate(dynamic value) {
  final date = DateTime.tryParse(value?.toString() ?? '')?.toLocal();
  if (date == null) return 'Tanggal tidak tersedia';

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

  return '${date.day} ${months[date.month - 1]} ${date.year}';
}

String formatCustomerDateTime(dynamic value) {
  final date = DateTime.tryParse(value?.toString() ?? '')?.toLocal();
  if (date == null) return 'Waktu tidak tersedia';

  final hour = date.hour.toString().padLeft(2, '0');
  final minute = date.minute.toString().padLeft(2, '0');
  return '${formatCustomerDate(value)} • $hour:$minute';
}

String formatCustomerWeight(dynamic value) {
  final weight = value is num ? value.toDouble() : double.tryParse('$value');
  if (weight == null) return 'Berat belum tersedia';

  return '${weight.toStringAsFixed(1)} kg';
}

String formatCustomerPrice(dynamic value) {
  final price = value is num ? value.round() : int.tryParse('$value');
  if (price == null) return 'Harga tidak tersedia';

  final digits = price.toString();
  final formatted = digits.replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
    (match) => '${match[1]}.',
  );
  return 'Rp $formatted';
}

List<Map<String, dynamic>> customerOrderHistories(Map<String, dynamic> order) {
  final histories = order['histories'];
  if (histories is! List) return const [];

  return histories
      .whereType<Map<String, dynamic>>()
      .map(Map<String, dynamic>.from)
      .toList();
}
