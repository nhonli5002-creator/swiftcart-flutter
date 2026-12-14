import 'package:flutter/material.dart';

class NotificationItem {
  final String id;
  final String title;
  final String body;
  final String time;
  final String type; // 'order', 'promo', 'system'
  bool isRead;

  NotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.time,
    required this.type,
    this.isRead = false,
  });
}

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  int _selectedFilter = 0; // 0: Tất cả, 1: Đơn hàng, 2: Khuyến mãi, 3: Hệ thống

  final List<NotificationItem> _notifications = [
    NotificationItem(
      id: '1',
      title: 'Tài xế đang giao hàng',
      body: 'Đơn hàng #ST-88317 của bạn đã được tài xế David Miller tiếp nhận và đang trên đường giao đến.',
      time: '10 phút trước',
      type: 'order',
      isRead: false,
    ),
    NotificationItem(
      id: '2',
      title: 'Voucher Siêu Giảm Giá 50%',
      body: 'Bạn nhận được 01 Mã giảm giá 50% áp dụng cho ngành hàng Điện thoại & Phụ kiện. Sử dụng ngay!',
      time: '2 giờ trước',
      type: 'promo',
      isRead: false,
    ),
    NotificationItem(
      id: '3',
      title: 'Xác nhận đặt hàng thành công',
      body: 'Đơn hàng #ST-88317 đã được xác nhận thành công. Tổng thanh toán: \$1,293.00.',
      time: 'Hôm qua',
      type: 'order',
      isRead: true,
    ),
    NotificationItem(
      id: '4',
      title: 'Bảo trì hệ thống định kỳ',
      body: 'SwiftCart sẽ tiến hành nâng cấp hệ thống vào 02:00 sáng ngày mai. Dịch vụ có thể gián đoạn nhẹ.',
      time: '2 ngày trước',
      type: 'system',
      isRead: true,
    ),
  ];

  List<NotificationItem> get _filteredNotifications {
    if (_selectedFilter == 1) return _notifications.where((n) => n.type == 'order').toList();
    if (_selectedFilter == 2) return _notifications.where((n) => n.type == 'promo').toList();
    if (_selectedFilter == 3) return _notifications.where((n) => n.type == 'system').toList();
    return _notifications;
  }

  void _markAllAsRead() {
    setState(() {
      for (var item in _notifications) {
        item.isRead = true;
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Đã đánh dấu tất cả thông báo là đã đọc')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Thông báo', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.done_all, color: Colors.blueAccent),
            tooltip: 'Đánh dấu đã đọc',
            onPressed: _markAllAsRead,
          ),
        ],
      ),
      body: Column(
        children: [
          // 1. THANH LỌC THÔNG BÁO (TAB FILTER)
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                _buildFilterChip(0, 'Tất cả'),
                const SizedBox(width: 8),
                _buildFilterChip(1, 'Đơn hàng'),
                const SizedBox(width: 8),
                _buildFilterChip(2, 'Khuyến mãi'),
                const SizedBox(width: 8),
                _buildFilterChip(3, 'Hệ thống'),
              ],
            ),
          ),

          // 2. DANH SÁCH THÔNG BÁO
          Expanded(
            child: _filteredNotifications.isEmpty
                ? const Center(
              child: Text('Không có thông báo nào', style: TextStyle(color: Colors.grey)),
            )
                : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _filteredNotifications.length,
              itemBuilder: (context, index) {
                final item = _filteredNotifications[index];
                return GestureDetector(
                  onTap: () {
                    setState(() => item.isRead = true);
                    if (item.type == 'order') {
                      Navigator.pushNamed(context, '/realtime-tracking');
                    }
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: item.isRead ? Colors.white : Colors.blue[50]?.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: item.isRead ? Colors.grey.shade200 : Colors.blueAccent.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _getNotificationIcon(item.type),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      item.title,
                                      style: TextStyle(
                                        fontWeight: item.isRead ? FontWeight.w600 : FontWeight.bold,
                                        fontSize: 14,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ),
                                  if (!item.isRead)
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: const BoxDecoration(
                                        color: Colors.blueAccent,
                                        shape: BoxShape.circle,
                                      ),
                                    )
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item.body,
                                style: TextStyle(fontSize: 12, color: Colors.grey[700], height: 1.3),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                item.time,
                                style: const TextStyle(fontSize: 10, color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(int index, String label) {
    final isSelected = _selectedFilter == index;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: Colors.blueAccent,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : Colors.black87,
        fontWeight: FontWeight.bold,
        fontSize: 12,
      ),
      onSelected: (val) => setState(() => _selectedFilter = index),
    );
  }

  Widget _getNotificationIcon(String type) {
    IconData iconData;
    Color iconColor;
    Color bgColor;

    switch (type) {
      case 'order':
        iconData = Icons.local_shipping_outlined;
        iconColor = Colors.deepOrange;
        bgColor = Colors.orange[50]!;
        break;
      case 'promo':
        iconData = Icons.confirmation_number_outlined;
        iconColor = Colors.blueAccent;
        bgColor = Colors.blue[50]!;
        break;
      default:
        iconData = Icons.notifications_none_outlined;
        iconColor = Colors.purple;
        bgColor = Colors.purple[50]!;
    }

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
      child: Icon(iconData, color: iconColor, size: 20),
    );
  }
}