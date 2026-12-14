import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:socket_io_client/socket_io_client.dart' as io;
import '../../services/api_service.dart';

class RealtimeTrackingScreen extends StatefulWidget {
  final int? orderId;

  const RealtimeTrackingScreen({super.key, this.orderId});

  @override
  State<RealtimeTrackingScreen> createState() => _RealtimeTrackingScreenState();
}

class _RealtimeTrackingScreenState extends State<RealtimeTrackingScreen> {
  static const int _currentUserId = 1;

  bool _isLoading = true;
  bool _isCancelling = false;
  bool _socketConnected = false;
  int? _activeOrderId;
  Map<String, dynamic>? _order;
  List<Map<String, dynamic>> _items = [];

  double? _driverLat;
  double? _driverLng;
  String? _lastLocationTime;
  io.Socket? _socket;

  @override
  void initState() {
    super.initState();
    _loadOrderData();
  }

  @override
  void dispose() {
    _disconnectSocket();
    super.dispose();
  }

  String _resolveSocketUrl() {
    final base = ApiService.baseUrl.trim();
    if (base.isEmpty) return 'http://192.168.1.15:5000';
    final uri = Uri.tryParse(base);
    if (uri != null && uri.hasScheme && uri.host.isNotEmpty) {
      return uri.hasPort
          ? '${uri.scheme}://${uri.host}:${uri.port}'
          : '${uri.scheme}://${uri.host}';
    }
    return base.replaceAll(RegExp(r'/api/?$'), '');
  }

  void _disconnectSocket() {
    if (_socket != null) {
      _socket!.clearListeners();
      _socket!.disconnect();
      _socket!.dispose();
      _socket = null;
    }
  }

  void _applyLocationPayload(dynamic rawData) {
    if (!mounted || rawData is! Map) return;
    final map = Map<String, dynamic>.from(rawData);

    final payloadOrderId = (map['orderId'] ?? map['OrderId'] as num?)?.toInt();
    if (_activeOrderId != null &&
        payloadOrderId != null &&
        payloadOrderId != _activeOrderId) {
      return;
    }

    final lat = (map['lat'] ??
        map['latitude'] ??
        map['Lat'] ??
        map['Latitude'] as num?)
        ?.toDouble();
    final lng = (map['lng'] ??
        map['longitude'] ??
        map['Lng'] ??
        map['Longitude'] as num?)
        ?.toDouble();

    setState(() {
      if (lat != null && lng != null) {
        _driverLat = lat;
        _driverLng = lng;
        _lastLocationTime = TimeOfDay.now().format(context);
      }
      final newStatus = (map['status'] ?? map['Status'])?.toString();
      if (newStatus != null && newStatus.isNotEmpty && _order != null) {
        _order = {
          ..._order!,
          'Status': newStatus,
        };
      }
    });
  }

  void _connectSocketForOrder(int orderId) {
    _disconnectSocket();

    final socketUrl = _resolveSocketUrl();
    final socket = io.io(
      socketUrl,
      io.OptionBuilder()
          .setTransports(['websocket', 'polling'])
          .enableAutoConnect()
          .enableReconnection()
          .build(),
    );

    socket.onConnect((_) {
      if (!mounted) return;
      setState(() => _socketConnected = true);
      socket.emit('join_order', {'orderId': orderId});
      socket.emit('joinOrder', orderId);
    });

    socket.onDisconnect((_) {
      if (!mounted) return;
      setState(() => _socketConnected = false);
    });

    socket.onConnectError((err) {
      debugPrint('Socket connect error: $err');
      if (!mounted) return;
      setState(() => _socketConnected = false);
    });

    for (final eventName in const [
      'driver_location',
      'location_update',
      'order_location',
      'gps_update',
    ]) {
      socket.on(eventName, _applyLocationPayload);
    }

    socket.on('order_status_updated', (data) {
      if (!mounted || data is! Map) return;
      final map = Map<String, dynamic>.from(data);
      final payloadOrderId = (map['orderId'] ?? map['OrderId'] as num?)?.toInt();
      if (payloadOrderId != null && payloadOrderId != orderId) return;
      final status = (map['status'] ?? map['Status'])?.toString();
      if (status != null && status.isNotEmpty && _order != null) {
        setState(() {
          _order = {..._order!, 'Status': status};
        });
      }
    });

    _socket = socket;
  }

  Future<void> _loadOrderData() async {
    setState(() => _isLoading = true);
    try {
      int? targetOrderId = widget.orderId;

      if (targetOrderId == null) {
        final listRes = await http.get(
          Uri.parse('${ApiService.baseUrl}/orders/$_currentUserId'),
        );
        if (listRes.statusCode == 200) {
          final List<dynamic> list = json.decode(utf8.decode(listRes.bodyBytes));
          if (list.isNotEmpty) {
            targetOrderId =
                ((list.first as Map<String, dynamic>)['OrderId'] as num?)
                    ?.toInt();
          }
        }
      }

      if (targetOrderId != null) {
        final detailRes = await http.get(
          Uri.parse('${ApiService.baseUrl}/orders/detail/$targetOrderId'),
        );
        if (detailRes.statusCode == 200) {
          final decoded = json.decode(utf8.decode(detailRes.bodyBytes))
          as Map<String, dynamic>;
          final rawItems = (decoded['items'] as List<dynamic>?) ?? const [];
          final orderMap = decoded['order'] as Map<String, dynamic>?;

          final initLat = (orderMap?['DriverLat'] ??
              orderMap?['Lat'] ??
              orderMap?['Latitude'] as num?)
              ?.toDouble();
          final initLng = (orderMap?['DriverLng'] ??
              orderMap?['Lng'] ??
              orderMap?['Longitude'] as num?)
              ?.toDouble();

          if (!mounted) return;
          setState(() {
            _activeOrderId = targetOrderId;
            _order = orderMap;
            _items = rawItems.cast<Map<String, dynamic>>();
            if (initLat != null && initLng != null) {
              _driverLat = initLat;
              _driverLng = initLng;
            }
            _isLoading = false;
          });

          _connectSocketForOrder(targetOrderId);
          return;
        }
      }
    } catch (_) {}

    if (!mounted) return;
    setState(() => _isLoading = false);
  }

