import 'package:get/get.dart';
import '../../../constants/api_route.dart';
import '../../../models/vendor_user.dart';
import '../../../services/api_service.dart';
import '../../../store/outlets_store.dart';
import '../../../store/orders_store.dart';
import '../../../store/products_store.dart';
import '../../../store/earnings_store.dart';
import '../../../utils/app_logger.dart';

class WrapperController extends GetxController {
  final currentIndex = 0.obs;
  final isInitializing = false.obs;

  @override
  void onInit() {
    super.onInit();
    _initializeStores();
  }

  void changeTab(int index) => currentIndex.value = index;

  /// Initialize outlets and orders stores when wrapper loads
  /// This ensures data is available even if user directly navigates to wrapper (after login)
  Future<void> _initializeStores() async {
    try {
      isInitializing.value = true;
      appLog('[WrapperController] Initializing stores...');

      // Check if stores are already initialized with data
      final outletsStore = OutletsStore.to;
      final ordersStore = OrdersStore.to;
      final productsStore = ProductsStore.to;
      final earningsStore = EarningsStore.to;

      // If outlets store already has data and it's fresh, skip initialization
      if (outletsStore.outlets.isNotEmpty && !outletsStore.isDataStale) {
        appLog('[WrapperController] Outlets store already initialized with fresh data');
        
        // Also check orders, products, and earnings stores
        if (ordersStore.orders.isNotEmpty && !ordersStore.isDataStale &&
            productsStore.products.isNotEmpty && !productsStore.isDataStale &&
            earningsStore.totalEarnings.value > 0 && !earningsStore.isDataStale) {
          appLog('[WrapperController] All stores already initialized with fresh data');
          isInitializing.value = false;
          return;
        }
      }

      // Get businessId if not already set
      String businessId = outletsStore.businessId.value;
      
      if (businessId.isEmpty) {
        // Try VendorUser first
        if (VendorUser.businessId.value.isNotEmpty) {
          businessId = VendorUser.businessId.value;
          appLog('[WrapperController] Got businessId from VendorUser: $businessId');
        } else {
          // Fetch from API
          appLog('[WrapperController] Fetching businessId from API...');
          final businessResponse = await ApiService.to.get(ApiRoute.getVendorBusiness);
          
          if (businessResponse.statusCode == 200) {
            final businessData = businessResponse.data;
            
            if (businessData['status'] == 'success' && businessData['data'] != null) {
              final business = businessData['data'];
              businessId = business['_id'] ?? '';
              
              if (businessId.isNotEmpty) {
                VendorUser.businessId.value = businessId;
                appLog('[WrapperController] businessId extracted: $businessId');
              }
            }
          }
        }
      }

      if (businessId.isEmpty) {
        appLog('[WrapperController] ❌ Could not get businessId');
        isInitializing.value = false;
        return;
      }

      // Initialize OutletsStore if needed
      if (outletsStore.businessId.value.isEmpty) {
        outletsStore.initialize(businessId);
      }

      // Fetch outlets if data is stale or empty
      if (outletsStore.outlets.isEmpty || outletsStore.isDataStale) {
        appLog('[WrapperController] Fetching outlets...');
        await outletsStore.fetchOutlets(silentFetch: true);
      }

      // Get outlet ID
      final outletId = outletsStore.hqOutletId;

      if (outletId != null && outletId.isNotEmpty) {
        appLog('[WrapperController] outletId: $outletId');
        
        // Store in VendorUser
        VendorUser.outletId.value = outletId;

        // Initialize OrdersStore if needed
        if (ordersStore.businessId.value.isEmpty || ordersStore.outletId.value.isEmpty) {
          ordersStore.initialize(businessId, outletId);
        }

        // Fetch orders if data is stale or empty
        if (ordersStore.orders.isEmpty || ordersStore.isDataStale) {
          appLog('[WrapperController] Fetching orders...');
          ordersStore.fetchOrders(silentFetch: true);
        }

        // Initialize ProductsStore if needed
        if (productsStore.businessId.value.isEmpty || productsStore.outletId.value.isEmpty) {
          productsStore.initialize(businessId, outletId);
        }

        // Fetch products if data is stale or empty
        if (productsStore.products.isEmpty || productsStore.isDataStale) {
          appLog('[WrapperController] Fetching products...');
          productsStore.fetchProducts(silentFetch: true);
        }

        // Initialize EarningsStore if needed
        if (earningsStore.businessId.value.isEmpty || earningsStore.outletId.value.isEmpty) {
          earningsStore.initialize(businessId, outletId);
        }

        // Fetch earnings if data is stale or empty
        if (earningsStore.totalEarnings.value == 0 || earningsStore.isDataStale) {
          appLog('[WrapperController] Fetching earnings...');
          earningsStore.loadEarnings();
        }

        appLog('[WrapperController] ✅ Stores initialized successfully');
      } else {
        appLog('[WrapperController] ❌ Could not get outletId');
      }
    } catch (e) {
      appLog('[WrapperController] ⚠️ Error initializing stores: $e');
      // Don't block UI if initialization fails
    } finally {
      isInitializing.value = false;
    }
  }

  /// Refresh stores data (for pull-to-refresh)
  Future<void> refreshStores() async {
    try {
      appLog('[WrapperController] Refreshing stores...');
      
      final outletsStore = OutletsStore.to;
      final ordersStore = OrdersStore.to;
      final productsStore = ProductsStore.to;
      final earningsStore = EarningsStore.to;

      // Refresh outlets first
      await outletsStore.refreshOutlets();

      // Then refresh orders, products, and earnings in parallel
      await Future.wait([
        ordersStore.refreshOrders(),
        productsStore.refreshProducts(),
        earningsStore.refreshEarnings(),
      ]);

      appLog('[WrapperController] ✅ Stores refreshed successfully');
    } catch (e) {
      appLog('[WrapperController] ⚠️ Error refreshing stores: $e');
    }
  }
}
