import 'package:get/get.dart';
import '../services/api_service.dart';
import '../utils/app_logger.dart';

/// Global Outlets Store (Redux-like pattern with GetX)
/// Manages outlets state across the entire app
class OutletsStore extends GetxService {
  static OutletsStore get to => Get.find();

  final _apiService = ApiService.to;

  // Observable state
  final outlets = <Map<String, dynamic>>[].obs;
  final isLoading = false.obs;
  final isFetching = false.obs;
  final lastFetchTime = Rxn<DateTime>();
  final error = Rxn<String>();

  // Current selected/HQ outlet
  final selectedOutlet = Rxn<Map<String, dynamic>>();
  
  // Business ID
  final businessId = ''.obs;

  @override
  void onInit() {
    super.onInit();
    appLog('[OutletsStore] Initialized');
  }

  /// Initialize store with business ID
  void initialize(String businessIdValue) {
    businessId.value = businessIdValue;
    appLog('[OutletsStore] Initialized with businessId: $businessIdValue');
  }

  /// Fetch outlets from API
  /// silentFetch: if true, won't show main loading indicator (for background refresh)
  Future<void> fetchOutlets({bool silentFetch = false}) async {
    try {
      if (!silentFetch) {
        isLoading.value = true;
      } else {
        isFetching.value = true;
      }
      
      error.value = null;

      appLog('[OutletsStore] Current businessId: ${businessId.value}');

      if (businessId.value.isEmpty) {
        appLog('[OutletsStore] ❌ Missing businessId');
        error.value = 'Missing business information';
        return;
      }

      appLog('[OutletsStore] Fetching outlets...');
      
      final url = '/business/${businessId.value}/outlets';
      appLog('[OutletsStore] API URL: $url');
      
      final response = await _apiService.get(url);

      appLog('[OutletsStore] Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = response.data;
        
        if (data['status'] == 'success' && data['data'] != null) {
          final responseData = data['data'];
          
          // Handle paginated response structure: data.docs
          if (responseData is Map && responseData['docs'] != null) {
            final outletsList = responseData['docs'] as List;
            outlets.value = outletsList.cast<Map<String, dynamic>>();
            lastFetchTime.value = DateTime.now();
            
            // Set HQ outlet as selected if found
            final hqOutlet = outlets.firstWhere(
              (o) => o['isHq'] == true,
              orElse: () => outlets.isNotEmpty ? outlets.first : {},
            );
            
            if (hqOutlet.isNotEmpty) {
              selectedOutlet.value = hqOutlet;
              appLog('[OutletsStore] Selected HQ outlet: ${hqOutlet['name']}');
            }
            
            appLog('[OutletsStore] ✅ Fetched ${outlets.length} outlets (paginated)');
          } else if (responseData is List) {
            // Handle direct array response
            outlets.value = responseData.cast<Map<String, dynamic>>();
            lastFetchTime.value = DateTime.now();
            
            // Set HQ outlet as selected
            final hqOutlet = outlets.firstWhere(
              (o) => o['isHq'] == true,
              orElse: () => outlets.isNotEmpty ? outlets.first : {},
            );
            
            if (hqOutlet.isNotEmpty) {
              selectedOutlet.value = hqOutlet;
              appLog('[OutletsStore] Selected HQ outlet: ${hqOutlet['name']}');
            }
            
            appLog('[OutletsStore] ✅ Fetched ${outlets.length} outlets (direct array)');
          } else {
            appLog('[OutletsStore] ⚠️ Unexpected response format');
            error.value = 'Unexpected response format';
          }
        } else {
          appLog('[OutletsStore] ⚠️ Invalid response format');
          error.value = 'Invalid response format';
        }
      } else {
        appLog('[OutletsStore] ❌ Failed to fetch outlets: ${response.statusCode}');
        error.value = 'Failed to fetch outlets';
      }
    } catch (e) {
      appLog('[OutletsStore] ❌ Error fetching outlets: $e');
      error.value = e.toString();
    } finally {
      isLoading.value = false;
      isFetching.value = false;
    }
  }

  /// Refresh outlets (pull-to-refresh)
  Future<void> refreshOutlets() async {
    await fetchOutlets(silentFetch: true);
  }

  /// Get HQ outlet
  Map<String, dynamic>? get hqOutlet {
    return outlets.firstWhere(
      (outlet) => outlet['isHq'] == true,
      orElse: () => outlets.isNotEmpty ? outlets.first : {},
    );
  }

  /// Get HQ outlet ID
  String? get hqOutletId {
    final outlet = hqOutlet;
    return outlet?['_id'];
  }

  /// Get selected outlet ID
  String? get selectedOutletId {
    return selectedOutlet.value?['_id'];
  }

  /// Get selected outlet name
  String get selectedOutletName {
    return selectedOutlet.value?['name'] ?? 'Select Outlet';
  }

  /// Check if there are multiple outlets
  bool get hasMultipleOutlets {
    return outlets.length > 1;
  }

  /// Select an outlet by ID
  void selectOutlet(String outletId) {
    final outlet = outlets.firstWhere(
      (o) => o['_id'] == outletId,
      orElse: () => {},
    );
    
    if (outlet.isNotEmpty) {
      selectedOutlet.value = outlet;
      appLog('[OutletsStore] Selected outlet: ${outlet['name']} (${outlet['_id']})');
      
      // Update VendorUser outlet ID
      final vendorUserModule = Get.find<dynamic>();
      if (vendorUserModule.toString().contains('VendorUser')) {
        // This will be handled by the controller
      }
    }
  }

  /// Clear outlets (on logout)
  void clear() {
    outlets.clear();
    selectedOutlet.value = null;
    businessId.value = '';
    lastFetchTime.value = null;
    error.value = null;
    isLoading.value = false;
    isFetching.value = false;
    appLog('[OutletsStore] Cleared');
  }

  /// Check if data is stale (older than 5 minutes)
  bool get isDataStale {
    if (lastFetchTime.value == null) return true;
    final now = DateTime.now();
    final difference = now.difference(lastFetchTime.value!);
    return difference.inMinutes > 5;
  }
}
