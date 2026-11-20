import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../constants/api_route.dart';
import '../../../models/vendor_user.dart';
import '../../../services/api_service.dart';
import '../../../store/orders_store.dart';
import '../../../store/outlets_store.dart';
import '../../../store/products_store.dart';
import '../../../utils/app_logger.dart';

class HomeController extends GetxController {
  final _apiService = ApiService.to;
  
  // Profile
  final businessName = ''.obs;
  final businessId = ''.obs;
  final outletId = ''.obs;
  final businessLogo = ''.obs; // URL to business logo
  final hasNewNotifications = false.obs;
  
  // Availability
  final isAvailable = true.obs;
  
  // Stats
  final todayRevenue = RxDouble(0.0);
  final revenueChangePercent = RxDouble(0.0);
  final ordersToday = RxInt(0);
  final orderChange = RxInt(0);
  final avgRating = RxDouble(0.0);
  final ratingChange = RxDouble(0.0);
  final completionRate = RxDouble(0.0);
  final completionRateChange = RxDouble(0.0);
  
  // Orders
  final newOrders = <Map<String, dynamic>>[].obs;
  final recentActivities = <Map<String, dynamic>>[].obs;
  
  // Banners - Conditional based on data completeness
  final showContractBanner = false.obs;
  final showProfileCompletionBanner = false.obs;
  final showDocumentsBanner = false.obs;
  final contractCreatedAt = ''.obs;
  final productsAdded = RxInt(0);
  final hoursConfigured = false.obs;
  
  // Loading
  final isLoading = true.obs;
  final isRefreshing = false.obs;

  // Computed greeting with actual user name
  String get greetingText {
    final hour = DateTime.now().hour;
    final name = VendorUser.userFullname.value.split(' ').first;
    final greeting = hour < 12 
      ? 'Good morning' 
      : hour < 17 
        ? 'Good afternoon' 
        : 'Good evening';
    
    return name.isNotEmpty ? '$greeting, $name' : greeting;
  }
  
  // Check if vendor needs to complete onboarding
  RxBool get needsOnboarding {
    final contractNotSigned = showContractBanner.value;
    final notEnoughProducts = productsAdded.value < 5;
    final hoursNotConfigured = !hoursConfigured.value;
    
    return (contractNotSigned || notEnoughProducts || hoursNotConfigured).obs;
  }

  @override
  void onInit() {
    super.onInit();
    _initializeData();
    fetchDashboardData();
  }
  
  void _initializeData() {
    // Load data from VendorUser
    businessName.value = VendorUser.outletName.value;
    outletId.value = VendorUser.outletId.value;
    appLog('HomeController: businessName=${businessName.value}, outletId=${outletId.value}');
  }
  
