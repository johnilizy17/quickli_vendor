import 'package:get/get.dart';
import '../services/api_service.dart';
import '../utils/app_logger.dart';

/// Global Orders Store (Redux-like pattern with GetX)
/// Manages orders state across the entire app
class OrdersStore extends GetxService {
  static OrdersStore get to => Get.find();

  final _apiService = ApiService.to;

  // Observable state
  final orders = <Map<String, dynamic>>[].obs;
  final isLoading = false.obs;
  final isFetching = false.obs; // For pull-to-refresh
  final lastFetchTime = Rxn<DateTime>();
  final error = Rxn<String>();

  // Business and outlet IDs
  final businessId = ''.obs;
  final outletId = ''.obs;

  @override
  void onInit() {
    super.onInit();
    appLog('[OrdersStore] Initialized');
  }

  /// Initialize store with business and outlet IDs
  void initialize(String businessIdValue, String outletIdValue) {
    businessId.value = businessIdValue;
    outletId.value = outletIdValue;
    appLog('[OrdersStore] Initialized with businessId: $businessIdValue, outletId: $outletIdValue');
  }

  /// Fetch orders from API
  /// silentFetch: if true, won't show main loading indicator (for background refresh)
  Future<void> fetchOrders({bool silentFetch = false}) async {
    try {
      if (!silentFetch) {
        isLoading.value = true;
      } else {
        isFetching.value = true;
      }
      
      error.value = null;

      appLog('[OrdersStore] Current state - businessId: ${businessId.value}, outletId: ${outletId.value}');

      if (businessId.value.isEmpty || outletId.value.isEmpty) {
        appLog('[OrdersStore] ❌ Missing businessId or outletId');
        error.value = 'Missing business or outlet information';
        return;
      }

      appLog('[OrdersStore] Fetching orders...');
      
      final url = '/business/${businessId.value}/outlets/${outletId.value}/orders';
      appLog('[OrdersStore] API URL: $url');
      
      final response = await _apiService.get(url, queryParameters: {
        'limit': 100, // Fetch more orders at once
      });

      appLog('[OrdersStore] Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = response.data;
        
        if (data['status'] == 'success' && data['data'] != null) {
          final responseData = data['data'];
          
          // Handle paginated response structure: data.docs
          if (responseData is Map && responseData['docs'] != null) {
            final ordersList = responseData['docs'] as List;
            orders.value = ordersList.cast<Map<String, dynamic>>();
            lastFetchTime.value = DateTime.now();
            appLog('[OrdersStore] ✅ Fetched ${orders.length} orders (paginated)');
          } else if (responseData is List) {
            // Handle direct array response
            orders.value = responseData.cast<Map<String, dynamic>>();
            lastFetchTime.value = DateTime.now();
            appLog('[OrdersStore] ✅ Fetched ${orders.length} orders (direct array)');
          } else {
            appLog('[OrdersStore] ⚠️ Unexpected response format');
            error.value = 'Unexpected response format';
          }
        } else {
          appLog('[OrdersStore] ⚠️ Invalid response format');
          error.value = 'Invalid response format';
        }
      } else {
        appLog('[OrdersStore] ❌ Failed to fetch orders: ${response.statusCode}');
        error.value = 'Failed to fetch orders';
      }
    } catch (e) {
      appLog('[OrdersStore] ❌ Error fetching orders: $e');
      error.value = e.toString();
    } finally {
      isLoading.value = false;
      isFetching.value = false;
    }
  }

  /// Refresh orders (pull-to-refresh)
  Future<void> refreshOrders() async {
    await fetchOrders(silentFetch: true);
  }

  /// Get orders by status
  List<Map<String, dynamic>> getOrdersByStatus(String status) {
    if (status == 'All') {
      return orders.toList();
    }
    return orders.where((order) => order['status'] == status).toList();
  }

  /// Get order count by status
  int getOrderCountByStatus(String status) {
    if (status == 'All') {
      return orders.length;
    }
    return orders.where((order) => order['status'] == status).length;
  }

  /// Clear orders (on logout)
  void clear() {
    orders.clear();
    businessId.value = '';
    outletId.value = '';
    lastFetchTime.value = null;
    error.value = null;
    isLoading.value = false;
    isFetching.value = false;
    appLog('[OrdersStore] Cleared');
  }

  /// Check if data is stale (older than 5 minutes)
  bool get isDataStale {
    if (lastFetchTime.value == null) return true;
    final now = DateTime.now();
    final difference = now.difference(lastFetchTime.value!);
    return difference.inMinutes > 5;
  }
}
