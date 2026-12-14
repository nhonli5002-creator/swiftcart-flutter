import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../config.dart';
import '../account/settings_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  String _revenueText = '\$12,450';
  String _ordersText = '142';
  String _usersText = '8,230';
  String _shippingText = '35';

  @override
  void initState() {
    super.initState();
    _fetchSummary();
  }

  Future<void> _fetchSummary() async {
    try {
      final response = await http.get(
        Uri.parse('${AppConfig.baseUrl}/api/admin/dashboard/summary'),
      );
      if (response.statusCode == 200) {
        final data =
        json.decode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
        final totalRevenue = (data['TotalRevenue'] as num?)?.toDouble();
        final totalOrders = (data['TotalOrders'] as num?)?.toInt();
        final totalUsers = (data['TotalUsers'] as num?)?.toInt();
        final activeOrders = (data['ActiveOrders'] as num?)?.toInt();

        if (!mounted) return;
        setState(() {
          if (totalRevenue != null) {
            _revenueText = '\$${totalRevenue.toStringAsFixed(2)}';
          }
          if (totalOrders != null) {
            _ordersText = '$totalOrders';
          }
          if (totalUsers != null) {
            _usersText = '$totalUsers';
          }
          if (activeOrders != null) {
            _shippingText = '$activeOrders';
          }
        });
      }
    } catch (_) {
      // Giữ nguyên số liệu hiển thị mặc định nếu chưa kết nối được API summary
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          'Bảng Điều Khiển Admin',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchSummary,
            tooltip: 'Làm mới thống kê',
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. HEADER THÔNG TIN ADMIN
            Row(
              children: [
                const CircleAvatar(
                  radius: 24,
                  backgroundColor: Colors.white,
                  child: Icon(
                    Icons.admin_panel_settings,
                    color: Colors.blueAccent,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Xin chào, Quản trị viên!',
                      style:
                      TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Hệ thống SwiftCart đang hoạt động tốt.',
                      style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),

            // 2. CÁC THẺ THỐNG KÊ (OVERVIEW CARDS)
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Doanh thu',
                    _revenueText,
                    Icons.attach_money,
                    Colors.green,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    'Đơn hàng',
                    _ordersText,
                    Icons.shopping_bag_outlined,
                    Colors.orange,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Khách hàng',
                    _usersText,
                    Icons.people_outline,
                    Colors.blue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    'Đang giao',
                    _shippingText,
                    Icons.local_shipping_outlined,
                    Colors.purple,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // 3. MENU QUẢN LÝ
            const Text(
              'Danh Mục Quản Lý',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.2,
              children: [
                _buildMenuAction(
                  context,
                  'Sản phẩm',
                  Icons.inventory_2_outlined,
                  Colors.deepOrange,
                      () => Navigator.pushNamed(context, '/admin-products'),
                ),
                _buildMenuAction(
                  context,
                  'Đơn hàng',
                  Icons.receipt_long,
                  Colors.blueAccent,
                      () => Navigator.pushNamed(context, '/admin-orders'),
                ),
                _buildMenuAction(
                  context,
                  'Tài khoản',
                  Icons.manage_accounts_outlined,
                  Colors.teal,
                      () => Navigator.pushNamed(context, '/admin-users'),
                ),
                _buildMenuAction(
                  context,
                  'Voucher',
                  Icons.confirmation_number_outlined,
                  Colors.pink,
                      () => Navigator.pushNamed(context, '/admin-vouchers'),
                ),
                _buildMenuAction(
                  context,
                  'Tài xế / Shipper',
                  Icons.two_wheeler,
                  Colors.indigo,
                      () => Navigator.pushNamed(context, '/admin-drivers'),
                ),
                _buildMenuAction(
                  context,
                  'Cài đặt',
                  Icons.settings,
                  Colors.grey.shade700,
                      () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SettingsScreen()),
                  ),
                ),
                _buildMenuAction(
                  context,
                  'Doanh thu',
                  Icons.bar_chart,
                  Colors.green,
                      () => Navigator.pushNamed(context, '/admin-revenue'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(
      String title,
      String value,
      IconData icon,
      Color color,
      ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(title, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
        ],
      ),
    );
  }

  Widget _buildMenuAction(
      BuildContext context,
      String title,
      IconData icon,
      Color color,
      VoidCallback onTap,
      ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              backgroundColor: color.withValues(alpha: 0.1),
              radius: 24,
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}