  void toggleAvailability(bool value) async {
    try {
      isAvailable.value = value;
      // Call API to update availability status
      await _apiService.post(ApiRoute.toggleOutletOnline, data: {
        'online': value,
      });
      Get.snackbar(
        'Success',
        value ? 'You are now online and accepting orders' : 'You are now offline',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      // Revert on error
      isAvailable.value = !value;
      appLog('HomeController: Error toggling availability: $e');
      Get.snackbar('Error', 'Failed to update availability');
    }
  }
  
  Future<void> fetchDashboardData() async {
    try {
      isLoading.value = true;
      
      // Fetch profile and business data
      await _fetchProfileData();
      
      // Initialize/refresh outlets and orders stores if data is stale
      final outletsStore = OutletsStore.to;
      final ordersStore = OrdersStore.to;
      
      if (businessId.value.isNotEmpty) {
        // Initialize outlets store if needed
        if (outletsStore.businessId.value.isEmpty) {
          outletsStore.initialize(businessId.value);
        }
        
        // Refresh outlets if stale
        if (outletsStore.isDataStale) {
          await outletsStore.refreshOutlets();
        }
        
        // Get outletId from outlets store
        final outletId = outletsStore.hqOutletId;
        
        if (outletId != null && outletId.isNotEmpty) {
          this.outletId.value = outletId;
          VendorUser.outletId.value = outletId;
          
          // Initialize orders store if needed
          if (ordersStore.businessId.value.isEmpty || ordersStore.outletId.value.isEmpty) {
            ordersStore.initialize(businessId.value, outletId);
          }
          
          // Fetch orders if stale or empty
          if (ordersStore.isDataStale || ordersStore.orders.isEmpty) {
            await ordersStore.fetchOrders(silentFetch: true);
          }
          
          // Fetch metrics
          await _fetchMetrics();
        }
      }
      
      isLoading.value = false;
    } catch (e) {
      isLoading.value = false;
      appLog('HomeController: Error fetching dashboard data: $e');
      Get.snackbar('Error', 'Failed to load dashboard data');
    }
  }
  
  Future<void> _fetchProfileData() async {
    try {
      final response = await _apiService.get(ApiRoute.userProfile);
      
      if (response.statusCode == 200) {
        final data = response.data;
        if (data['status'] == 'success' && data['data'] != null) {
          final vendor = data['data'];
          
          // Update vendor user
          VendorUser.setUser(vendor);
          
          businessName.value = VendorUser.outletName.value;
          outletId.value = VendorUser.outletId.value;
          
          // Check for banners
          _checkBannerConditions(vendor);
        }
      }
      
      // Fetch business profile to get businessId and more details
      final businessResponse = await _apiService.get(ApiRoute.getVendorBusiness);
      if (businessResponse.statusCode == 200) {
        final businessData = businessResponse.data;
        if (businessData['status'] == 'success' && businessData['data'] != null) {
          final business = businessData['data'];
          businessId.value = business['_id'] ?? '';
          
          // Get business logo
          businessLogo.value = business['logo'] ?? business['logoUrl'] ?? '';
          
          // Check contract status
          final contract = business['contract'];
          if (contract != null && contract['signed'] == false) {
            showContractBanner.value = true;
            contractCreatedAt.value = business['createdAt'] ?? '';
          }
          
          // ── Products: read from ProductsStore, not API field ──
          await _syncProductCount();

          // ── Hours: read from outlet object in OutletsStore ──
          _syncHoursFromOutlet();
        }
      }
    } catch (e) {
      appLog('HomeController: Error fetching profile data: $e');
    }
  }
  
  Future<void> _fetchMetrics() async {
    try {
      // Get businessId for API call
      if (businessId.value.isEmpty) {
        appLog('HomeController: No businessId available for metrics');
        return;
      }
      
      // Use the correct API endpoint: /business/{businessId}/outlets/all/metrics
      final url = '/business/${businessId.value}/outlets/all/metrics';
      appLog('HomeController: Fetching metrics from: $url');
      
      final response = await _apiService.get(url);
      
      if (response.statusCode == 200) {
        final data = response.data;
        if (data['status'] == 'success' && data['data'] != null) {
          final metrics = data['data'];
          
          // Parse stats with safe casting
          todayRevenue.value = _parseDouble(metrics['todayRevenue'] ?? metrics['revenue']);
          revenueChangePercent.value = _parseDouble(metrics['revenueChange'] ?? metrics['revenueGrowth']);
          ordersToday.value = _parseInt(metrics['ordersToday'] ?? metrics['totalOrders']);
          orderChange.value = _parseInt(metrics['orderChange'] ?? metrics['orderGrowth']);
          avgRating.value = _parseDouble(metrics['avgRating'] ?? metrics['rating']);
          ratingChange.value = _parseDouble(metrics['ratingChange'] ?? metrics['ratingGrowth']);
          completionRate.value = _parseDouble(metrics['completionRate']);
          completionRateChange.value = _parseDouble(metrics['completionRateChange']);
          
          // Parse recent activities if provided by API
          if (metrics['recentActivity'] is List) {
            recentActivities.value = List<Map<String, dynamic>>.from(
              (metrics['recentActivity'] as List).map((item) => Map<String, dynamic>.from(item))
            );
          }
          
          appLog('HomeController: Metrics loaded - Revenue: ${todayRevenue.value}, Orders: ${ordersToday.value}');
        }
      } else {
        appLog('HomeController: Metrics API returned ${response.statusCode}');
      }
      
      // Get awaiting orders from OrdersStore (first 3)
      _fetchAwaitingOrders();
      
    } catch (e) {
      appLog('HomeController: Error fetching metrics: $e');
      // Still try to fetch awaiting orders even if metrics fail
      _fetchAwaitingOrders();
    }
  }
  
  /// Get first 3 awaiting orders from OrdersStore
  void _fetchAwaitingOrders() {
    try {
      final ordersStore = OrdersStore.to;
      
      // Filter awaiting orders and take first 3
      final awaitingOrders = ordersStore.orders
          .where((order) => order['status'] == 'awaiting')
          .take(3)
          .toList();
      
      newOrders.value = awaitingOrders;
      
      appLog('HomeController: Found ${awaitingOrders.length} awaiting orders for dashboard');
    } catch (e) {
      appLog('HomeController: Error fetching awaiting orders: $e');
    }
  }
  
  double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }
  
