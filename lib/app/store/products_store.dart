import 'package:get/get.dart';
import '../models/vendor_user.dart';
import '../services/api_service.dart';
import '../utils/app_logger.dart';

/// Global reactive store for products - Redux pattern
/// Avoids loading screens by caching data and updating in background
class ProductsStore extends GetxController {
  static ProductsStore get to => Get.find<ProductsStore>();

  final ApiService _apiService = Get.find<ApiService>();

  // State
  final products = <Map<String, dynamic>>[].obs;
  final topProducts = <Map<String, dynamic>>[].obs;
  final isLoading = false.obs;
  final isRefreshing = false.obs;
  final error = Rxn<String>();
  final lastFetchTime = Rxn<DateTime>();

  // Business and outlet IDs
  final businessId = ''.obs;
  final outletId = ''.obs;

  // Statistics
  final allProductsCount = 0.obs;
  final activeProductsCount = 0.obs;
  final inactiveProductsCount = 0.obs;
  final outOfStockCount = 0.obs;

  // Cache duration - 3 minutes (shorter than categories since products change more)
  static const _cacheDuration = Duration(minutes: 3);

  /// Check if cached data is stale
  bool get isDataStale {
    if (lastFetchTime.value == null) return true;
    return DateTime.now().difference(lastFetchTime.value!) >= _cacheDuration;
  }

  /// Initialize store with business and outlet IDs
  void initialize(String bid, String oid) {
    businessId.value = bid;
    outletId.value = oid;
    appLog('[ProductsStore] Initialized with businessId: $bid, outletId: $oid');
  }

  /// Fetch products from API
  Future<void> fetchProducts({bool silentFetch = false}) async {
    if (!silentFetch) {
      isLoading.value = true;
    } else {
      isRefreshing.value = true;
    }

    try {
      if (businessId.value.isEmpty || outletId.value.isEmpty) {
        appLog('[ProductsStore] Missing businessId or outletId');
        return;
      }

      final response = await _apiService.get(
        '/business/${businessId.value}/outlets/${outletId.value}/products',
      );

      if (response.statusCode == 200 && response.data != null) {
        final responseData = response.data;

        if (responseData['status'] == 'success' && responseData['data'] != null) {
          // Handle paginated response - data.docs contains the products array
          final data = responseData['data'];
          final List<dynamic> productsData = data is Map && data.containsKey('docs')
              ? data['docs']
              : (data is List ? data : []);

          // Store all products
          products.value = productsData.map((product) {
            return {
              '_id': product['_id'],
              'name': product['name'],
              'slug': product['slug'],
              'price': product['price'],
              'discount': product['discount'] ?? 0,
              'description': product['description'],
              'images': product['images'] ?? [],
              'category': product['category'],
              'inStock': product['inStock'] ?? true,
              'isVisible': product['isVisible'] ?? true,
              'live': product['live'] ?? false,
              'availableQuantity': product['availableQuantity'] ?? 0,
              'productType': product['productType'] ?? 'on-demand',
              'tags': product['tags'] ?? [],
              'variants': product['variants'] ?? [],
            };
          }).toList();

          // Extract top 5 products
          topProducts.value = products.take(5).map((product) {
            return {
              'id': product['_id'],
              'name': product['name'],
              'orders': '0 orders', // TODO: Get from analytics
              'revenue': '₦0', // TODO: Get from analytics
              'status': product['inStock'] ? 'Active' : 'Out of Stock',
              'image': (product['images'] as List?)?.isNotEmpty == true 
                  ? product['images'][0] 
                  : '',
              'price': product['price'],
              'category': product['category']?['name'] ?? '',
            };
          }).toList();

          // Calculate statistics
          _calculateStatistics();

          lastFetchTime.value = DateTime.now();
          error.value = null;
          appLog('[ProductsStore] Loaded ${products.length} products');
        }
      }
    } catch (e) {
      error.value = 'Failed to load products';
      appLog('[ProductsStore] Error loading products: $e');
    } finally {
      isLoading.value = false;
      isRefreshing.value = false;
    }
  }

  /// Refresh products (force fetch)
  Future<void> refreshProducts() async {
    await fetchProducts(silentFetch: true);
  }

  /// Load products - uses cache if available and fresh
  Future<void> loadProducts({bool forceRefresh = false}) async {
    // If we have cached data and it's fresh, return it
    if (!forceRefresh && products.isNotEmpty && !isDataStale) {
      appLog('[ProductsStore] Using cached data');
      return;
    }

    // Fetch from API
    await fetchProducts(silentFetch: products.isNotEmpty);
  }

  /// Calculate product statistics
  void _calculateStatistics() {
    allProductsCount.value = products.length;
    activeProductsCount.value = products.where((p) => 
      p['inStock'] == true && p['isVisible'] == true && p['live'] == true
    ).length;
    inactiveProductsCount.value = products.where((p) => 
      p['isVisible'] == false || p['live'] == false
    ).length;
    outOfStockCount.value = products.where((p) => 
      p['inStock'] == false
    ).length;
  }

  /// Add a new product to the store
  void addProduct(Map<String, dynamic> product) {
    products.insert(0, product); // Add to beginning
    _calculateStatistics();
    
    // Update top products
    topProducts.value = products.take(5).map((product) {
      return {
        'id': product['_id'],
        'name': product['name'],
        'orders': '0 orders',
        'revenue': '₦0',
        'status': product['inStock'] ? 'Active' : 'Out of Stock',
        'image': (product['images'] as List?)?.isNotEmpty == true 
            ? product['images'][0] 
            : '',
        'price': product['price'],
        'category': product['category']?['name'] ?? '',
      };
    }).toList();
  }

  /// Update an existing product in the store
  void updateProduct(String productId, Map<String, dynamic> updatedProduct) {
    final index = products.indexWhere((p) => p['_id'] == productId);
    if (index != -1) {
      products[index] = updatedProduct;
      _calculateStatistics();
      
      // Update top products if needed
      final topIndex = topProducts.indexWhere((p) => p['id'] == productId);
      if (topIndex != -1) {
        topProducts[topIndex] = {
          'id': updatedProduct['_id'],
          'name': updatedProduct['name'],
          'orders': topProducts[topIndex]['orders'],
          'revenue': topProducts[topIndex]['revenue'],
          'status': updatedProduct['inStock'] ? 'Active' : 'Out of Stock',
          'image': (updatedProduct['images'] as List?)?.isNotEmpty == true 
              ? updatedProduct['images'][0] 
              : '',
          'price': updatedProduct['price'],
          'category': updatedProduct['category']?['name'] ?? '',
        };
      }
    }
  }

  /// Remove a product from the store
  void removeProduct(String productId) {
    products.removeWhere((p) => p['_id'] == productId);
    topProducts.removeWhere((p) => p['id'] == productId);
    _calculateStatistics();
  }

  /// Force refresh products
  Future<void> refresh() async {
    await loadProducts(forceRefresh: true);
  }
}
