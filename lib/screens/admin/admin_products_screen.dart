import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AdminProductsScreen extends StatefulWidget {
  const AdminProductsScreen({super.key});

  @override
  State<AdminProductsScreen> createState() => _AdminProductsScreenState();
}

class _AdminProductsScreenState extends State<AdminProductsScreen> {
  List<dynamic> _products = [];
  bool _isLoading = true;

  // Điền IP máy ảo hoặc Localhost (10.0.2.2 cho Android Emulator)
  final String apiUrl = 'http://192.168.1.15:5000/api/admin/products';

  @override
  void initState() {
    super.initState();
    _fetchProducts();
  }

  // LẤY DANH SÁCH TỪ SQL SERVER
  Future<void> _fetchProducts() async {
    setState(() => _isLoading = true);
    try {
      final response = await http.get(Uri.parse(apiUrl));
      if (response.statusCode == 200) {
        setState(() {
          _products = json.decode(response.body);
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Lỗi kết nối: $e');
      setState(() => _isLoading = false);
    }
  }

  // XÓA SẢN PHẨM
  Future<void> _deleteProduct(int id) async {
    try {
      final response = await http.delete(Uri.parse('$apiUrl/delete/$id'));
      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã xóa sản phẩm')));
        _fetchProducts(); // Tải lại danh sách
      }
    } catch (e) {
      print('Lỗi xóa: $e');
    }
  }

  // HIỂN THỊ FORM THÊM / SỬA (BOTTOM SHEET)
  void _showProductForm({Map<String, dynamic>? product}) {
    final isEdit = product != null;
    final nameController = TextEditingController(text: isEdit ? product['Name'] : '');
    final priceController = TextEditingController(text: isEdit ? product['Price'].toString() : '');
    final imageController = TextEditingController(text: isEdit ? product['ImageUrl'] : '');
    final descController = TextEditingController(text: isEdit ? product['Description'] : '');

    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (ctx) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
              top: 20, left: 16, right: 16,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(isEdit ? 'Sửa Sản Phẩm' : 'Thêm Sản Phẩm Mới', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Tên sản phẩm')),
                TextField(controller: priceController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Giá (\$)')),
                TextField(controller: imageController, decoration: const InputDecoration(labelText: 'Link ảnh (URL)')),
                TextField(controller: descController, decoration: const InputDecoration(labelText: 'Mô tả')),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () async {
                    final body = json.encode({
                      'Name': nameController.text,
                      'Price': double.tryParse(priceController.text) ?? 0.0,
                      'ImageUrl': imageController.text,
                      'Description': descController.text,
                    });

                    if (isEdit) {
                      // Gọi API UPDATE
                      await http.put(Uri.parse('$apiUrl/update/${product['ProductId']}'),
                          headers: {'Content-Type': 'application/json'}, body: body);
                    } else {
                      // Gọi API ADD
                      await http.post(Uri.parse('$apiUrl/add'),
                          headers: {'Content-Type': 'application/json'}, body: body);
                    }

                    Navigator.pop(ctx);
                    _fetchProducts(); // Tải lại dữ liệu mới nhất
                  },
                  child: Text(isEdit ? 'Cập Nhật' : 'Lưu Sản Phẩm'),
                ),
                const SizedBox(height: 20),
              ],
            ),
          );
        }
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý Sản phẩm', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.deepOrange,
        onPressed: () => _showProductForm(), // Mở form Thêm mới
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
        itemCount: _products.length,
        itemBuilder: (context, index) {
          final product = _products[index];
          return ListTile(
            leading: product['ImageUrl'] != null
                ? Image.network(product['ImageUrl'], width: 50, height: 50, fit: BoxFit.cover)
                : const Icon(Icons.image),
            title: Text(product['Name'] ?? 'Chưa có tên', style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('\$${product['Price']}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.blue),
                  onPressed: () => _showProductForm(product: product), // Mở form Sửa
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _deleteProduct(product['ProductId']), // Xóa
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}