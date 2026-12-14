import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AdminDriversScreen extends StatefulWidget {
  const AdminDriversScreen({super.key});

  @override
  State<AdminDriversScreen> createState() => _AdminDriversScreenState();
}

class _AdminDriversScreenState extends State<AdminDriversScreen> {
  List<dynamic> _drivers = [];
  bool _isLoading = true;
  final String apiUrl = 'http://192.168.1.15:5000/api/admin/drivers';

  @override
  void initState() {
    super.initState();
    _fetchDrivers();
  }

  // GỌI API LẤY DANH SÁCH SHIPPER
  Future<void> _fetchDrivers() async {
    setState(() => _isLoading = true);
    try {
      final response = await http.get(Uri.parse(apiUrl));
      if (response.statusCode == 200) {
        setState(() {
          _drivers = json.decode(response.body);
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Lỗi lấy danh sách tài xế: $e');
      setState(() => _isLoading = false);
    }
  }

  // GỌI API BẬT/TẮT TRẠNG THÁI TÀI XẾ
  Future<void> _toggleDriverActive(int id, bool currentStatus) async {
    final newStatus = !currentStatus;
    try {
      final response = await http.put(
        Uri.parse('$apiUrl/toggle-active/$id'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'IsActive': newStatus}),
      );
      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(newStatus ? 'Đã cấp phép hoạt động!' : 'Đã đình chỉ tài xế!')),
        );
        _fetchDrivers();
      }
    } catch (e) {
      print('Lỗi cập nhật trạng thái tài xế: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Quản lý Tài xế (Shipper)', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.indigo))
          : _drivers.isEmpty
          ? const Center(child: Text('Chưa có tài xế nào đăng ký trong hệ thống.'))
          : ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _drivers.length,
        itemBuilder: (context, index) {
          final driver = _drivers[index];
          final isActive = driver['IsActive'] == true || driver['IsActive'] == 1;

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  // Dòng 1: Thông tin cơ bản
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Avatar Shipper
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: Colors.indigo.shade50,
                        child: const Icon(Icons.two_wheeler, color: Colors.indigo, size: 28),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              driver['FullName'] ?? 'Tài xế chưa cập nhật tên',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.phone, size: 14, color: Colors.grey),
                                const SizedBox(width: 4),
                                Text(driver['Phone'] ?? 'Chưa có SĐT', style: TextStyle(color: Colors.grey[700])),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                const Icon(Icons.email, size: 14, color: Colors.grey),
                                const SizedBox(width: 4),
                                Text(driver['Email'] ?? 'Chưa có email', style: TextStyle(color: Colors.grey[700], fontSize: 12)),
                              ],
                            ),
                          ],
                        ),
                      ),
                      // Trạng thái hoạt động
                      Column(
                        children: [
                          Switch(
                            value: isActive,
                            activeColor: Colors.indigo,
                            onChanged: (val) => _toggleDriverActive(driver['UserId'], isActive),
                          ),
                          Text(
                            isActive ? 'Đang chạy' : 'Đình chỉ',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: isActive ? Colors.green : Colors.red,
                            ),
                          ),
                        ],
                      )
                    ],
                  ),
                  const Divider(height: 24),

                  // Dòng 2: Nút thao tác nhanh
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.green,
                            side: const BorderSide(color: Colors.green),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          icon: const Icon(Icons.call, size: 18),
                          label: const Text('Gọi Điện'),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Đang gọi tài xế ${driver['FullName']}...')),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.blueAccent,
                            side: const BorderSide(color: Colors.blueAccent),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          icon: const Icon(Icons.chat_bubble_outline, size: 18),
                          label: const Text('Nhắn Tin'),
                          onPressed: () {
                            Navigator.pushNamed(context, '/chat'); // Chuyển sang màn hình chat
                          },
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}