import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AdminVouchersScreen extends StatefulWidget {
  const AdminVouchersScreen({super.key});

  @override
  State<AdminVouchersScreen> createState() => _AdminVouchersScreenState();
}

class _AdminVouchersScreenState extends State<AdminVouchersScreen> {
  List<dynamic> _vouchers = [];
  bool _isLoading = true;
  final String apiUrl = 'http://192.168.1.15:5000/api/admin/vouchers';

  @override
  void initState() {
    super.initState();
    _fetchVouchers();
  }

  Future<void> _fetchVouchers() async {
    setState(() => _isLoading = true);
    try {
      final response = await http.get(Uri.parse(apiUrl));
      if (response.statusCode == 200) {
        setState(() {
          _vouchers = json.decode(response.body);
          _isLoading = false;
        });
      }
    } catch (_) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _toggleVoucher(int id, bool currentStatus) async {
    final newStatus = !currentStatus;
    try {
      final response = await http.put(
        Uri.parse('$apiUrl/toggle-active/$id'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'IsActive': newStatus}),
      );
      if (response.statusCode == 200) {
        _fetchVouchers();
      }
    } catch (_) {}
  }

  Future<void> _deleteVoucher(int id) async {
    try {
      final response = await http.delete(Uri.parse('$apiUrl/delete/$id'));
      if (response.statusCode == 200) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã xóa mã ưu đãi!')));
        }
        _fetchVouchers();
      }
    } catch (_) {}
  }

  void _showAddVoucherForm() {
    final codeController = TextEditingController();
    final discountController = TextEditingController();
    final minOrderController = TextEditingController();
    final expiryController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
            top: 24, left: 16, right: 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Tạo Mã Ưu Đãi Mới', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              TextField(
                controller: codeController,
                decoration: const InputDecoration(labelText: 'Mã Voucher (VD: SUMMER50)', border: OutlineInputBorder()),
                textCapitalization: TextCapitalization.characters,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: discountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Phần trăm giảm (VD: 15)', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: minOrderController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Đơn tối thiểu áp dụng (\$)', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: expiryController,
                decoration: const InputDecoration(labelText: 'Ngày hết hạn (YYYY-MM-DD)', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.pink, padding: const EdgeInsets.all(16)),
                onPressed: () async {
                  if (codeController.text.isEmpty || discountController.text.isEmpty) return;

                  final body = json.encode({
                    'Code': codeController.text.trim(),
                    'DiscountPercent': int.tryParse(discountController.text) ?? 0,
                    'MinOrderValue': double.tryParse(minOrderController.text) ?? 0.0,
                    'ExpiryDate': expiryController.text.trim(),
                  });

                  await http.post(Uri.parse('$apiUrl/add'), headers: {'Content-Type': 'application/json'}, body: body);

                  if (ctx.mounted) Navigator.pop(ctx);
                  _fetchVouchers();
                },
                child: const Text('Lưu Mã Giảm Giá', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return 'Không rõ';
    try {
      final dt = DateTime.parse(dateStr);
      final day = dt.day.toString().padLeft(2, '0');
      final month = dt.month.toString().padLeft(2, '0');
      final year = dt.year;
      return '$day/$month/$year';
    } catch (_) {
      return dateStr;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Quản lý Voucher', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.pink,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.pink,
        onPressed: _showAddVoucherForm,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.pink))
          : ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _vouchers.length,
        itemBuilder: (context, index) {
          final v = _vouchers[index];
          final isActive = v['IsActive'] == true || v['IsActive'] == 1;
          final formattedDate = _formatDate(v['ExpiryDate']?.toString());

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.local_offer, color: Colors.pink),
                          const SizedBox(width: 8),
                          Text(v['Code']?.toString() ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.pink)),
                        ],
                      ),
                      Switch(
                        value: isActive,
                        activeColor: Colors.pink,
                        onChanged: (val) => _toggleVoucher(v['VoucherId'], isActive),
                      ),
                    ],
                  ),
                  const Divider(),
                  Text('Giảm giá: ${v['DiscountPercent']}%', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 4),
                  Text('Đơn tối thiểu: \$${v['MinOrderValue']}', style: TextStyle(color: Colors.grey[700], fontSize: 13)),
                  const SizedBox(height: 4),
                  Text('Hạn sử dụng: $formattedDate', style: TextStyle(color: Colors.grey[700], fontSize: 13)),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      icon: const Icon(Icons.delete, color: Colors.redAccent, size: 18),
                      label: const Text('Xóa mã', style: TextStyle(color: Colors.redAccent)),
                      onPressed: () => _deleteVoucher(v['VoucherId']),
                    ),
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