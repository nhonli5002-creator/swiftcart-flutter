import '../models/app_models.dart';
import 'cart_service.dart';

class CartManager {
  // Đồng bộ danh sách giỏ hàng từ CartService
  static List<CartItem> get cartItems => CartService.cartItems;

  // Hàm thêm sản phẩm vào giỏ hàng
  static void addToCart(Product product, {int quantity = 1, String selectedStorage = 'Mặc định'}) {
    CartService.addToCart(
      product: product,
      quantity: quantity,
      selectedStorage: selectedStorage,
    );
  }

  // Tính tổng tiền
  static double get subTotal => CartService.subTotal;
}