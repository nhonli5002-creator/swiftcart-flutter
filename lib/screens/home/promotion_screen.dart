import 'package:flutter/material.dart';
import '../../models/app_models.dart';
import '../../services/api_client.dart';
import '../../services/cart_service.dart';

class PromotionScreen extends StatefulWidget {
  const PromotionScreen({super.key});

  @override
  State<PromotionScreen> createState() => _PromotionScreenState();
}

class _PromotionScreenState extends State<PromotionScreen> {
  List<Product> _promoProducts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPromoProducts();
  }

  Future<void> _loadPromoProducts() async {
    setState(() => _isLoading = true);
    final rawList = await ApiClient.fetchProducts();

    final loaded = rawList
        .map((raw) {
      final map = raw as Map<String, dynamic>;
      final price = (map['Price'] as num?)?.toDouble() ?? 0.0;
      final originalPrice = (map['OriginalPrice'] as num?)?.toDouble();
      final discountPercent =
          (map['DiscountPercent'] as num?)?.toInt() ?? 0;

      final rawStorage = map['StorageOptions'];
      final storageList = rawStorage is List
          ? rawStorage.map((e) => e.toString()).toList()
          : const <String>[];

      return Product(
        id: (map['ProductId'] ?? map['id'] as num?)?.toInt() ?? 0,
        categoryId: (map['CategoryId'] as num?)?.toInt() ?? 1,
        name: (map['Name'] ?? map['name'] ?? '').toString(),
        price: price,
        originalPrice: originalPrice,
        discountPercent: discountPercent,
        rating:
        ((map['Rating'] ?? map['rating'] ?? 5.0) as num).toDouble(),
        imageUrl: (map['ImageUrl'] ?? map['imageUrl'] ?? '').toString(),
        description:
        (map['Description'] ?? map['description'] ?? '').toString(),
        storageOptions: storageList,
      );
    })
        .where(
          (p) =>
      p.discountPercent > 0 ||
          (p.originalPrice != null && p.originalPrice! > p.price),
    )
        .toList();

    if (!mounted) return;
    setState(() {
      _promoProducts = loaded;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Chương Trình Khuyến Mãi',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 1. BANNER LỚN ĐẦU TRANG KHUYẾN MÃI
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.amber,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'HOT DEAL 2026',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'SIÊU GIẢM GIÁ ĐẾN 50%',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Áp dụng cho toàn bộ thiết bị công nghệ & thời trang cao cấp. Số lượng có hạn!',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),

            // 2. DANH SÁCH SẢN PHẨM KHUYẾN MÃI
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Sản Phẩm Đang Giảm Giá',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (_isLoading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 32),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (_promoProducts.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 32),
                      child: Center(
                        child: Text(
                          'Chưa có sản phẩm khuyến mãi trong cơ sở dữ liệu',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _promoProducts.length,
                      itemBuilder: (context, index) {
                        final product = _promoProducts[index];
                        final oldPrice =
                            product.originalPrice ?? product.price;
                        final badgePercent = product.discountPercent > 0
                            ? product.discountPercent
                            : (oldPrice > product.price
                            ? (((oldPrice - product.price) / oldPrice) *
                            100)
                            .round()
                            : 0);

                        return GestureDetector(
                          onTap: () => Navigator.pushNamed(
                            context,
                            '/product-detail',
                            arguments: product,
                          ),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade200),
                            ),
                            child: Row(
                              children: [
                                // Ảnh sản phẩm kèm Badge % Giảm
                                Stack(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Image.network(
                                        product.imageUrl,
                                        width: 80,
                                        height: 80,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) =>
                                            Container(
                                              width: 80,
                                              height: 80,
                                              color: Colors.grey.shade200,
                                              child: const Icon(
                                                Icons.image_not_supported,
                                                color: Colors.grey,
                                              ),
                                            ),
                                      ),
                                    ),
                                    if (badgePercent > 0)
                                      Positioned(
                                        top: 0,
                                        left: 0,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 2,
                                          ),
                                          decoration: const BoxDecoration(
                                            color: Colors.redAccent,
                                            borderRadius: BorderRadius.only(
                                              topLeft: Radius.circular(8),
                                              bottomRight: Radius.circular(8),
                                            ),
                                          ),
                                          child: Text(
                                            '-$badgePercent%',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(width: 12),

                                // Thông tin chi tiết & Giá ưu đãi
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        product.name,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Row(
                                        children: [
                                          Text(
                                            '\$${product.price.toStringAsFixed(2)}',
                                            style: const TextStyle(
                                              color: Colors.deepOrange,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 15,
                                            ),
                                          ),
                                          if (oldPrice > product.price) ...[
                                            const SizedBox(width: 8),
                                            Text(
                                              '\$${oldPrice.toStringAsFixed(2)}',
                                              style: const TextStyle(
                                                color: Colors.grey,
                                                fontSize: 12,
                                                decoration:
                                                TextDecoration.lineThrough,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ],
                                  ),
                                ),

                                // Nút Thêm vào giỏ hàng
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.deepOrange,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  onPressed: () async {
                                    final selectedStorage =
                                    product.storageOptions.isNotEmpty
                                        ? product.storageOptions[0]
                                        : 'Mặc định';
                                    await CartService.addToCart(
                                      product: product,
                                      quantity: 1,
                                      selectedStorage: selectedStorage,
                                    );
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Đã thêm ${product.name} vào giỏ!',
                                        ),
                                      ),
                                    );
                                  },
                                  child: const Text(
                                    'Lấy Ưu Đãi',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}