  int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
  
  void _checkBannerConditions(Map<String, dynamic> vendor) {
    // Check if profile is incomplete
    final verification = vendor['verification'];
    if (verification != null) {
      final stepsData = verification['verificationStepsCompleted'];
      List<String> steps = [];
      
      if (stepsData is List) {
        steps = stepsData.map((e) => e.toString()).toList();
      } else if (stepsData is String) {
        steps = [stepsData];
      }
      
      if (steps.length < 3) {
        showProfileCompletionBanner.value = true;
      }
    }
    
    // Check if documents are missing
    final documents = vendor['documents'];
    if (documents == null || (documents is Map && documents.isEmpty)) {
      showDocumentsBanner.value = true;
    }
    
    // Products and hours are synced separately via ProductsStore / OutletsStore
    // — do NOT read vendor['productsCount'] or vendor['operatingHours'] here
  }
  
  /// Sync product count from ProductsStore (uses real products endpoint)
  Future<void> _syncProductCount() async {
    try {
      final store = ProductsStore.to;
      await store.loadProducts();
      productsAdded.value = store.allProductsCount.value;
      appLog('HomeController: Product count from store: ${productsAdded.value}');
    } catch (e) {
      appLog('HomeController: Could not read ProductsStore: $e');
    }
  }

  /// Sync hours flag from the selected outlet object in OutletsStore
  void _syncHoursFromOutlet() {
    try {
      final outlet = OutletsStore.to.selectedOutlet.value;
      if (outlet == null || outlet.isEmpty) {
        hoursConfigured.value = false;
        return;
      }

      // The outlet object may use 'openingHours' or 'operatingHours'
      final hours = outlet['openingHours'] ?? outlet['operatingHours'];
      if (hours == null) {
        hoursConfigured.value = false;
        return;
      }

      bool hasConfiguredDay = false;
      if (hours is Map) {
        for (final entry in hours.entries) {
          final day = entry.value;
          if (day is Map && day['isOpen'] == true) {
            hasConfiguredDay = true;
            break;
          }
        }
      } else if (hours is List) {
        hasConfiguredDay = hours.any((day) => day is Map && day['isOpen'] == true);
      }

      hoursConfigured.value = hasConfiguredDay;
      appLog('HomeController: hoursConfigured=${hoursConfigured.value}');
    } catch (e) {
      appLog('HomeController: Could not read hours from OutletsStore: $e');
    }
  }

  Future<void> refreshData() async {
    isRefreshing.value = true;
    await fetchDashboardData();
    isRefreshing.value = false;
  }
  
