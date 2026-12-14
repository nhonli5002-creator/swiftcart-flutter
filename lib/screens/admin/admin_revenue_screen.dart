import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:math'; // Dùng để tính toán tỷ lệ chiều cao biểu đồ

class AdminRevenueScreen extends StatefulWidget {
  const AdminRevenueScreen({super.key});

  @override
  State<AdminRevenueScreen> createState() => _AdminRevenueScreenState();
}

class _AdminRevenueScreenState extends State<AdminRevenueScreen> {
  Map<String, dynamic> _overview = {};
  List<dynamic> _chartData = [];
  bool _isLoading = true;

  final String apiUrl = 'http://192.168.1.15:5000/api/admin/revenue/summary';

  @override
  void initState() {
    super.initState();
    _fetchRevenueData();
  }

  Future<void> _fetchRevenueData() async {
    setState(() => _isLoading = true);
    try {
      final response = await http.get(Uri.parse(apiUrl));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _overview = data['overview'];
          _chartData = data['chartData'];
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Lỗi lấy dữ liệu doanh thu: $e');
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Báo Cáo Doanh Thu', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.green))
          : RefreshIndicator(
        onRefresh: _fetchRevenueData,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. THẺ TỔNG DOANH THU LỚN
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF4CAF50), Color(0xFF2E7D32)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(color: Colors.green.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4)),
                  ],
                ),
                child: Column(
                  children: [
                    const Text('TỔNG DOANH THU (TẤT CẢ)', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(
                      '\$${(_overview['TotalRevenue'] ?? 0).toStringAsFixed(2)}',
                      style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 2. THẺ PHỤ (TỔNG ĐƠN & KHÁCH HÀNG)
              Row(
                children: [
                  Expanded(
                    child: _buildSummaryCard(
                      'Tổng đơn hàng',
                      '${_overview['TotalOrders'] ?? 0}',
                      Icons.shopping_bag_outlined,
                      Colors.orange,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildSummaryCard(
                      'Khách hàng',
                      '${_overview['TotalCustomers'] ?? 0}',
                      Icons.people_outline,
                      Colors.blueAccent,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // 3. BIỂU ĐỒ CỘT DOANH THU 7 NGÀY (Tự code bằng Container)
              const Text('DOANH THU 7 NGÀY GẦN NHẤT', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.grey)),
              const SizedBox(height: 12),
              Container(
                height: 250,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: _buildCustomBarChart(),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  // Widget xây dựng Thẻ phụ
  Widget _buildSummaryCard(String title, String value, IconData icon, Color iconColor) {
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
          Icon(icon, color: iconColor, size: 28),
          const SizedBox(height: 12),
          Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(title, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
        ],
      ),
    );
  }

  // Widget tự xây dựng Biểu đồ cột đơn giản không cần thư viện
  Widget _buildCustomBarChart() {
    if (_chartData.isEmpty) return const SizedBox();

    // Tìm giá trị lớn nhất để làm tỷ lệ 100% chiều cao (max height = 150)
    double maxAmount = 0;
    for (var item in _chartData) {
      if (item['amount'] > maxAmount) maxAmount = item['amount'].toDouble();
    }
    if (maxAmount == 0) maxAmount = 1; // Tránh lỗi chia cho 0

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: _chartData.map((data) {
        final double amount = data['amount'].toDouble();
        // Tính toán chiều cao tương đối của cột
        final double barHeight = (amount / maxAmount) * 150;

        return Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            // Tooltip số tiền
            Text('\$${amount.toInt()}', style: const TextStyle(fontSize: 10, color: Colors.green, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            // Cột biểu đồ
            Container(
              width: 24,
              height: max(barHeight, 5.0), // Chiều cao tối thiểu 5px
              decoration: BoxDecoration(
                color: Colors.green,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
              ),
            ),
            const SizedBox(height: 8),
            // Nhãn ngày (T2, T3...)
            Text(data['day'], style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
          ],
        );
      }).toList(),
    );
  }
}