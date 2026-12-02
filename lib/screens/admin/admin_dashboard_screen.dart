import 'package:flutter/material.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  static const Color background = Color(0xFF101010);
  static const Color surface = Color(0xFF1B1B1B);
  static const Color surfaceLight = Color(0xFF252525);
  static const Color gold = Color(0xFFD6B779);
  static const Color ivory = Color(0xFFF5F1E8);
  static const Color muted = Color(0xFF999999);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Row(
          children: [
            Icon(Icons.diamond_outlined, color: gold, size: 23),
            SizedBox(width: 10),
            Text(
              'IKEE CAKE',
              style: TextStyle(
                color: ivory,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
                fontSize: 17,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: () => _logout(context),
            icon: const Icon(Icons.logout_rounded, color: muted),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWelcomeHeader(),
              const SizedBox(height: 28),

              _buildSectionHeading(
                'Dashboard Management',
                'Kelola seluruh aktivitas toko',
              ),
              const SizedBox(height: 17),

              _buildManagementGrid(context),

              const SizedBox(height: 28),

              _buildQuickInfo(),

              const SizedBox(height: 28),

              const Center(
                child: Text(
                  'IKEE CAKE  •  ADMIN PANEL',
                  style: TextStyle(
                    color: muted,
                    fontSize: 10,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(23),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: gold.withValues(alpha: 0.25)),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF393023), Color(0xFF211D17), Color(0xFF1B1B1B)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: gold.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(30),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.verified_user_outlined, color: gold, size: 14),
                SizedBox(width: 7),
                Text(
                  'ADMINISTRATOR',
                  style: TextStyle(
                    color: gold,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 23),
          const Text(
            'Selamat Datang,',
            style: TextStyle(color: muted, fontSize: 14),
          ),
          const SizedBox(height: 5),
          const Text(
            'Admin!',
            style: TextStyle(
              color: ivory,
              fontSize: 30,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Kelola toko dan berikan pengalaman terbaik '
            'untuk pelanggan IKKE Cake.',
            style: TextStyle(
              color: Color(0xFFB8B1A5),
              fontSize: 13,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 23),
          Divider(color: Colors.white.withValues(alpha: 0.10), height: 1),
          const SizedBox(height: 16),
          const Row(
            children: [
              Icon(Icons.storefront_outlined, color: gold, size: 18),
              SizedBox(width: 9),
              Text(
                'Store Management',
                style: TextStyle(
                  color: ivory,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Spacer(),
              Icon(Icons.arrow_forward_rounded, color: gold, size: 18),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeading(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: ivory,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 5),
        Text(subtitle, style: const TextStyle(color: muted, fontSize: 12)),
      ],
    );
  }

  Widget _buildManagementGrid(BuildContext context) {
    final menus = [
      _MenuItem(
        title: 'Kelola Produk',
        subtitle: 'Tambah dan edit produk',
        icon: Icons.cake_outlined,
        route: '/admin/products',
      ),
      _MenuItem(
        title: 'Kelola Kategori',
        subtitle: 'Atur kategori kue',
        icon: Icons.category_outlined,
        route: '/admin/categories',
      ),
      _MenuItem(
        title: 'Kelola Pesanan',
        subtitle: 'Pantau pesanan pelanggan',
        icon: Icons.receipt_long_outlined,
        route: '/admin/orders',
      ),
      _MenuItem(
        title: 'Pengaturan Toko',
        subtitle: 'Informasi dan profil toko',
        icon: Icons.store_outlined,
        route: '/admin/store',
      ),
      _MenuItem(
        title: 'Jadwal Toko',
        subtitle: 'Atur jam operasional',
        icon: Icons.calendar_month_outlined,
        route: '/admin/schedules',
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: menus.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 13,
        mainAxisSpacing: 13,
        childAspectRatio: 1.12,
      ),
      itemBuilder: (context, index) {
        final item = menus[index];

        return _buildMenuCard(context, item: item);
      },
    );
  }

  Widget _buildMenuCard(BuildContext context, {required _MenuItem item}) {
    return Material(
      color: surface,
      borderRadius: BorderRadius.circular(19),
      child: InkWell(
        borderRadius: BorderRadius.circular(19),
        onTap: () {
          Navigator.pushNamed(context, item.route);
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(19),
            border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  color: gold.withValues(alpha: 0.11),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(item.icon, color: gold, size: 23),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: ivory,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    item.subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: muted,
                      fontSize: 10,
                      height: 1.4,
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

  Widget _buildQuickInfo() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: const Row(
        children: [
          Icon(Icons.tips_and_updates_outlined, color: gold, size: 24),
          SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Informasi Admin',
                  style: TextStyle(
                    color: ivory,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Pastikan informasi produk, jadwal toko, '
                  'dan pesanan selalu diperbarui.',
                  style: TextStyle(color: muted, fontSize: 11, height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _logout(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Logout Admin?',
            style: TextStyle(color: ivory, fontWeight: FontWeight.bold),
          ),
          content: const Text(
            'Apakah kamu yakin ingin keluar dari akun admin?',
            style: TextStyle(color: muted),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Batal', style: TextStyle(color: muted)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/login',
                  (route) => false,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: gold,
                foregroundColor: background,
              ),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );
  }
}

class _MenuItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final String route;

  const _MenuItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.route,
  });
}
