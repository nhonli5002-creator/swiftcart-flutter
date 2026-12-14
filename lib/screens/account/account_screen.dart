import 'package:flutter/material.dart';
import '../../models/app_models.dart';
import '../../services/cart_service.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  // Danh sách địa chỉ lưu trữ
  int _selectedAddressIndex = 0;
  final List<Map<String, String>> _addresses = [
    {
      'title': 'Nhà riêng (Mặc định)',
      'detail': '345 Đường Wilshire, P. Bến Nghé, Q.1, TP.HCM',
      'phone': '0987654321'
    },
    {
      'title': 'Trường Đại học',
      'detail': 'Đại học Kinh tế - Kỹ thuật Bình Dương, Thủ Dầu Một',
      'phone': '0987654321'
    },
    {
      'title': 'Văn phòng',
      'detail': 'Tòa nhà Bitexco, Quận 1, TP.HCM',
      'phone': '0912345678'
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Tài Khoản',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          // Nút Bánh răng -> Mở trang Cài đặt (/settings)
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Colors.black87),
            onPressed: () => Navigator.pushNamed(context, '/settings'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // 1. THẺ THÔNG TIN CÁ NHÂN
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 30,
                    backgroundImage: NetworkImage('https://i.pravatar.cc/150?img=5'),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Phan Minh Nhơn',
                          style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.black87),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'nhon.phan@example.com',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.amber[50],
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: Colors.amber.shade300),
                          ),
                          child: const Text(
                            'Thành viên Vàng (Gold)',
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.orange),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 2. THANH TRẠNG THÁI ĐƠN HÀNG NHANH
            Container(
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildOrderShortcut(Icons.account_balance_wallet_outlined, 'Chờ xác nhận', () {
                    Navigator.pushNamed(context, '/realtime-tracking');
                  }),
                  _buildOrderShortcut(Icons.inventory_2_outlined, 'Đang đóng gói', () {
                    Navigator.pushNamed(context, '/realtime-tracking');
                  }),
                  _buildOrderShortcut(Icons.local_shipping_outlined, 'Đang giao', () {
                    Navigator.pushNamed(context, '/realtime-tracking');
                  }),
                  _buildOrderShortcut(Icons.star_border, 'Đánh giá', () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Bạn chưa có đơn hàng nào cần đánh giá.')),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 3. DANH SÁCH CHỨC NĂNG TÀI KHOẢN
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                children: [
                  // Mục 1: Địa chỉ nhận hàng (Thêm / Xóa / Chọn mặc định)
                  _buildMenuItem(
                    icon: Icons.location_on_outlined,
                    title: 'Địa chỉ nhận hàng',
                    subtitle: '${_addresses.length} địa chỉ đã lưu',
                    onTap: () => _showAddressBottomSheet(context),
                  ),
                  const Divider(height: 1, indent: 50),

                  // Mục 2: Phương thức thanh toán
                  _buildMenuItem(
                    icon: Icons.credit_card_outlined,
                    title: 'Phương thức thanh toán',
                    subtitle: 'Ví SwiftPay, Thẻ ATM',
                    onTap: () => _showPaymentBottomSheet(context),
                  ),
                  const Divider(height: 1, indent: 50),

                  // Mục 3: Sản phẩm yêu thích
                  _buildMenuItem(
                    icon: Icons.favorite_border,
                    title: 'Sản phẩm yêu thích',
                    subtitle: '${mockProducts.length} sản phẩm',
                    onTap: () => _showFavoritesBottomSheet(context),
                  ),
                  const Divider(height: 1, indent: 50),

                  // Mục 4: Kho Mã giảm giá -> Chuyển sang Trang Khuyến Mãi (/promotion)
                  _buildMenuItem(
                    icon: Icons.confirmation_number_outlined,
                    title: 'Kho Mã giảm giá',
                    subtitle: '5 mã ưu đãi',
                    onTap: () => Navigator.pushNamed(context, '/promotion'),
                  ),
                  const Divider(height: 1, indent: 50),

                  // Mục 5: Trung tâm hỗ trợ -> Chuyển sang Khung Chat (/chat)
                  _buildMenuItem(
                    icon: Icons.headset_mic_outlined,
                    title: 'Trung tâm hỗ trợ',
                    subtitle: 'Giải đáp 24/7',
                    onTap: () => Navigator.pushNamed(context, '/chat'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 4. NÚT CHUYỂN SANG CHẾ ĐỘ TÀI XẾ / SHIPPER
            InkWell(
              onTap: () => Navigator.pushNamed(context, '/shipper-orders'),
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.two_wheeler, color: Colors.blueAccent, size: 28),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Chế độ Tài xế / Shipper',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.blueAccent),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Xem danh sách đơn cần giao gần bạn',
                            style: TextStyle(fontSize: 12, color: Colors.black54),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, color: Colors.blueAccent),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // 5. NÚT ĐĂNG XUẤT
            SizedBox(
              width: double.infinity,
              height: 46,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.redAccent),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.logout, color: Colors.redAccent, size: 18),
                label: const Text('Đăng xuất', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                onPressed: () {
                  Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
                },
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),

      // BOTTOM NAVIGATION BAR
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 3, // Tab Tài khoản
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: Colors.blueAccent,
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          if (index == 0) Navigator.pushReplacementNamed(context, '/home');
          if (index == 1) Navigator.pushNamed(context, '/search');
          if (index == 2) Navigator.pushNamed(context, '/cart-checkout');
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Trang chủ'),
          BottomNavigationBarItem(icon: Icon(Icons.explore_outlined), label: 'Khám phá'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_cart_outlined), label: 'Giỏ hàng'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Tài khoản'),
        ],
      ),
    );
  }

  // Widget dựng nút tắt trạng thái đơn hàng
  Widget _buildOrderShortcut(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, color: Colors.black87, size: 24),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(fontSize: 11, color: Colors.black87)),
        ],
      ),
    );
  }

  // Widget dựng từng dòng menu cài đặt tài khoản
  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.grey[700], size: 22),
      title: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
      onTap: onTap,
    );
  }

  // =========================================================================
  // CÁC POPUP TƯƠNG TÁC TRỰC TIẾP
  // =========================================================================

  // 1. Popup Địa chỉ nhận hàng (Có Thêm, Xóa & Chọn mặc định)
  void _showAddressBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Địa chỉ nhận hàng đã lưu',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      TextButton.icon(
                        icon: const Icon(Icons.add_circle_outline, size: 18),
                        label: const Text('Thêm mới', style: TextStyle(fontWeight: FontWeight.bold)),
                        onPressed: () {
                          _showAddAddressDialog(context, (newAddr) {
                            setModalState(() => _addresses.add(newAddr));
                            setState(() {});
                          });
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  if (_addresses.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(
                        child: Text('Chưa có địa chỉ nào. Hãy bấm "Thêm mới"!', style: TextStyle(color: Colors.grey)),
                      ),
                    )
                  else
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 320),
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: _addresses.length,
                        itemBuilder: (context, index) {
                          final addr = _addresses[index];
                          return RadioListTile<int>(
                            value: index,
                            groupValue: _selectedAddressIndex,
                            activeColor: Colors.blueAccent,
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              addr['title']!,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                            subtitle: Text(
                              '${addr['detail']} - SĐT: ${addr['phone']}',
                              style: const TextStyle(fontSize: 12),
                            ),
                            // Nút Xóa địa chỉ
                            secondary: IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                              onPressed: () {
                                setModalState(() {
                                  _addresses.removeAt(index);
                                  if (_selectedAddressIndex >= _addresses.length) {
                                    _selectedAddressIndex = _addresses.isEmpty ? 0 : _addresses.length - 1;
                                  }
                                });
                                setState(() {});
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Đã xóa địa chỉ!')),
                                );
                              },
                            ),
                            onChanged: (val) {
                              setModalState(() => _selectedAddressIndex = val!);
                              setState(() => _selectedAddressIndex = val!);
                            },
                          );
                        },
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // Form Dialog nhập địa chỉ mới
  void _showAddAddressDialog(BuildContext context, Function(Map<String, String>) onSave) {
    final titleController = TextEditingController();
    final detailController = TextEditingController();
    final phoneController = TextEditingController(text: '0987654321');

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          title: const Text('Thêm địa chỉ mới', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Tên gợi nhớ (VD: Nhà riêng, Ký túc xá...)',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: detailController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Địa chỉ chi tiết (Số nhà, Đường, Phường/Xã...)',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Số điện thoại nhận hàng',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Hủy', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () {
                if (titleController.text.isNotEmpty && detailController.text.isNotEmpty) {
                  onSave({
                    'title': titleController.text,
                    'detail': detailController.text,
                    'phone': phoneController.text,
                  });
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Đã thêm địa chỉ mới!')),
                  );
                }
              },
              child: const Text('Lưu địa chỉ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  // 2. Popup Phương thức thanh toán
  void _showPaymentBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) {
        return const Padding(
          padding: EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Phương thức thanh toán liên kết', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              SizedBox(height: 12),
              ListTile(
                leading: Icon(Icons.account_balance_wallet, color: Colors.blueAccent),
                title: Text('Ví điện tử SwiftPay', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                subtitle: Text('Số dư khả dụng: \$450.00 • Đã liên kết'),
                trailing: Icon(Icons.check_circle, color: Colors.green),
              ),
              Divider(),
              ListTile(
                leading: Icon(Icons.credit_card, color: Colors.deepOrange),
                title: Text('Thẻ ATM Nội địa / Visa', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                subtitle: Text('Vietcombank •••• 8892'),
                trailing: Icon(Icons.check_circle, color: Colors.green),
              ),
            ],
          ),
        );
      },
    );
  }

  // 3. Popup Sản phẩm yêu thích
  void _showFavoritesBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Sản phẩm bạn đã yêu thích', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              SizedBox(
                height: 240,
                child: ListView.builder(
                  itemCount: mockProducts.length,
                  itemBuilder: (context, index) {
                    final product = mockProducts[index];
                    return ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(product.imageUrl, width: 48, height: 48, fit: BoxFit.cover),
                      ),
                      title: Text(product.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                      subtitle: Text('\$${product.price.toStringAsFixed(2)}', style: const TextStyle(color: Colors.deepOrange, fontWeight: FontWeight.bold)),
                      trailing: IconButton(
                        icon: const Icon(Icons.add_shopping_cart, color: Colors.blueAccent),
                        onPressed: () {
                          CartService.addToCart(product: product, quantity: 1);
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Đã thêm ${product.name} vào giỏ hàng!')),
                          );
                        },
                      ),
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.pushNamed(context, '/product-detail', arguments: product);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}