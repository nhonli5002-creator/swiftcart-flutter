class Product {
  final int id;
  final int? categoryId;
  final String name;
  final String description;
  final double price;
  final double? originalPrice;
  final int discountPercent;
  final double rating;
  final String imageUrl;
  final List<String> images;
  final List<String> storageOptions;

  Product({
    required this.id,
    this.categoryId,
    required this.name,
    required this.description,
    required this.price,
    this.originalPrice,
    this.discountPercent = 0,
    required this.rating,
    required this.imageUrl,
    this.images = const [],
    this.storageOptions = const [],
  });
}

class User {
  final int id;
  final String fullName;
  final String email;
  final String phone;
  final String role;
  final String avatarUrl;

  User({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.role,
    this.avatarUrl = '',
  });
}

class CartItem {
  final Product product;
  int quantity;
  final String selectedStorage;

  CartItem({
    required this.product,
    this.quantity = 1,
    this.selectedStorage = '',
  });

  double get totalPrice => product.price * quantity;
}

// MOCK DATA TIẾNG VIỆT
final List<Product> mockProducts = [
  Product(
    id: 1,
    name: 'iPhone 15 Pro Max (256GB)',
    description:
        'Trải nghiệm sức mạnh của chip A17 Pro, khung vỏ Titanium siêu bền nhẹ và hệ thống camera chuyên nghiệp đỉnh cao.',
    price: 1199.00,
    rating: 4.9,
    imageUrl:
        'https://images.unsplash.com/photo-1695048133142-1a20484d2569?w=500',
    images: [
      'https://images.unsplash.com/photo-1695048133142-1a20484d2569?w=500',
      'https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?w=500',
      'https://images.unsplash.com/photo-1592750475338-74b7b21085ab?w=500',
    ],
    storageOptions: ['128GB', '256GB', '512GB', '1TB'],
  ),
  Product(
    id: 2,
    name: 'Áo Khoác Dạ Len Ca-pô',
    description:
        'Áo khoác dạ nữ cao cấp dáng dài, chất liệu dạ len ấm áp phong cách thời trang Châu Âu hiện đại.',
    price: 89.00,
    rating: 4.7,
    imageUrl:
        'https://images.unsplash.com/photo-1539533018447-63fcce2678e3?w=500',
    images: [
      'https://images.unsplash.com/photo-1539533018447-63fcce2678e3?w=500',
    ],
    storageOptions: ['Size S', 'Size M', 'Size L', 'Size XL'],
  ),
  Product(
    id: 3,
    name: 'Serum Dưỡng Ẩm Chuyên Sâu',
    description:
        'Serum dưỡng ẩm Hyaluronic Acid giúp làn da căng bóng, mịn màng và phục hồi hư tổn hiệu quả.',
    price: 45.00,
    rating: 4.8,
    imageUrl:
        'https://images.unsplash.com/photo-1620916566398-39f1143ab7be?w=500',
    images: [
      'https://images.unsplash.com/photo-1620916566398-39f1143ab7be?w=500',
    ],
    storageOptions: ['30ml', '50ml', '100ml'],
  ),
  Product(
    id: 4,
    name: 'Nồi Chiên Không Dầu Thông Minh XL',
    description:
        'Nồi chiên không dầu kết nối Wi-Fi, dung tích 5.5L giúp chiên nướng thực phẩm lành mạnh không dầu mỡ.',
    price: 129.00,
    rating: 4.6,
    imageUrl:
        'https://images.unsplash.com/photo-1585515320310-259814833e62?w=500',
    images: [
      'https://images.unsplash.com/photo-1585515320310-259814833e62?w=500',
    ],
    storageOptions: ['Tiêu chuẩn 5.5L', 'Bản Pro 7.0L'],
  ),
];

final User currentUserMock = User(
  id: 1,
  fullName: 'Minh Nhơn',
  email: 'nhon.phan@example.com',
  phone: '0987654321',
  role: 'customer',
  avatarUrl: 'https://i.pravatar.cc/150?img=5',
);