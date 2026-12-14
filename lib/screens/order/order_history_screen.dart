import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../services/api_service.dart';
import 'realtime_tracking_screen.dart';

class OrderHistoryScreen extends StatefulWidget {
  final int userId;

  const OrderHistoryScreen({super.key, this.userId = 1});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  List<Map<String, dynamic>> _orders = [];

  @override
  void initState() {
    super.initState();
    _fetchOrders();
  }

  Future<void> _fetchOrders() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await http.get(
        Uri.parse('${ApiService.baseUrl}/orders/${widget.userId}'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> decoded = json.decode(utf8.decode(response.bodyBytes));
        if (!mounted) return;
        setState(() {
          _orders = decoded.cast<Map<String, dynamic>>();
          _isLoading = false;
        });
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Không thể tải lịch sử đơn hàng: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _cancelOrder(int orderId) async {
    try {
      final response = await http.put(
        Uri.parse('${ApiService.baseUrl}/orders/$orderId/cancel'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'CancelReason': 'Khách hàng hủy đơn trong lịch sử đơn hàng',
        }),
      );

      if (!mounted) return;

      String msg = 'Đã hủy đơn hàng #$orderId';
      try {
        final decoded = json.decode(utf8.decode(response.bodyBytes));
        if (decoded is Map<String, dynamic> && decoded['message'] != null) {
          msg = decoded['message'].toString();
        }
      } catch (_) {}

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg)),
        );
        await _fetchOrders();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg)),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi hủy đơn: $e')),
      );
    }
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'cancelled':
      case 'canceled':
        return Colors.redAccent;
      case 'delivered':
      case 'completed':
        return Colors.green;
      case 'shipping':
        return Colors.blue;
      default:
        return Colors.deepOrange;
    }
  }

  String _statusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'cancelled':
      case 'canceled':
        return 'Đã hủy';
      case 'delivered':
      case 'completed':
        return 'Giao thành công';
      case 'shipping':
        return 'Đang giao hàng';
      case 'preparing':
        return 'Đang chuẩn bị';
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Lịch sử đơn hàng',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchOrders,
            tooltip: 'Làm mới',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
          ? Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.redAccent),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _fetchOrders,
                child: const Text('Thử lại'),
              ),
            ],
          ),
        ),
      )
          : _orders.isEmpty
          ? Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 64,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 12),
            const Text(
              'Bạn chưa có đơn hàng nào.',
              style: TextStyle(
                fontSize: 15,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 14),
            ElevatedButton(
              onPressed: () =>
                  Navigator.pushReplacementNamed(context, '/home'),
              child: const Text('Mua sắm ngay'),
            ),
          ],
        ),
      )
          : RefreshIndicator(
        onRefresh: _fetchOrders,
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: _orders.length,
          itemBuilder: (context, index) {
            final order = _orders[index];
            final orderId = (order['OrderId'] as num?)?.toInt() ?? 0;
            final orderCode =
                order['OrderCode']?.toString() ?? '#$orderId';
            final status =
                order['Status']?.toString() ?? 'preparing';
            final normalizedStatus = status.toLowerCase();
            final isDelivered = normalizedStatus == 'delivered' ||
                normalizedStatus == 'completed';
            final isCancelled = normalizedStatus == 'cancelled' ||
                normalizedStatus == 'canceled';
            final canCancel = !isDelivered && !isCancelled && orderId > 0;

            final paymentMethod =
                order['PaymentMethod']?.toString() ?? 'COD';
            final shippingAddress =
                order['ShippingAddress']?.toString() ?? '';
            final cancelReason =
                order['CancelReason']?.toString() ?? '';
            final createdAt =
                order['CreatedAt']?.toString() ?? '';
            final grandTotal =
                (order['GrandTotal'] as num?)?.toDouble() ??
                    ((order['SubTotal'] as num?)?.toDouble() ??
                        0.0) +
                        ((order['ShippingFee'] as num?)
                            ?.toDouble() ??
                            0.0);

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.grey.shade200),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          orderCode,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _statusColor(status)
                                .withValues(alpha: 0.12),
                            borderRadius:
                            BorderRadius.circular(20),
                          ),
                          child: Text(
                            _statusLabel(status),
                            style: TextStyle(
                              color: _statusColor(status),
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (createdAt.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Thời gian: $createdAt',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      'Địa chỉ: $shippingAddress',
                      style: const TextStyle(fontSize: 13),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Thanh toán: $paymentMethod',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    if (cancelReason.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Lý do hủy: $cancelReason',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.redAccent,
                        ),
                      ),
                    ],
                    const Divider(height: 18),
                    Row(
                      mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Tổng tiền: \$${grandTotal.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: Colors.deepOrange,
                          ),
                        ),
                        Row(
                          children: [
                            if (canCancel)
                              TextButton(
                                onPressed: () =>
                                    _cancelOrder(orderId),
                                child: const Text(
                                  'Hủy đơn',
                                  style: TextStyle(
                                    color: Colors.redAccent,
                                  ),
                                ),
                              ),
                            const SizedBox(width: 4),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue,
                                foregroundColor: Colors.white,
                              ),
                              onPressed: orderId <= 0
                                  ? null
                                  : () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        RealtimeTrackingScreen(
                                          orderId: orderId,
                                        ),
                                  ),
                                );
                                _fetchOrders();
                              },
                              child: const Text('Theo dõi'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}