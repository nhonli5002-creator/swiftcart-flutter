import 'package:flutter/material.dart';
import '../../services/api_client.dart';
import 'cart_checkout_screen.dart';

class CartScreen extends StatefulWidget {
  final int userId; // ID của người dùng hiện tại (Ví dụ: 1)
  const CartScreen({super.key, required this.userId});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  late Future<List<dynamic>> _cartFuture;

  @override
  void initState() {
    super.initState();
    _loadCart();
  }

  void _loadCart() {
    setState(() {
      _cartFuture = ApiClient.fetchCart(widget.userId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Giỏ hàng của tôi'),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _cartFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Lỗi tải giỏ hàng: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                'Giỏ hàng của bạn đang trống!',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          final cartItems = snapshot.data!;

          // Tính tổng tiền giỏ hàng
          double totalAmount = 0;
          for (var item in cartItems) {
            totalAmount += (item['Price'] ?? 0) * (item['Quantity'] ?? 1);
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  itemCount: cartItems.length,
                  itemBuilder: (context, index) {
                    final item = cartItems[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      elevation: 2,
                      child: ListTile(
                        leading: Image.network(
                          item['ImageUrl'] ?? '',
                          width: 50,
                          height: 50,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.image, size: 40),
                        ),
                        title: Text(item['Name'] ?? '',
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(
                          'Giá: ${item['Price']} đ\nSố lượng: ${item['Quantity']}',
                        ),
                        isThreeLine: true,
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () async {
                            bool success = await ApiClient.removeFromCart(item['CartId']);
                            if (success) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Đã xóa sản phẩm khỏi giỏ!')),
                                );
                              }
                              _loadCart(); // Tải lại danh sách giỏ hàng sau khi xóa
                            }
                          },
                        ),
                      ),
                    );
                  },
                ),
              ),
              // Thanh tổng tiền và nút Thanh toán ở đáy màn hình
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.3),
                      spreadRadius: 1,
                      blurRadius: 5,
                      offset: const Offset(0, -3),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Tổng thanh toán:', style: TextStyle(color: Colors.grey)),
                        Text(
                          '${totalAmount.toStringAsFixed(0)} đ',
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold, color: Colors.red),
                        ),
                      ],
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueAccent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      ),
                      onPressed: () {
                        // Chuyển sang màn hình CartCheckoutScreen
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const CartCheckoutScreen(),
                          ),
                        ).then((_) => _loadCart()); // Cập nhật lại giỏ hàng khi quay về
                      },
                      child: const Text('Tiến hành Đặt hàng', style: TextStyle(fontSize: 16)),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}