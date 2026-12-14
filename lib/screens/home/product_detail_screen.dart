import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../models/app_models.dart';
import '../../services/api_service.dart';
import '../../services/cart_service.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _selectedImageIndex = 0;
  int _selectedStorageIndex = 0;
  int _quantity = 1;
  bool _isFavorite = false;

  List<Product> _relatedProducts = [];
  bool _isLoadingRelated = true;
  bool _isInit = true;
  late Product _product;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isInit) {
      final args = ModalRoute.of(context)?.settings.arguments;
      _product = args is Product ? args : mockProducts[0];
      _isInit = false;
      _loadRelatedProducts();
    }
  }

  Future<void> _loadRelatedProducts() async {
    setState(() => _isLoadingRelated = true);
    try {
      final categoryId = _product.categoryId ?? 1;
      final uri = Uri.parse(
        '${ApiService.baseUrl}/products?categoryId=$categoryId',
      );
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final decoded = json.decode(utf8.decode(response.bodyBytes));
        final List rawList = decoded is List
            ? decoded
            : (decoded is Map && decoded['data'] is List
            ? decoded['data'] as List
            : []);

        final loaded = rawList
            .map((raw) {
          final map = raw as Map<String, dynamic>;
          return Product(
            id: (map['ProductId'] ?? map['id'] as num?)?.toInt() ?? 0,
            categoryId: (map['CategoryId'] as num?)?.toInt() ?? 1,
            name: (map['Name'] ?? map['name'] ?? '').toString(),
            price: ((map['Price'] ?? map['price'] ?? 0) as num).toDouble(),
            rating:
            ((map['Rating'] ?? map['rating'] ?? 5.0) as num).toDouble(),
            imageUrl:
            (map['ImageUrl'] ?? map['imageUrl'] ?? '').toString(),
            description:
            (map['Description'] ?? map['description'] ?? '').toString(),
            storageOptions: const [],
          );
        })
            .where((p) => p.id != _product.id) // Loại trừ sản phẩm đang xem
            .take(10)
            .toList();

        if (!mounted) return;
        setState(() {
          _relatedProducts = loaded;
          _isLoadingRelated = false;
        });
        return;
      }
    } catch (e) {
      print('Lỗi tải sản phẩm tương tự từ DB: $e');
    }

    if (!mounted) return;
    setState(() {
      _relatedProducts = [];
      _isLoadingRelated = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final product = _product;
    final List<String> productImages =
    product.images.isNotEmpty ? product.images : [product.imageUrl];

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // A. KHU VỰC ẢNH SẢN PHẨM
                    Stack(
                      children: [
                        Container(
                          height: 300,
                          width: double.infinity,
                          color: Colors.grey[50],
                          child: Center(
                            child: Hero(
                              tag: 'product_${product.id}',
                              child: Image.network(
                                productImages[_selectedImageIndex],
                                fit: BoxFit.contain,
                                height: 250,
                                errorBuilder: (_, __, ___) => Container(
                                  height: 250,
                                  width: 250,
                                  color: Colors.grey.shade200,
                                  child: const Icon(
                                    Icons.image_not_supported,
                                    size: 48,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 12,
                          left: 16,
                          child: CircleAvatar(
                            backgroundColor: Colors.white,
                            child: IconButton(
                              icon: const Icon(Icons.arrow_back,
                                  color: Colors.black87, size: 20),
                              onPressed: () => Navigator.pop(context),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 12,
                          right: 16,
                          child: CircleAvatar(
                            backgroundColor: Colors.white,
                            child: IconButton(
                              icon: Icon(
                                _isFavorite
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                color: _isFavorite
                                    ? Colors.redAccent
                                    : Colors.black87,
                                size: 20,
                              ),
                              onPressed: () =>
                                  setState(() => _isFavorite = !_isFavorite),
                            ),
                          ),
                        ),
                      ],
                    ),

                    // B. THÔNG TIN & GIÁ SẢN PHẨM
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16.0, vertical: 12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product.name,
                            style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.star,
                                  color: Colors.amber, size: 18),
                              Text(' ${product.rating}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13)),
                              const Text(' (128 đánh giá)  •  Đã bán 2.5k',
                                  style: TextStyle(
                                      color: Colors.grey, fontSize: 12)),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '\$${product.price.toStringAsFixed(2)}',
                            style: const TextStyle(
                                fontSize: 24,
                                color: Colors.deepOrange,
                                fontWeight: FontWeight.bold),
                          ),
                          const Divider(height: 28),

                          // C. PHÂN LOẠI SẢN PHẨM
                          if (product.storageOptions.isNotEmpty) ...[
                            const Text('Chọn phân loại',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 14)),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 10,
                              children: List.generate(
                                product.storageOptions.length,
                                    (index) => GestureDetector(
                                  onTap: () => setState(
                                          () => _selectedStorageIndex = index),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: _selectedStorageIndex == index
                                          ? Colors.blue[50]
                                          : Colors.white,
                                      border: Border.all(
                                        color: _selectedStorageIndex == index
                                            ? Colors.blueAccent
                                            : Colors.grey.shade300,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      product.storageOptions[index],
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: _selectedStorageIndex == index
                                            ? Colors.blueAccent
                                            : Colors.black87,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                          ],

                          // D. SỐ LƯỢNG MUA
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Số lượng',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14)),
                              Container(
                                decoration: BoxDecoration(
                                  border:
                                  Border.all(color: Colors.grey.shade300),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.remove, size: 16),
                                      onPressed: () {
                                        if (_quantity > 1) {
                                          setState(() => _quantity--);
                                        }
                                      },
                                    ),
                                    Text('$_quantity',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14)),
                                    IconButton(
                                      icon: const Icon(Icons.add, size: 16),
                                      onPressed: () =>
                                          setState(() => _quantity++),
                                    ),
                                  ],
                                ),
                              )
                            ],
                          ),
                          const Divider(height: 28),

                          // E. MÔ TẢ SẢN PHẨM
                          const Text('Mô tả sản phẩm',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 14)),
                          const SizedBox(height: 8),
                          Text(
                            product.description,
                            style: TextStyle(
                                color: Colors.grey[700],
                                height: 1.5,
                                fontSize: 13),
                          ),
                          const Divider(height: 32),

                          // F. SẢN PHẨM TƯƠNG TỰ GỢI Ý TỪ SQL SERVER
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Sản Phẩm Tương Tự',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                    color: Colors.black87),
                              ),
                              GestureDetector(
                                onTap: () =>
                                    Navigator.pushNamed(context, '/search'),
                                child: const Text(
                                  'Xem tất cả',
                                  style: TextStyle(
                                      color: Colors.blueAccent,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          SizedBox(
                            height: 215,
                            child: _isLoadingRelated
                                ? const Center(
                                child: CircularProgressIndicator())
                                : _relatedProducts.isEmpty
                                ? const Center(
                              child: Text(
                                'Chưa có sản phẩm tương tự trong danh mục này',
                                style: TextStyle(
                                    color: Colors.grey, fontSize: 13),
                              ),
                            )
                                : ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: _relatedProducts.length,
                              itemBuilder: (context, index) {
                                final item = _relatedProducts[index];
                                return GestureDetector(
                                  onTap: () {
                                    Navigator.pushReplacementNamed(
                                      context,
                                      '/product-detail',
                                      arguments: item,
                                    );
                                  },
                                  child: Container(
                                    width: 145,
                                    margin: const EdgeInsets.only(
                                        right: 12),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius:
                                      BorderRadius.circular(12),
                                      border: Border.all(
                                          color:
                                          Colors.grey.shade200),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black
                                              .withValues(
                                              alpha: 0.02),
                                          blurRadius: 6,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      children: [
                                        ClipRRect(
                                          borderRadius:
                                          const BorderRadius
                                              .vertical(
                                              top:
                                              Radius.circular(
                                                  12)),
                                          child: Image.network(
                                            item.imageUrl,
                                            height: 110,
                                            width: double.infinity,
                                            fit: BoxFit.cover,
                                            errorBuilder:
                                                (_, __, ___) =>
                                                Container(
                                                  height: 110,
                                                  width: double.infinity,
                                                  color: Colors
                                                      .grey.shade200,
                                                  child: const Icon(
                                                    Icons
                                                        .image_not_supported,
                                                    color: Colors.grey,
                                                  ),
                                                ),
                                          ),
                                        ),
                                        Expanded(
                                          child: Padding(
                                            padding:
                                            const EdgeInsets.all(
                                                8.0),
                                            child: Column(
                                              crossAxisAlignment:
                                              CrossAxisAlignment
                                                  .start,
                                              mainAxisAlignment:
                                              MainAxisAlignment
                                                  .spaceBetween,
                                              children: [
                                                Text(
                                                  item.name,
                                                  maxLines: 2,
                                                  overflow:
                                                  TextOverflow
                                                      .ellipsis,
                                                  style:
                                                  const TextStyle(
                                                    fontWeight:
                                                    FontWeight
                                                        .bold,
                                                    fontSize: 12,
                                                    height: 1.2,
                                                  ),
                                                ),
                                                Column(
                                                  crossAxisAlignment:
                                                  CrossAxisAlignment
                                                      .start,
                                                  children: [
                                                    Row(
                                                      children: [
                                                        const Icon(
                                                            Icons
                                                                .star,
                                                            size: 12,
                                                            color: Colors
                                                                .amber),
                                                        const SizedBox(
                                                            width: 2),
                                                        Text(
                                                          '${item.rating}',
                                                          style: const TextStyle(
                                                              fontSize:
                                                              10,
                                                              fontWeight:
                                                              FontWeight.bold),
                                                        ),
                                                      ],
                                                    ),
                                                    const SizedBox(
                                                        height: 2),
                                                    Text(
                                                      '\$${item.price.toStringAsFixed(2)}',
                                                      style:
                                                      const TextStyle(
                                                        color: Colors
                                                            .deepOrange,
                                                        fontWeight:
                                                        FontWeight
                                                            .bold,
                                                        fontSize: 13,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    )
                  ],
                ),
              ),
            ),

            // BOTTOM BAR THAO TÁC MUA HÀNG
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, -4)),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.deepOrange),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        icon: const Icon(Icons.shopping_cart_outlined,
                            color: Colors.deepOrange, size: 20),
                        label: const Text(
                          'Thêm vào giỏ',
                          style: TextStyle(
                              color: Colors.deepOrange,
                              fontWeight: FontWeight.bold,
                              fontSize: 14),
                        ),
                        onPressed: () async {
                          final selectedOption =
                          product.storageOptions.isNotEmpty
                              ? product
                              .storageOptions[_selectedStorageIndex]
                              : 'Mặc định';

                          await CartService.addToCart(
                            product: product,
                            quantity: _quantity,
                            selectedStorage: selectedOption,
                          );

                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text(
                                    'Đã thêm $_quantity x ${product.name} ($selectedOption) vào giỏ hàng!')),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepOrange,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () async {
                          final selectedOption =
                          product.storageOptions.isNotEmpty
                              ? product
                              .storageOptions[_selectedStorageIndex]
                              : 'Mặc định';

                          await CartService.addToCart(
                            product: product,
                            quantity: _quantity,
                            selectedStorage: selectedOption,
                          );

                          if (!context.mounted) return;
                          Navigator.pushNamed(context, '/cart-checkout');
                        },
                        child: const Text(
                          'Mua ngay',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}