  Future<void> _cancelOrder({required bool hardDelete}) async {
    final orderId =
        (_order?['OrderId'] as num?)?.toInt() ?? _activeOrderId ?? widget.orderId;
    if (orderId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không tìm thấy mã đơn hàng để hủy.')),
      );
      return;
    }

    setState(() => _isCancelling = true);
    try {
      final response = hardDelete
          ? await http.delete(Uri.parse('${ApiService.baseUrl}/orders/$orderId'))
          : await http.put(
        Uri.parse('${ApiService.baseUrl}/orders/$orderId/cancel'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'CancelReason': 'Khách hàng hủy đơn trên ứng dụng',
        }),
      );

      if (!mounted) return;
      setState(() => _isCancelling = false);

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              hardDelete
                  ? 'Đã xóa đơn hàng #$orderId khỏi hệ thống.'
                  : 'Đã hủy đơn hàng #$orderId.',
            ),
          ),
        );
        await _loadOrderData();
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isCancelling = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi hủy đơn: $e')),
      );
    }
  }

  void _showCancelOptionsDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận hủy đơn hàng'),
        content: const Text(
          'Bạn muốn đánh dấu hủy đơn (giữ lịch sử) hay xóa hẳn đơn khỏi cơ sở dữ liệu?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Đóng'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _cancelOrder(hardDelete: false);
            },
            child: const Text('Hủy đơn'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              _cancelOrder(hardDelete: true);
            },
            child: const Text('Xóa hẳn khỏi DB'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final orderCode = _order?['OrderCode']?.toString() ?? 'Chưa có đơn';
    final status = _order?['Status']?.toString() ?? 'unknown';
    final receiverName = _order?['ReceiverName']?.toString() ?? 'Phan Minh Nhơn';
    final receiverPhone = _order?['ReceiverPhone']?.toString() ?? '';
    final shippingAddress = _order?['ShippingAddress']?.toString() ?? '';
    final grandTotal = (_order?['GrandTotal'] as num?)?.toDouble() ?? 0.0;

    final hasGps = _driverLat != null && _driverLng != null;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Theo dõi đơn hàng',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (_order != null)
            TextButton(
              onPressed: _isCancelling ? null : _showCancelOptionsDialog,
              child: const Text(
                'Hủy đơn',
                style: TextStyle(
                  color: Colors.redAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _order == null
          ? Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Hiện không có đơn hàng nào đang theo dõi.',
              style: TextStyle(fontSize: 15, color: Colors.black54),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () =>
                  Navigator.pushReplacementNamed(context, '/home'),
              child: const Text('Quay về trang chủ'),
            ),
          ],
        ),
      )
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 26,
                    backgroundColor: Colors.deepOrange,
                    child: Icon(
                      Icons.navigation,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Bản đồ định vị GPS thời gian thực',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Mã đơn: $orderCode • Trạng thái: $status',
                    style: const TextStyle(color: Colors.black54),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.circle,
                        size: 10,
                        color: _socketConnected
                            ? Colors.green
                            : Colors.redAccent,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _socketConnected
                            ? 'Socket.IO đã kết nối'
                            : 'Đang kết nối Socket.IO...',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _socketConnected
                              ? Colors.green.shade800
                              : Colors.redAccent,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    hasGps
                        ? 'Tọa độ tài xế: ${_driverLat!.toStringAsFixed(6)}, ${_driverLng!.toStringAsFixed(6)}${_lastLocationTime != null ? ' ($_lastLocationTime)' : ''}'
                        : 'Đang chờ tài xế phát tọa độ GPS...',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Người nhận: $receiverName ($receiverPhone)',
                    style:
                    const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text('Địa chỉ: $shippingAddress'),
                  const SizedBox(height: 6),
                  Text(
                    'Tổng thanh toán: \$${grandTotal.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.deepOrange,
                    ),
                  ),
                  const Divider(height: 18),
                  const Text(
                    'Sản phẩm trong đơn:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  ..._items.map(
                        (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '${item['Name'] ?? 'Sản phẩm #${item['ProductId']}'} (${item['SelectedStorage'] ?? 'Mặc định'}) x${item['Quantity']}',
                            ),
                          ),
                          Text(
                            '\$${(((item['UnitPrice'] as num?)?.toDouble() ?? 0.0) * ((item['Quantity'] as num?)?.toInt() ?? 1)).toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.redAccent,
                      side: const BorderSide(color: Colors.redAccent),
                      padding:
                      const EdgeInsets.symmetric(vertical: 13),
                    ),
                    onPressed:
                    _isCancelling ? null : _showCancelOptionsDialog,
                    child: const Text('Hủy đơn hàng'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding:
                      const EdgeInsets.symmetric(vertical: 13),
                    ),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Đang kết nối tới tài xế giao hàng...',
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.phone, size: 18),
                    label: const Text('Liên hệ Shipper'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
