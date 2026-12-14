import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../models/app_models.dart';
import '../../services/api_service.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();

  List<_ScoredProduct> _productsFromDb = [];
  bool _isLoading = true;
  String _searchQuery = '';
  int _selectedCategoryIndex = 0; // 0: Tất cả
  String _sortBy = 'default';
  bool _isInit = true;
  Timer? _debounceTimer;

  final List<String> _categories = [
    'Tất cả',
    'Điện thoại',
    'Thời trang',
    'Làm đẹp',
    'Gia dụng',
    'Giải trí',
    'Thể thao',
  ];

  final List<String> _recentSearches = [
    'iPhone 15 Pro Max',
    'Áo khoác dạ',
    'Nồi chiên không dầu',
    'Serum dưỡng ẩm',
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isInit) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args != null && args is String) {
        final categoryIdx = _categories.indexOf(args);
        if (categoryIdx != -1) {
          _selectedCategoryIndex = categoryIdx;
        } else {
          _searchQuery = args;
          _searchController.text = args;
        }
      }
      _isInit = false;
      _fetchProductsFromDb();
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    setState(() => _searchQuery = value);
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 280), () {
      _fetchProductsFromDb(recordHistory: false);
    });
  }

  void _addToRecentSearches(String keyword) {
    final cleaned = keyword.trim();
    if (cleaned.isEmpty) return;
    setState(() {
      _recentSearches.removeWhere(
            (item) => item.toLowerCase() == cleaned.toLowerCase(),
      );
      _recentSearches.insert(0, cleaned);
      if (_recentSearches.length > 8) {
        _recentSearches.removeRange(8, _recentSearches.length);
      }
    });
  }

  Future<void> _fetchProductsFromDb({bool recordHistory = false}) async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    final trimmedQuery = _searchQuery.trim();
    if (recordHistory && trimmedQuery.isNotEmpty) {
      _addToRecentSearches(trimmedQuery);
    }

    final selectedCategory = _categories[_selectedCategoryIndex];
    final hasCategory = _selectedCategoryIndex != 0;

    try {
      final Uri uri;
      if (trimmedQuery.isNotEmpty && !hasCategory) {
        uri = Uri.parse('${ApiService.baseUrl}/products/search').replace(
          queryParameters: {'q': trimmedQuery},
        );
      } else {
        final queryParams = <String, String>{};
        if (hasCategory) {
          queryParams['category'] = selectedCategory;
        }
        if (trimmedQuery.isNotEmpty) {
          queryParams['q'] = trimmedQuery;
        }
        uri = Uri.parse('${ApiService.baseUrl}/products').replace(
          queryParameters: queryParams.isEmpty ? null : queryParams,
        );
      }

      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final decoded = json.decode(utf8.decode(response.bodyBytes));
        final List rawList = decoded is List
            ? decoded
            : (decoded is Map && decoded['data'] is List
            ? decoded['data'] as List
            : []);

        final loaded = rawList.map((item) {
          final map = item as Map<String, dynamic>;
          final rawStorage = map['StorageOptions'];
          final storageList = rawStorage is List
              ? rawStorage.map((e) => e.toString()).toList()
              : const <String>[];

          final product = Product(
            id: (map['ProductId'] ?? map['id'] as num?)?.toInt() ?? 0,
            name: (map['Name'] ?? map['name'] ?? '').toString(),
            price: ((map['Price'] ?? map['price'] ?? 0) as num).toDouble(),
            rating: ((map['Rating'] ?? map['rating'] ?? 5.0) as num).toDouble(),
            imageUrl: (map['ImageUrl'] ?? map['imageUrl'] ?? '').toString(),
            description:
            (map['Description'] ?? map['description'] ?? '').toString(),
            storageOptions: storageList,
          );

          final score =
          ((map['RelevanceScore'] ?? map['relevanceScore'] ?? 0) as num)
              .toDouble();

          return _ScoredProduct(product: product, relevanceScore: score);
        }).toList();

        if (!mounted) return;
        setState(() {
          _productsFromDb = loaded;
          _isLoading = false;
        });
        return;
      }
    } catch (e) {
      debugPrint('Lỗi tải sản phẩm từ DB: $e');
    }

    if (!mounted) return;
    setState(() {
      _productsFromDb = [];
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final filteredItems = List<_ScoredProduct>.from(_productsFromDb);

    if (_sortBy == 'price_asc') {
      filteredItems.sort((a, b) => a.product.price.compareTo(b.product.price));
    } else if (_sortBy == 'price_desc') {
      filteredItems.sort((a, b) => b.product.price.compareTo(a.product.price));
    } else if (_sortBy == 'rating') {
      filteredItems.sort((a, b) => b.product.rating.compareTo(a.product.rating));
    } else if (_searchQuery.trim().isNotEmpty) {
      filteredItems.sort((a, b) => b.relevanceScore.compareTo(a.relevanceScore));
    }

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Container(
          height: 42,
          margin: const EdgeInsets.only(right: 16),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(10),
          ),
          child: TextField(
            controller: _searchController,
            autofocus: true,
            onChanged: _onSearchChanged,
            onSubmitted: (_) => _fetchProductsFromDb(recordHistory: true),
            decoration: InputDecoration(
              hintText: 'Tìm kiếm sản phẩm...',
              hintStyle: const TextStyle(fontSize: 13, color: Colors.grey),
              prefixIcon: const Icon(Icons.search, color: Colors.grey, size: 20),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                icon: const Icon(Icons.clear, color: Colors.grey, size: 18),
                onPressed: () {
                  _searchController.clear();
                  setState(() => _searchQuery = '');
                  _fetchProductsFromDb(recordHistory: false);
                },
              )
                  : null,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
            ),
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // BANNER LỌC DANH MỤC CHIPS
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: SizedBox(
              height: 38,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _categories.length,
                itemBuilder: (context, index) {
                  final isSelected = _selectedCategoryIndex == index;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ChoiceChip(
                      label: Text(_categories[index]),
                      selected: isSelected,
                      selectedColor: Colors.blueAccent,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : Colors.black87,
                        fontSize: 12,
                        fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                      onSelected: (val) {
                        setState(() => _selectedCategoryIndex = index);
                        _fetchProductsFromDb(recordHistory: false);
                      },
                    ),
                  );
                },
              ),
            ),
          ),

          // LỊCH SỬ TÌM KIẾM GẦN ĐÂY
          if (_searchQuery.isEmpty) ...[
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Tìm kiếm gần đây',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      GestureDetector(
                        onTap: () => setState(() => _recentSearches.clear()),
                        child: const Text(
                          'Xóa tất cả',
                          style: TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _recentSearches.map((itemKeyword) {
                      return ActionChip(
                        avatar: const Icon(Icons.history,
                            size: 14, color: Colors.grey),
                        label: Text(itemKeyword,
                            style: const TextStyle(fontSize: 12)),
                        backgroundColor: Colors.white,
                        side: BorderSide(color: Colors.grey.shade300),
                        onPressed: () {
                          _searchController.text = itemKeyword;
                          setState(() => _searchQuery = itemKeyword);
                          _fetchProductsFromDb(recordHistory: true);
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ],

          // BỘ LỌC SẮP XẾP KẾT QUẢ
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: Colors.grey[100],
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Tìm thấy ${filteredItems.length} sản phẩm',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                DropdownButton<String>(
                  value: _sortBy,
                  underline: const SizedBox(),
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.blueAccent,
                    fontWeight: FontWeight.bold,
                  ),
                  items: const [
                    DropdownMenuItem(
                        value: 'default', child: Text('Phù hợp nhất')),
                    DropdownMenuItem(
                        value: 'price_asc', child: Text('Giá: Thấp -> Cao')),
                    DropdownMenuItem(
                        value: 'price_desc', child: Text('Giá: Cao -> Thấp')),
                    DropdownMenuItem(
                        value: 'rating', child: Text('Đánh giá cao')),
                  ],
                  onChanged: (val) {
                    if (val != null) setState(() => _sortBy = val);
                  },
                ),
              ],
            ),
          ),

          // DANH SÁCH KẾT QUẢ HIỂN THỊ
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : filteredItems.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.search_off_outlined,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Không tìm thấy sản phẩm phù hợp',
                    style:
                    TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                ],
              ),
            )
                : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate:
              const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.68,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: filteredItems.length,
              itemBuilder: (context, index) {
                final product = filteredItems[index].product;
                return GestureDetector(
                  onTap: () => Navigator.pushNamed(
                    context,
                    '/product-detail',
                    arguments: product,
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(12),
                          ),
                          child: Image.network(
                            product.imageUrl,
                            height: 130,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              height: 130,
                              width: double.infinity,
                              color: Colors.grey.shade200,
                              child: const Icon(
                                Icons.image_not_supported,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8.0),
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
                                  fontSize: 12,
                                  height: 1.2,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.star,
                                    size: 12,
                                    color: Colors.amber,
                                  ),
                                  Text(
                                    ' ${product.rating}',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '\$${product.price.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  color: Colors.deepOrange,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ScoredProduct {
  final Product product;
  final double relevanceScore;

  const _ScoredProduct({
    required this.product,
    required this.relevanceScore,
  });
}
