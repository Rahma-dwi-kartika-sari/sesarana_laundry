
import 'package:flutter/material.dart';

class ProfilePage extends StatefulWidget {
  final Map<String, dynamic> user;
  final Future<void> Function()? onLogout;
  final ValueChanged<int>? onNavigateTab;

  const ProfilePage({
    super.key,
    required this.user,
    this.onLogout,
    this.onNavigateTab,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  static const Color primaryBlue = Color(0xFF00658F);
  static const Color backgroundColor = Color(0xFFF4F8FD);
  static const Color lightBlue = Color(0xFFE8F3FC);
  static const Color darkText = Color(0xFF092C3B);
  static const Color green = Color(0xFF159B78);

  bool notificationEnabled = true;

  String get userName =>
      widget.user['name']?.toString() ?? 'Pelanggan SESARANA';

  String get userPhone =>
      widget.user['phone']?.toString() ?? '-';

  String get userAddress =>
      widget.user['address']?.toString() ?? 'Belum diisi';

  String get userGender {
    final gender = widget.user['gender']?.toString();
    if (gender == 'P') return 'Perempuan';
    if (gender == 'L') return 'Laki-laki';
    return 'Belum diisi';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // HEADER SESARANA
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Text(
                    'SESARANA',
                    style: TextStyle(
                      color: primaryBlue,
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 12),
                  CircleAvatar(
                    radius: 23,
                    backgroundColor: lightBlue,
                    child: const Icon(
                      Icons.person,
                      color: primaryBlue,
                      size: 29,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 25),

              // JUDUL
              Row(
                children: [
                  Container(
                    width: 9,
                    height: 34,
                    decoration: BoxDecoration(
                      color: const Color(0xFF4B9BCB),
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Profil Pelanggan',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        color: darkText,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD9EEFF),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.verified,
                          color: primaryBlue,
                          size: 17,
                        ),
                        SizedBox(width: 5),
                        Text(
                          'Terverifikasi',
                          style: TextStyle(
                            color: primaryBlue,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 22),

              // PROFILE CARD
              _whiteCard(
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 39,
                      backgroundColor: lightBlue,
                      child: const Icon(
                        Icons.person,
                        color: primaryBlue,
                        size: 48,
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            userName,
                            style: const TextStyle(
                              color: darkText,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            userPhone,
                            style: const TextStyle(
                              color: Color(0xFF507789),
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Row(
                            children: [
                              Icon(
                                Icons.verified,
                                color: green,
                                size: 16,
                              ),
                              SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  'Pelanggan SESARANA',
                                  style: TextStyle(
                                    color: primaryBlue,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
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

              const SizedBox(height: 20),

              // STATISTIK
              _whiteCard(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: _statCard(
                        value: '0',
                        label: 'Total Pesanan',
                        icon: Icons.receipt_long,
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: _statCard(
                        value: '0.0',
                        suffix: ' kg',
                        label: 'Total Cucian',
                        icon: Icons.local_laundry_service,
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: _statCard(
                        value: '0',
                        label: 'Point Reward',
                        icon: Icons.stars,
                        isReward: true,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // INFORMASI KONTAK
              _whiteCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionHeader(
                      Icons.badge_outlined,
                      'Informasi Kontak & Pengiriman',
                      trailing: 'Utama',
                    ),
                    const SizedBox(height: 20),

                    _contactItem(
                      Icons.phone,
                      'Nomor Telepon',
                      userPhone,
                    ),

                    const SizedBox(height: 12),

                    _contactItem(
                      Icons.location_on_outlined,
                      'Alamat Antar-Jemput',
                      userAddress,
                    ),

                    const SizedBox(height: 12),

                    _contactItem(
                      Icons.storefront,
                      'Outlet Langganan',
                      'SESARANA Outlet Tubagus Ismail',
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // PREFERENSI DAN BANTUAN
              _whiteCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionHeader(
                      Icons.tune,
                      'Preferensi & Bantuan',
                    ),

                    const SizedBox(height: 14),

                    // NOTIFIKASI
                    Row(
                      children: [
                        _menuIcon(Icons.notifications_active_outlined),
                        const SizedBox(width: 13),
                        const Expanded(
                          child: Text(
                            'Notifikasi WhatsApp & Aplikasi',
                            style: TextStyle(
                              color: darkText,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Switch(
                          value: notificationEnabled,
                          activeThumbColor: Colors.white,
                          activeTrackColor: primaryBlue,
                          onChanged: (value) {
                            setState(() {
                              notificationEnabled = value;
                            });
                          },
                        ),
                      ],
                    ),

                    Padding(
                      padding: const EdgeInsets.only(left: 62),
                      child: Text(
                        notificationEnabled ? 'Aktif' : 'Nonaktif',
                        style: TextStyle(
                          color: notificationEnabled
                              ? green
                              : Colors.grey,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),
                    const Divider(color: lightBlue),

                    _menuItem(
                      Icons.help_outline,
                      'Bantuan & FAQ Laundry',
                      onTap: () => _showInfo(
                        'Bantuan & FAQ',
                        'Silakan hubungi Customer Care SESARANA untuk bantuan layanan laundry.',
                      ),
                    ),

                    _menuItem(
                      Icons.support_agent,
                      'Hubungi Customer Care Outlet',
                      subtitle: 'Respon cepat via WhatsApp',
                      onTap: () => _showInfo(
                        'Customer Care',
                        'Silakan hubungi petugas outlet SESARANA.',
                      ),
                    ),

                    _menuItem(
                      Icons.privacy_tip_outlined,
                      'Syarat & Kebijakan Layanan',
                      onTap: () => _showInfo(
                        'Syarat & Kebijakan',
                        'Informasi syarat dan kebijakan penggunaan layanan SESARANA.',
                      ),
                    ),

                    _menuItem(
                      Icons.info_outline,
                      'Tentang Aplikasi SESARANA',
                      trailing: 'v1.2.0',
                      onTap: () => _showInfo(
                        'Tentang SESARANA',
                        'SESARANA merupakan aplikasi layanan laundry untuk mempermudah pelanggan dalam melakukan pemesanan dan melacak status laundry.',
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              // INFORMASI PEMBARUAN
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(
                  color: lightBlue,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.verified_user_outlined,
                      color: primaryBlue,
                      size: 22,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Pembaruan data pribadi dapat dilakukan dengan mengonfirmasi ke kasir laundry saat kunjungan berikutnya demi keamanan pesanan Anda.',
                        style: TextStyle(
                          color: Color(0xFF426E80),
                          fontSize: 12,
                          height: 1.7,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              // LOGOUT
              SizedBox(
                width: double.infinity,
                height: 57,
                child: ElevatedButton.icon(
                  onPressed: widget.onLogout == null
                      ? null
                      : _confirmLogout,
                  icon: const Icon(Icons.logout),
                  label: const Text(
                    'Keluar Akun',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFDAD6),
                    foregroundColor: const Color(0xFF93000A),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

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
      ),

      // BOTTOM NAVIGATION
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 3,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: primaryBlue,
        unselectedItemColor: Colors.blueGrey,
        backgroundColor: Colors.white,
        selectedFontSize: 12,
        unselectedFontSize: 12,
        onTap: (index) {
          widget.onNavigateTab?.call(index);
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory_2_outlined),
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

  // WHITE CARD
  Widget _whiteCard({
    required Widget child,
    EdgeInsets padding = const EdgeInsets.all(16),
  }) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }

  // SECTION HEADER
  Widget _sectionHeader(
    IconData icon,
    String title, {
    String? trailing,
  }) {
    return Row(
      children: [
        Icon(icon, color: primaryBlue, size: 23),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: darkText,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        if (trailing != null)
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: lightBlue,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              trailing,
              style: const TextStyle(
                color: primaryBlue,
                fontSize: 12,
              ),
            ),
          ),
      ],
    );
  }

  // STATISTICS
  Widget _statCard({
    required String value,
    required String label,
    required IconData icon,
    String suffix = '',
    bool isReward = false,
  }) {
    return Container(
      constraints: const BoxConstraints(minHeight: 105),
      padding: const EdgeInsets.symmetric(
        horizontal: 5,
        vertical: 13,
      ),
      decoration: BoxDecoration(
        color: lightBlue,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  value,
                  style: TextStyle(
                    color: isReward
                        ? const Color(0xFFE99A12)
                        : primaryBlue,
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (suffix.isNotEmpty)
                Text(
                  suffix,
                  style: const TextStyle(
                    fontSize: 11,
                    color: primaryBlue,
                  ),
                ),
              if (isReward)
                const Icon(
                  Icons.star,
                  color: Color(0xFFE99A12),
                  size: 17,
                ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF46545D),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  // CONTACT ITEM
  Widget _contactItem(
    IconData icon,
    String title,
    String value,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: lightBlue,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 43,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              icon,
              color: primaryBlue,
              size: 23,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF56636B),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    color: darkText,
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

  // MENU ICON
  Widget _menuIcon(IconData icon) {
    return Container(
      width: 43,
      height: 43,
      decoration: BoxDecoration(
        color: lightBlue,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(
        icon,
        color: primaryBlue,
        size: 23,
      ),
    );
  }

  // MENU ITEM
  Widget _menuItem(
    IconData icon,
    String title, {
    String? subtitle,
    String? trailing,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: lightBlue,
              width: 1,
            ),
          ),
        ),
        child: Row(
          children: [
            _menuIcon(icon),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: darkText,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: lightBlue,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  trailing,
                  style: const TextStyle(
                    color: primaryBlue,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              )
            else
              const Icon(
                Icons.chevron_right,
                color: Colors.blueGrey,
              ),
          ],
        ),
      ),
    );
  }

  // INFORMATION DIALOG
  void _showInfo(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  // LOGOUT
  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Keluar Akun'),
        content: const Text(
          'Apakah kamu yakin ingin keluar dari akun SESARANA?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Keluar',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await widget.onLogout?.call();
    }
  }
}
