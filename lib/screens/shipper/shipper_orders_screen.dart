import 'package:flutter/material.dart';

class ShipperOrdersScreen extends StatefulWidget {
  const ShipperOrdersScreen({super.key});

  @override
  State<ShipperOrdersScreen> createState() => _ShipperOrdersScreenState();
}

class _ShipperOrdersScreenState extends State<ShipperOrdersScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Giả lập dữ liệu các đơn hàng cho Shipper
  final List<Map<String, dynamic>> _newOrders = [
    {
      'id': 'ST-88317',
      'customerName': 'Phan Minh Nhơn',
      'phone': '0987654321',
      'address': '345 Đường Wilshire, P. Bến Nghé, Quận 1, TP.HCM',
      'distance': '2.5 km',
      'cod': 1293.00,
      'shippingFee': 5.00,
      'isPaid': true, // Đã thanh toán qua ví
    },
    {
      'id': 'ST-99201',
      'customerName': 'Nguyễn Văn A',
      'phone': '0911223344',
      'address': 'Tòa nhà Bitexco, Số 2 Hải Triều, Quận 1, TP.HCM',
      'distance': '3.2 km',
      'cod': 45.00, // Khách chọn COD
      'shippingFee': 3.00,
      'isPaid': false,
    },
  ];

  final List<Map<String, dynamic>> _deliveringOrders = [
    {
      'id': 'ST-77422',
      'customerName': 'Trần Thị B',
      'phone': '0909090909',
      'address': 'Ký túc xá ĐHQG, Linh Trung, Thủ Đức, TP.HCM',
      'distance': '12 km',
      'cod': 89.00,
      'shippingFee': 10.00,
      'isPaid': false,
    }
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _acceptOrder(int index) {
    final order = _newOrders[index];
    setState(() {
      _newOrders.removeAt(index);
      _deliveringOrders.insert(0, order);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Đã nhận đơn ${order['id']}. Vui lòng tới kho lấy hàng!')),
    );
    _tabController.animateTo(1); // Chuyển sang tab Đang giao
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Khu Vực Tài Xế', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
          )
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.deepOrange,
          indicatorWeight: 3,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          tabs: const [
            Tab(text: 'Đơn Mới'),
            Tab(text: 'Đang Giao'),
            Tab(text: 'Hoàn Thành'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // TAB 1: ĐƠN MỚI (CHỜ NHẬN)
          _buildOrderList(_newOrders, isNewOrder: true),

          // TAB 2: ĐANG GIAO
          _buildOrderList(_deliveringOrders, isNewOrder: false),

          // TAB 3: ĐÃ GIAO (Lịch sử)
          const Center(
            child: Text(
              'Chưa có đơn hàng nào hoàn thành hôm nay.',
              style: TextStyle(color: Colors.grey),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildOrderList(List<Map<String, dynamic>> orders, {required bool isNewOrder}) {
    if (orders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_outlined, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            const Text('Không có đơn hàng nào.', style: TextStyle(color: Colors.grey, fontSize: 16)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final order = orders[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Mã đơn hàng & Khoảng cách
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.receipt_long, color: Colors.blueAccent, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          '#${order['id']}',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        order['distance'],
                        style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                    )
                  ],
                ),
                const Divider(height: 24),

                // 2. Thông tin khách hàng & Địa chỉ
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.location_on, color: Colors.redAccent, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            order['customerName'],
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            order['address'],
                            style: TextStyle(color: Colors.grey[700], fontSize: 13, height: 1.4),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'SĐT: ${order['phone']}',
                            style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // 3. Tiền Thu Hộ (COD) & Phí Ship (Thu nhập)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Thu Hộ (COD)', style: TextStyle(color: Colors.grey, fontSize: 12)),
                          const SizedBox(height: 4),
                          Text(
                            order['isPaid'] ? 'Đã thanh toán ví' : '\$${(order['cod'] as num).toStringAsFixed(2)}',
                            style: TextStyle(
                              color: order['isPaid'] ? Colors.green : Colors.deepOrange,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text('Thu nhập tài xế', style: TextStyle(color: Colors.grey, fontSize: 12)),
                          const SizedBox(height: 4),
                          Text(
                            '+\$${(order['shippingFee'] as num).toStringAsFixed(2)}',
                            style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // 4. Các Nút Thao Tác (Action Buttons)
                if (isNewOrder)
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueAccent,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: () => _acceptOrder(index),
                      child: const Text('Nhận Đơn Ngay', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  )
                else
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          icon: const Icon(Icons.call, color: Colors.green, size: 18),
                          label: const Text('Gọi Khách', style: TextStyle(color: Colors.green)),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Đang gọi cho ${order['customerName']}...')),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepOrange,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          icon: const Icon(Icons.check_circle, color: Colors.white, size: 18),
                          label: const Text('Đã Giao Xong', style: TextStyle(color: Colors.white)),
                          onPressed: () {
                            setState(() {
                              _deliveringOrders.removeAt(index);
                            });
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Xác nhận giao hàng thành công!')),
                            );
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
    );
  }
}