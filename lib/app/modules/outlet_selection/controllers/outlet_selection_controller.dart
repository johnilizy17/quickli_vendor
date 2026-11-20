import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../services/api_service.dart';
import '../../../models/vendor_user.dart';
import '../../../routes/app_pages.dart';
import '../../../store/orders_store.dart';
import '../../../store/outlets_store.dart';
import '../../../constants/api_route.dart';

class OutletSelectionController extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();
  final OutletsStore _outletsStore = Get.find<OutletsStore>();

  final isLoading = true.obs;
  final outlets = <Map<String, dynamic>>[].obs;
  final selectedOutletId = RxnString();
  final _businessId = ''.obs;
  final _businessName = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadOutlets();
  }

  Future<void> loadOutlets() async {
    try {
      isLoading.value = true;
      print('[OutletSelection] Loading outlets...');

      // Step 1 — get the business to extract its ID
      final businessResponse = await _apiService.get(ApiRoute.getVendorBusiness);

      if (businessResponse.statusCode != 200 || businessResponse.data == null) {
        print('[OutletSelection] ❌ Business API failed: ${businessResponse.statusCode}');
        return;
      }

      final businessData = businessResponse.data;
      if (businessData['status'] != 'success' || businessData['data'] == null) {
        print('[OutletSelection] ❌ Invalid business response structure');
        return;
      }

      final business = businessData['data'];
      final businessId = business['_id'] as String? ?? '';
      _businessId.value = businessId;
      _businessName.value = business['name'] ?? business['businessName'] ?? 'My Business';

      // Extract KYC status from business — applies to all outlets
      final verification = business['verification'] ?? {};
      final kycStatus = (verification['kycStatus'] as String? ?? 'unverified').toLowerCase();

      print('[OutletSelection] Business ID: $businessId, kycStatus: $kycStatus');

      if (businessId.isEmpty) {
        print('[OutletSelection] ❌ No businessId in response');
        return;
      }

      // Store businessId in VendorUser so the rest of the app can use it
      VendorUser.businessId.value = businessId;

      // Step 2 — fetch all outlets for this business
      final outletsResponse = await _apiService.get('/business/$businessId/outlets');

      if (outletsResponse.statusCode != 200 || outletsResponse.data == null) {
        print('[OutletSelection] ❌ Outlets API failed: ${outletsResponse.statusCode}');
        return;
      }

      final outletsData = outletsResponse.data;
      List<dynamic> outletList = [];

      if (outletsData['status'] == 'success' && outletsData['data'] != null) {
        final data = outletsData['data'];
        // Handle paginated { docs: [...] } or direct array
        if (data is Map && data['docs'] != null) {
          outletList = data['docs'] as List;
        } else if (data is List) {
          outletList = data;
        }
      }

      print('[OutletSelection] Found ${outletList.length} outlets');

      outlets.value = outletList.map((o) {
        final outlet = Map<String, dynamic>.from(o as Map);
        final isOnline = outlet['online'] == true;
        final outletStatus = (outlet['status'] as String? ?? 'inactive').toLowerCase();
        final isHq = outlet['isHq'] == true;
        final openingHours = outlet['openingHours'];
        final hasHours = openingHours is List && openingHours.isNotEmpty;

        return {
          '_id': outlet['_id'],
          'name': outlet['name'] ?? 'Outlet',
          'address': _formatAddress(outlet['location']),
          'online': isOnline,
          'outletStatus': outletStatus,   // active | inactive
          'kycStatus': kycStatus,          // unverified | pending | requested | verified | rejected
          'isHq': isHq,
          'hasHours': hasHours,
          'logo': outlet['image'] ?? '',
          'phone': outlet['phone'] ?? '',
          'businessName': _businessName.value,
        };
      }).toList();

      // Auto-select HQ outlet, or first if no HQ
      final hq = outlets.firstWhereOrNull((o) => o['isHq'] == true)
          ?? (outlets.isNotEmpty ? outlets.first : null);
      if (hq != null) {
        selectedOutletId.value = hq['_id'];
      }
    } catch (e, stack) {
      print('[OutletSelection] ❌ Error: $e');
      print('[OutletSelection] $stack');
      Get.snackbar(
        'Error',
        'Failed to load outlets. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  String _formatAddress(dynamic location) {
    if (location == null) return '';
    if (location is String) return location;
    if (location is Map) {
      // location object has: address, city, state
      if (location['address'] != null) return location['address'];
      final parts = <String>[
        if (location['city'] != null) location['city'],
        if (location['state'] != null) location['state'],
      ];
      return parts.join(', ');
    }
    return '';
  }

  void selectOutlet(Map<String, dynamic> outlet) {
    selectedOutletId.value = outlet['_id'];
  }

  Future<void> continueToHome() async {
    if (selectedOutletId.value == null) {
      Get.snackbar(
        'Selection Required',
        'Please select an outlet to continue',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return;
    }

    try {
      final selected = outlets.firstWhere((o) => o['_id'] == selectedOutletId.value);
      final businessId = _businessId.value;
      final outletId = selectedOutletId.value!;

      // Persist to VendorUser
      VendorUser.businessId.value = businessId;
      VendorUser.outletId.value = outletId;

      // Initialise OutletsStore with business and select the chosen outlet
      _outletsStore.initialize(businessId);
      await _outletsStore.fetchOutlets(silentFetch: true);
      _outletsStore.selectOutlet(outletId);

      // Initialise OrdersStore with the chosen outlet and pre-fetch orders
      final ordersStore = OrdersStore.to;
      ordersStore.initialize(businessId, outletId);
      ordersStore.fetchOrders(silentFetch: true);

      Get.offAllNamed(Routes.WRAPPER);

      Get.snackbar(
        'Welcome',
        'Managing ${selected['name']}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      print('[OutletSelection] Error continuing: $e');
      Get.snackbar(
        'Error',
        'Failed to continue. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  void registerNewBusiness() {
    Get.toNamed(Routes.BUSINESS_DOCS, arguments: {'fromOutletSelection': true});
  }

  String getOutletInitials(String name) {
    if (name.isEmpty) return 'O';
    final words = name.trim().split(' ');
    if (words.length == 1) return words[0][0].toUpperCase();
    return (words[0][0] + words[1][0]).toUpperCase();
  }

  Color getAvatarColor(int index) {
    const colors = [
      Color(0xFF7C6EEE),
      Color(0xFF4CAF50),
      Color(0xFF2196F3),
      Color(0xFFFF9800),
      Color(0xFFE91E63),
      Color(0xFF00BCD4),
    ];
    return colors[index % colors.length];
  }
}
