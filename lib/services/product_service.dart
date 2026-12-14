import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_service.dart';

class ApiClient {

  // 1. LẤY DANH SÁCH SẢN PHẨM
  static Future<List<dynamic>> fetchProducts() async {
    try {
      final response = await http.get(Uri.parse('${ApiService.baseUrl}/products'));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Không thể tải danh sách sản phẩm');
      }
    } catch (e) {
      print('Lỗi API fetchProducts: $e');
      return [];
    }
  }

  // 2. THÊM VÀO GIỎ HÀNG
  static Future<bool> addToCart(int userId, int productId, int quantity) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiService.baseUrl}/cart/add'),
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          "UserId": userId,
          "ProductId": productId,
          "Quantity": quantity,
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Lỗi API addToCart: $e');
      return false;
    }
  }

  // 3. TẠO ĐƠN HÀNG (CHECKOUT)
  static Future<bool> createOrder({
    required int userId,
    required double totalAmount,
    required String shippingAddress,
    required String phone,
    required List<Map<String, dynamic>> items,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiService.baseUrl}/orders'),
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          "UserId": userId,
          "TotalAmount": totalAmount,
          "ShippingAddress": shippingAddress,
          "Phone": phone,
          "Items": items, // Danh sách sản phẩm trong giỏ hàng đem đi thanh toán
        }),
      );
      return response.statusCode == 201;
    } catch (e) {
      print('Lỗi API createOrder: $e');
      return false;
    }
  }
}