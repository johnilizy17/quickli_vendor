import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../services/api_service.dart';
import '../../../models/vendor_user.dart';
import '../../../routes/app_pages.dart';
import '../../../store/outlets_store.dart';
import '../../../constants/api_route.dart';

class OutletSelectionController extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();
  final OutletsStore _outletsStore = Get.find<OutletsStore>();

  final isLoading = true.obs;
  final businesses = <Map<String, dynamic>>[].obs;
  final selectedBusinessId = RxnString();

  @override
  void onInit() {
    super.onInit();
    loadBusinesses();
  }

  Future<void> loadBusinesses() async {
    try {
      isLoading.value = true;
      print('[OutletSelection] Loading user businesses...');

      // Use the same endpoints as splash controller
      // Get business details using ApiRoute.getVendorBusiness
      final businessResponse = await _apiService.get(ApiRoute.getVendorBusiness);

      if (businessResponse.statusCode == 200 && businessResponse.data != null) {
        final businessData = businessResponse.data;

        if (businessData['status'] == 'success' && businessData['data'] != null) {
          final business = businessData['data'];
          final businessId = business['_id'];
          
          print('[OutletSelection] Business ID: $businessId');
          
          // Get verification status if available
          final verification = business['verification'] ?? {};
          final kycStatus = verification['kycStatus'] ?? 'pending';
          
          // Map status to display status
          String displayStatus = 'Pending';
          if (kycStatus == 'approved' || kycStatus == 'verified') {
            displayStatus = 'Active';
          } else if (kycStatus == 'rejected' || kycStatus == 'declined') {
            displayStatus = 'Rejected';
          }

          // Get outlets count
          final outlets = business['outlets'] ?? [];
          final branchCount = outlets is List ? outlets.length : 0;

          businesses.value = [{
            '_id': businessId,
            'name': business['name'] ?? business['businessName'] ?? 'My Business',
            'businessType': business['businessType'] ?? 'Restaurant',
            'branchCount': branchCount,
            'logo': business['logo'] ?? business['logoUrl'] ?? '',
            'status': displayStatus,
            'kycStatus': kycStatus,
          }];
          
          // Auto-select the only business
          selectedBusinessId.value = businessId;
          
          print('[OutletSelection] Loaded business: ${business['name']} with $branchCount outlets');
        } else {
          print('[OutletSelection] ❌ Invalid business response structure');
        }
      } else {
        print('[OutletSelection] ❌ Business API failed with status: ${businessResponse.statusCode}');
      }
    } catch (e, stackTrace) {
      print('[OutletSelection] ❌ Error loading businesses: $e');
      print('[OutletSelection] Stack trace: $stackTrace');
      
      Get.snackbar(
        'Error',
        'Failed to load your business. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void selectBusiness(Map<String, dynamic> business) {
    final businessId = business['_id'];
    
    if (selectedBusinessId.value == businessId) {
      selectedBusinessId.value = null;
    } else {
      selectedBusinessId.value = businessId;
    }
  }

  Future<void> continueToHome() async {
    if (selectedBusinessId.value == null) {
      Get.snackbar(
        'Selection Required',
        'Please select a business to continue',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return;
    }

    try {
      // Find selected business
      final selectedBusiness = businesses.firstWhere(
        (b) => b['_id'] == selectedBusinessId.value,
      );

      // Save selected business ID to VendorUser
      VendorUser.businessId.value = selectedBusinessId.value!;
      
      // Load outlets for selected business
      await _loadOutletsForBusiness(selectedBusinessId.value!);

      // Navigate to wrapper (home)
      Get.offAllNamed(Routes.WRAPPER);
      
      Get.snackbar(
        'Success',
        'Switched to ${selectedBusiness['name']}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      print('[OutletSelection] Error continuing: $e');
      Get.snackbar(
        'Error',
        'Failed to switch business',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> _loadOutletsForBusiness(String businessId) async {
    try {
      // Use OutletsStore to fetch outlets (matching splash controller pattern)
      _outletsStore.initialize(businessId);
      await _outletsStore.fetchOutlets(silentFetch: true);
      
      print('[OutletSelection] Loaded ${_outletsStore.outlets.length} outlets for business via OutletsStore');
    } catch (e) {
      print('[OutletSelection] Error loading outlets: $e');
    }
  }

  void registerNewBusiness() {
    // Navigate to the business registration status page to register a new outlet.
    // Pass argument so the registration page knows to return here on back.
    Get.toNamed(Routes.BUSINESS_REGISTRATION, arguments: {'fromOutletSelection': true});
  }

  String getBusinessInitials(String name) {
    if (name.isEmpty) return 'B';
    
    final words = name.trim().split(' ');
    if (words.length == 1) {
      return words[0][0].toUpperCase();
    } else {
      return (words[0][0] + words[1][0]).toUpperCase();
    }
  }

  Color getAvatarColor(int index) {
    final colors = [
      Color(0xFF7C6EEE), // Brand purple
      Color(0xFF4CAF50), // Green
      Color(0xFF2196F3), // Blue
      Color(0xFFFF9800), // Orange
      Color(0xFFE91E63), // Pink
      Color(0xFF00BCD4), // Cyan
    ];
    
    return colors[index % colors.length];
  }
}
