import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_service.dart';

class ApiClient {
  // 1. LẤY DANH SÁCH SẢN PHẨM (GET) - Hỗ trợ lọc theo category / categoryId / q
  static Future<List<dynamic>> fetchProducts({
    String? category,
    int? categoryId,
    String? query,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (categoryId != null && categoryId > 0) {
        queryParams['categoryId'] = categoryId.toString();
      } else if (category != null &&
          category.trim().isNotEmpty &&
          category.trim() != 'Tất cả') {
        queryParams['category'] = category.trim();
      }
      if (query != null && query.trim().isNotEmpty) {
        queryParams['q'] = query.trim();
      }

      final url = Uri.parse('${ApiService.baseUrl}/products').replace(
        queryParameters: queryParams.isEmpty ? null : queryParams,
      );
      print('Đang gọi API: $url');
      final response = await http.get(url);
      print('Status code: ${response.statusCode}');

      if (response.statusCode == 200) {
        final decoded = json.decode(utf8.decode(response.bodyBytes));
        if (decoded is List) return decoded;
        if (decoded is Map && decoded['data'] is List) return decoded['data'];
      } else {
        print('Lỗi HTTP: ${response.body}');
      }
    } catch (e) {
      print('Lỗi gọi API sản phẩm: $e');
    }
    return [];
  }

  // 2. THÊM VÀO GIỎ HÀNG (POST)
  static Future<bool> addToCart(
      int userId,
      int productId,
      int quantity, {
        String selectedStorage = 'Mặc định',
      }) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiService.baseUrl}/cart/add'),
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          "UserId": userId,
          "ProductId": productId,
          "Quantity": quantity,
          "SelectedStorage": selectedStorage,
        }),
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print('Lỗi thêm giỏ hàng: $e');
      return false;
    }
  }

  // 3. TẠO ĐƠN HÀNG - CHECKOUT (POST)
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
          "Items": items,
        }),
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print('Lỗi tạo đơn hàng: $e');
      return false;
    }
  }

  // 4. LẤY DANH SÁCH GIỎ HÀNG CỦA USER (GET)
  static Future<List<dynamic>> fetchCart(int userId) async {
    try {
      final response =
      await http.get(Uri.parse('${ApiService.baseUrl}/cart/$userId'));
      if (response.statusCode == 200) {
        final decoded = json.decode(utf8.decode(response.bodyBytes));
        if (decoded is List) return decoded;
        if (decoded is Map && decoded['data'] is List) return decoded['data'];
      }
    } catch (e) {
      print('Lỗi lấy giỏ hàng: $e');
    }
    return [];
  }

  // 5. XÓA SẢN PHẨM KHỎI GIỎ HÀNG (DELETE)
  static Future<bool> removeFromCart(int cartId) async {
    try {
      final response =
      await http.delete(Uri.parse('${ApiService.baseUrl}/cart/$cartId'));
      return response.statusCode == 200;
    } catch (e) {
      print('Lỗi xóa giỏ hàng: $e');
      return false;
    }
  }
}