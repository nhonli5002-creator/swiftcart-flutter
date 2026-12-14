import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  List<dynamic> _users = [];
  bool _isLoading = true;

  final String apiUrl = 'http://192.168.1.15:5000/api/admin/users';
  final List<String> _roleOptions = ['Customer', 'Shipper', 'Admin'];

  @override
  void initState() {
    super.initState();
    _fetchUsers();
  }

  Future<void> _fetchUsers() async {
    setState(() => _isLoading = true);
    try {
      final response = await http.get(Uri.parse(apiUrl));
      if (response.statusCode == 200) {
        setState(() {
          _users = json.decode(response.body);
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Lỗi lấy danh sách User: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _toggleUserActive(int userId, bool currentStatus) async {
    final newStatus = !currentStatus;
    try {
      final response = await http.put(
        Uri.parse('$apiUrl/toggle-active/$userId'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'IsActive': newStatus}),
      );
      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(newStatus ? 'Đã mở khóa tài khoản!' : 'Đã khóa tài khoản!')),
        );
        _fetchUsers();
      }
    } catch (e) {
      print('Lỗi cập nhật trạng thái: $e');
    }
  }

  Future<void> _changeUserRole(int userId, String newRole) async {
    try {
      final response = await http.put(
        Uri.parse('$apiUrl/change-role/$userId'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'Role': newRole}),
      );
      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Đã đổi quyền thành: $newRole')),
        );
        _fetchUsers();
      }
    } catch (e) {
      print('Lỗi đổi quyền: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Quản lý Tài khoản', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _users.length,
        itemBuilder: (context, index) {
          final user = _users[index];
          final isActive = user['IsActive'] == true || user['IsActive'] == 1;

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: Colors.grey[200],
                        child: const Icon(Icons.person, color: Colors.grey),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(user['FullName'] ?? 'Không tên', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            Text(user['Email'] ?? 'Không có email', style: const TextStyle(color: Colors.grey, fontSize: 13)),
                          ],
                        ),
                      ),
                      // Nút Khóa / Mở Khóa Tài Khoản
                      Switch(
                        value: isActive,
                        activeColor: Colors.teal,
                        onChanged: (val) => _toggleUserActive(user['UserId'], isActive),
                      )
                    ],
                  ),
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isActive ? 'Đang hoạt động' : 'Đã bị khóa',
                        style: TextStyle(color: isActive ? Colors.green : Colors.red, fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                      Row(
                        children: [
                          const Text('Quyền: ', style: TextStyle(color: Colors.grey, fontSize: 13)),
                          // Nút Cấp Quyền
                          PopupMenuButton<String>(
                            onSelected: (value) => _changeUserRole(user['UserId'], value),
                            itemBuilder: (context) {
                              return _roleOptions.map((role) {
                                return PopupMenuItem(
                                  value: role,
                                  child: Text(role),
                                );
                              }).toList();
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(color: Colors.teal[50], borderRadius: BorderRadius.circular(6)),
                              child: Row(
                                children: [
                                  Text(user['Role'] ?? 'Customer', style: const TextStyle(color: Colors.teal, fontWeight: FontWeight.bold)),
                                  const Icon(Icons.arrow_drop_down, color: Colors.teal, size: 18),
                                ],
                              ),
                            ),
                          ),
                        ],
                      )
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