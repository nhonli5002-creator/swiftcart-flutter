import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/app_models.dart';
import 'api_service.dart';

class CartService {
  static List<CartItem> cartItems = [];
  // Lưu map ánh xạ giữa "productId_selectedStorage" -> CartId trong SQL Server
  static Map<String, int> cartIdMap = {};

  static String get _cartBaseUrl => '${ApiService.baseUrl}/cart';

  static String _key(int productId, String storage) => '${productId}_$storage';

  // 1. Tải giỏ hàng từ Backend SQL Server
  static Future<void> fetchCartFromBackend(int userId) async {
    try {
      final response = await http.get(Uri.parse('$_cartBaseUrl/$userId'));
      if (response.statusCode == 200) {
        final List data = json.decode(utf8.decode(response.bodyBytes));
        final List<CartItem> loadedItems = [];
        final Map<String, int> loadedIds = {};

        for (final raw in data) {
          final map = raw as Map<String, dynamic>;
          final productId = (map['ProductId'] as num?)?.toInt() ?? 1;
          final storage = map['SelectedStorage']?.toString() ?? 'Mặc định';
          final cartId = (map['CartId'] as num?)?.toInt();

          if (cartId != null) {
            loadedIds[_key(productId, storage)] = cartId;
          }

          loadedItems.add(
            CartItem(
              product: Product(
                id: productId,
                name: map['Name']?.toString() ?? '',
                price: (map['Price'] as num?)?.toDouble() ?? 0.0,
                rating: (map['Rating'] as num?)?.toDouble() ?? 5.0,
                imageUrl: map['ImageUrl']?.toString() ?? '',
                description: map['Description']?.toString() ?? '',
                storageOptions: const [],
              ),
              quantity: (map['Quantity'] as num?)?.toInt() ?? 1,
              selectedStorage: storage,
            ),
          );
        }

        cartItems = loadedItems;
        cartIdMap = loadedIds;
      }
    } catch (_) {
      // Bỏ qua lỗi ngắt kết nối
    }
  }

  // 2. Thêm / Tăng giảm số lượng sản phẩm (delta có thể là +1 hoặc -1)
  static Future<void> addToCart({
    required Product product,
    int quantity = 1,
    String selectedStorage = 'Mặc định',
    int userId = 1,
  }) async {
    final index = cartItems.indexWhere(
          (item) =>
      item.product.id == product.id &&
          item.selectedStorage == selectedStorage,
    );

    if (index != -1) {
      final newQty = cartItems[index].quantity + quantity;
      if (newQty <= 0) {
        await removeItem(
          productId: product.id,
          selectedStorage: selectedStorage,
          userId: userId,
        );
        return;
      }
      cartItems[index].quantity = newQty;
    } else if (quantity > 0) {
      cartItems.add(
        CartItem(
          product: product,
          quantity: quantity,
          selectedStorage: selectedStorage,
        ),
      );
    }

    try {
      await http.post(
        Uri.parse('$_cartBaseUrl/add'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'UserId': userId,
          'ProductId': product.id,
          'Quantity': quantity,
          'SelectedStorage': selectedStorage,
        }),
      );
      await fetchCartFromBackend(userId);
    } catch (_) {
      // Bỏ qua lỗi kết nối ngầm
    }
  }

  // 3. Xóa hẳn 1 sản phẩm khỏi giỏ hàng
  static Future<void> removeItem({
    required int productId,
    required String selectedStorage,
    int userId = 1,
  }) async {
    cartItems.removeWhere(
          (item) =>
      item.product.id == productId &&
          item.selectedStorage == selectedStorage,
    );

    final cartId = cartIdMap[_key(productId, selectedStorage)];
    if (cartId != null) {
      try {
        await http.delete(Uri.parse('$_cartBaseUrl/$cartId'));
        cartIdMap.remove(_key(productId, selectedStorage));
      } catch (_) {
        // Bỏ qua lỗi xóa ngầm
      }
    }
  }

  // 4. Làm rỗng giỏ hàng sau khi đặt hàng thành công (đưa giỏ hàng về 0)
  static Future<void> clearCart({int userId = 1}) async {
    cartItems.clear();
    cartIdMap.clear();

    try {
      await http.delete(Uri.parse('$_cartBaseUrl/clear/$userId'));
    } catch (_) {
      // Bỏ qua lỗi nếu backend đã xóa giỏ trong POST /api/orders
    }
  }

  static double get subTotal =>
      cartItems.fold(0, (sum, item) => sum + item.totalPrice);

  static int get totalQuantity =>
      cartItems.fold(0, (sum, item) => sum + item.quantity);
}