  void acceptOrder(String orderId) async {
    try {
      if (businessId.value.isEmpty || outletId.value.isEmpty) {
        Get.snackbar('Error', 'Missing business or outlet ID');
        return;
      }
      
      // Use correct endpoint: PATCH /business/{businessId}/outlets/{outletId}/orders/{orderId}/status
      final url = '/business/${businessId.value}/outlets/${outletId.value}/orders/$orderId/status';
      appLog('HomeController: Accepting order - PATCH $url');
      
      await _apiService.patch(url, data: {'status': 'accepted'});
      
      newOrders.removeWhere((order) => order['_id'] == orderId);
      
      // Refresh OrdersStore
      OrdersStore.to.fetchOrders(silentFetch: true);
      
      Get.snackbar('Success', 'Order accepted');
    } catch (e) {
      appLog('HomeController: Error accepting order: $e');
      Get.snackbar('Error', 'Failed to accept order');
    }
  }
  
  void rejectOrder(String orderId) async {
    try {
      if (businessId.value.isEmpty || outletId.value.isEmpty) {
        Get.snackbar('Error', 'Missing business or outlet ID');
        return;
      }
      
      // Show dialog to get cancellation reason
      final TextEditingController reasonController = TextEditingController();
      
      final confirmed = await Get.dialog<bool>(
        AlertDialog(
          title: const Text('Reject Order'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Please provide a reason for rejecting this order:'),
              const SizedBox(height: 16),
              TextField(
                controller: reasonController,
                decoration: const InputDecoration(
                  hintText: 'e.g., Out of stock',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(result: false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (reasonController.text.trim().isEmpty) {
                  Get.snackbar('Error', 'Please provide a reason');
                  return;
                }
                Get.back(result: true);
              },
              child: const Text('Reject Order', style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
      );
      
      if (confirmed != true || reasonController.text.trim().isEmpty) return;
      
      // Use correct endpoint: PATCH /business/{businessId}/outlets/{outletId}/orders/{orderId}/cancel
      final url = '/business/${businessId.value}/outlets/${outletId.value}/orders/$orderId/cancel';
      appLog('HomeController: Rejecting order - PATCH $url');
      
      await _apiService.patch(url, data: {'cancelationReason': reasonController.text.trim()});
      
      newOrders.removeWhere((order) => order['_id'] == orderId);
      
      // Refresh OrdersStore
      OrdersStore.to.fetchOrders(silentFetch: true);
      
      Get.snackbar('Success', 'Order rejected');
    } catch (e) {
      appLog('HomeController: Error rejecting order: $e');
      Get.snackbar('Error', 'Failed to reject order');
    }
  }
  
  void goToOrders() {
    Get.toNamed('/orders');
  }
  
  void goToProducts() {
    Get.toNamed('/products');
  }
  
  void goToNotifications() {
    Get.toNamed('/notifications');
  }
  
  void goToBusinessProfile() {
    Get.toNamed('/business-profile');
  }
  
  /// Handle outlet change - refresh data for new outlet
  Future<void> onOutletChanged(String newOutletId) async {
    try {
      appLog('HomeController: Outlet changed to: $newOutletId');
      
      // Update outletId
      outletId.value = newOutletId;
      VendorUser.outletId.value = newOutletId;
      
      // Reinitialize OrdersStore with new outlet
      final ordersStore = OrdersStore.to;
      if (businessId.value.isNotEmpty) {
        ordersStore.initialize(businessId.value, newOutletId);
        
        // Refresh orders for new outlet
        await ordersStore.fetchOrders(silentFetch: false);
        
        // Refresh dashboard metrics for new outlet
        await _fetchMetrics();
        
        Get.snackbar(
          'Success',
          'Switched to ${OutletsStore.to.selectedOutletName}',
          snackPosition: SnackPosition.BOTTOM,
          duration: Duration(seconds: 2),
        );
      }
    } catch (e) {
      appLog('HomeController: Error handling outlet change: $e');
      Get.snackbar('Error', 'Failed to switch outlet');
    }
  }
}
