import 'dart:convert';
import 'package:flutter/material.dart';
import '../../models/app_models.dart';
import '../../services/api_client.dart';
import '../../services/cart_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedCategoryIndex = 0;
  int _currentBottomIndex = 0;
  final int _currentUserId = 1;

  late Future<List<dynamic>> _apiProductsFuture;

  final List<Map<String, dynamic>> _categories = [
  {'icon': Icons.phone_iphone, 'label': 'Điện thoại'},
  {'icon': Icons.checkroom, 'label': 'Thời trang'},
  {'icon': Icons.face, 'label': 'Làm đẹp'},
  {'icon': Icons.kitchen, 'label': 'Gia dụng'},
  {'icon': Icons.sports_esports, 'label': 'Giải trí'},
  ];

  @override
  void initState() {
    super.initState();
    _apiProductsFuture = ApiClient.fetchProducts();
  }

  List<String> _parseStorageOptions(dynamic rawStorage) {
    if (rawStorage is List) {
      final list = rawStorage
          .map((e) => e.toString())
          .where((e) => e.isNotEmpty)
          .toList();
      return list.isNotEmpty ? list : const ['Mặc định'];
    }
    if (rawStorage is String && rawStorage.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(rawStorage);
        if (decoded is List) {
          final list = decoded
              .map((e) => e.toString())
              .where((e) => e.isNotEmpty)
              .toList();
          return list.isNotEmpty ? list : const ['Mặc định'];
        }
      } catch (_) {}
    }
    return const ['Mặc định'];
  }

  List<Product> _mapApiToProducts(List<dynamic> rawList) {
    return rawList.map((item) {
      final map = item as Map<String, dynamic>;
      final priceVal = map['Price'];
      final double parsedPrice = priceVal is num
          ? priceVal.toDouble()
          : double.tryParse(priceVal?.toString() ?? '') ?? 0.0;

      final ratingVal = map['Rating'];
      final double parsedRating = ratingVal is num
          ? ratingVal.toDouble()
          : double.tryParse(ratingVal?.toString() ?? '') ?? 4.8;

      final int idVal = (map['ProductId'] as num?)?.toInt() ?? 1;
      final int categoryIdVal =
          (map['CategoryId'] as num?)?.toInt() ?? 1;

      return Product(
        id: idVal,
        categoryId: categoryIdVal,
        name: map['Name']?.toString() ?? map['name']?.toString() ?? 'Sản phẩm',
        description: map['Description']?.toString() ??
            'Sản phẩm chính hãng chất lượng cao',
        price: parsedPrice,
        imageUrl: map['ImageUrl']?.toString() ??
            map['imageUrl']?.toString() ??
            '',
        rating: parsedRating,
        storageOptions: _parseStorageOptions(map['StorageOptions']),
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF121214) : Colors.grey[50]!;
    final cardColor = isDark ? const Color(0xFF1E1E22) : Colors.white;
    final borderColor = isDark ? Colors.white12 : Colors.grey.shade200;
    final textColor = Theme.of(context).colorScheme.onSurface;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),

              // 1. TOP HEADER
              Row(
                children: [
                  const CircleAvatar(
                    radius: 22,
                    backgroundImage:
                    NetworkImage('https://i.pravatar.cc/150?img=5'),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Text('Giao đến',
                              style:
                              TextStyle(color: Colors.grey, fontSize: 11)),
                          Icon(Icons.keyboard_arrow_down,
                              size: 14, color: Colors.grey),
                        ],
                      ),
                      Text(
                        'Phan Minh Nhơn',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: textColor),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Stack(
                    children: [
                      IconButton(
                        icon: Icon(Icons.notifications_none_outlined,
                            size: 26, color: textColor),
                        onPressed: () =>
                            Navigator.pushNamed(context, '/notifications'),
                      ),
                      Positioned(
                        right: 8,
                        top: 8,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                              color: Colors.redAccent, shape: BoxShape.circle),
                          child: const Text('2',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold)),
                        ),
                      )
                    ],
                  )
                ],
              ),
              const SizedBox(height: 16),

              // 2. THANH TÌM KIẾM
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.pushNamed(context, '/search'),
                      child: Container(
                        height: 46,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: borderColor),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.search, color: Colors.grey, size: 20),
                            SizedBox(width: 8),
                            Text('Tìm sản phẩm, thương hiệu...',
                                style:
                                TextStyle(fontSize: 12, color: Colors.grey)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    height: 46,
                    width: 46,
                    decoration: BoxDecoration(
                      color: Colors.blueAccent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.tune,
                          color: Colors.white, size: 20),
                      onPressed: () => Navigator.pushNamed(context, '/search'),
                    ),
                  )
                ],
              ),
              const SizedBox(height: 20),

              // 3. BANNER KHUYẾN MÃI
              GestureDetector(
                onTap: () => Navigator.pushNamed(context, '/promotion'),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF2563EB), Color(0xFF3B82F6)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blueAccent.withValues(alpha: 0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      )
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text('SIÊU GIẢM GIÁ',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold)),
                            ),
                            const SizedBox(height: 8),
                            const Text('Ưu Đãi Đến 50%',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold)),
                            const SizedBox(height: 4),
                            const Text('Áp dụng cho công nghệ & thời trang',
                                style: TextStyle(
                                    color: Colors.white70, fontSize: 11)),
                          ],
                        ),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.blueAccent,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                        ),
                        onPressed: () =>
                            Navigator.pushNamed(context, '/promotion'),
                        child: const Text('Mua Ngay',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 12)),
                      )
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // 4. DANH MỤC SẢN PHẨM
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Danh Mục',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: textColor)),
                  GestureDetector(
                    onTap: () => Navigator.pushNamed(context, '/search'),
                    child: const Text('Xem tất cả',
                        style: TextStyle(
                            color: Colors.blueAccent,
                            fontSize: 12,
                            fontWeight: FontWeight.bold)),
                  )
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 85,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  itemBuilder: (context, index) {
                    final cat = _categories[index];
                    final isSelected = _selectedCategoryIndex == index;
                    final iconData = cat['icon'] as IconData;
                    final labelText = cat['label'] as String;

                    return GestureDetector(
                      onTap: () {
                        setState(() => _selectedCategoryIndex = index);
                        Navigator.pushNamed(context, '/search',
                            arguments: labelText);
                      },
                      child: Padding(
                        padding: const EdgeInsets.only(right: 18.0),
                        child: Column(
                          children: [
                            Container(
                              width: 54,
                              height: 54,
                              decoration: BoxDecoration(
                                color:
                                isSelected ? Colors.blueAccent : cardColor,
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: isSelected
                                        ? Colors.blueAccent
                                        : borderColor),
                              ),
                              child: Icon(iconData,
                                  color:
                                  isSelected ? Colors.white : Colors.grey[600],
                                  size: 24),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              labelText,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: isSelected
                                    ? Colors.blueAccent
                                    : Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),

              // 5. GRID SẢN PHẨM NỔI BẬT (TÍCH HỢP API + FALLBACK MOCK)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Sản Phẩm Nổi Bật',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: textColor)),
                  GestureDetector(
                    onTap: () => Navigator.pushNamed(context, '/search'),
                    child: const Text('Xem thêm',
                        style: TextStyle(
                            color: Colors.blueAccent,
                            fontSize: 12,
                            fontWeight: FontWeight.bold)),
                  )
                ],
              ),
              const SizedBox(height: 12),

              FutureBuilder<List<dynamic>>(
                future: _apiProductsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 32),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  final List<Product> products =
                  (snapshot.hasData && snapshot.data!.isNotEmpty)
                      ? _mapApiToProducts(snapshot.data!)
                      : mockProducts;

                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.68,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      final product = products[index];
                      return GestureDetector(
                        onTap: () => Navigator.pushNamed(
                            context, '/product-detail',
                            arguments: product),
                        child: Container(
                          decoration: BoxDecoration(
                            color: cardColor,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: borderColor),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.03),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              )
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(14)),
                                    child: Image.network(
                                      product.imageUrl,
                                      height: 125,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Container(
                                        height: 125,
                                        color: isDark
                                            ? Colors.white10
                                            : Colors.grey.shade100,
                                        child: const Center(
                                            child: Icon(
                                                Icons.image_not_supported,
                                                color: Colors.grey)),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    right: 8,
                                    top: 8,
                                    child: Container(
                                      padding: const EdgeInsets.all(5),
                                      decoration: BoxDecoration(
                                        color:
                                        cardColor.withValues(alpha: 0.85),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(Icons.favorite_border,
                                          size: 16, color: Colors.grey),
                                    ),
                                  )
                                ],
                              ),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.all(10.0),
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            product.name,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 13,
                                                height: 1.2,
                                                color: textColor),
                                          ),
                                          const SizedBox(height: 4),
                                          Row(
                                            children: [
                                              const Icon(Icons.star,
                                                  size: 14, color: Colors.amber),
                                              const SizedBox(width: 2),
                                              Text('${product.rating}',
                                                  style: const TextStyle(
                                                      fontSize: 11,
                                                      fontWeight:
                                                      FontWeight.bold)),
                                            ],
                                          ),
                                        ],
                                      ),
                                      Row(
                                        mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            '\$${product.price.toStringAsFixed(2)}',
                                            style: const TextStyle(
                                                color: Colors.deepOrange,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 15),
                                          ),
                                          GestureDetector(
                                            onTap: () async {
                                              final selectedStorage = product
                                                  .storageOptions.isNotEmpty
                                                  ? product.storageOptions[0]
                                                  : 'Mặc định';
                                              await CartService.addToCart(
                                                product: product,
                                                quantity: 1,
                                                selectedStorage: selectedStorage,
                                                userId: _currentUserId,
                                              );

                                              if (!context.mounted) return;
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(
                                                SnackBar(
                                                    content: Text(
                                                        'Đã thêm ${product.name} vào giỏ hàng!')),
                                              );
                                            },
                                            child: Container(
                                              padding: const EdgeInsets.all(6),
                                              decoration: BoxDecoration(
                                                color: Colors.deepOrange,
                                                borderRadius:
                                                BorderRadius.circular(8),
                                              ),
                                              child: const Icon(Icons.add,
                                                  color: Colors.white,
                                                  size: 16),
                                            ),
                                          )
                                        ],
                                      )
                                    ],
                                  ),
                                ),
                              )
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentBottomIndex,
        type: BottomNavigationBarType.fixed,
        backgroundColor: cardColor,
        selectedItemColor: Colors.blueAccent,
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          setState(() => _currentBottomIndex = index);
          if (index == 1) Navigator.pushNamed(context, '/search');
          if (index == 2) Navigator.pushNamed(context, '/cart-checkout');
          if (index == 3) Navigator.pushNamed(context, '/account');
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Trang chủ'),
          BottomNavigationBarItem(
              icon: Icon(Icons.explore_outlined), label: 'Khám phá'),
          BottomNavigationBarItem(
              icon: Icon(Icons.shopping_cart_outlined), label: 'Giỏ hàng'),
          BottomNavigationBarItem(
              icon: Icon(Icons.person_outline), label: 'Tài khoản'),
        ],
      ),
    );
  }
}