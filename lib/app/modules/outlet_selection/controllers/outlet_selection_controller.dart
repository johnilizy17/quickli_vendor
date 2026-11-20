import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../services/api_service.dart';
import '../../../models/vendor_user.dart';
import '../../../routes/app_pages.dart';
import '../../../store/outlets_store.dart';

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

      // Get user businesses - this endpoint might not exist yet
      // For now, we'll get the single business from the vendor profile
      final response = await _apiService.get('/vendors/me');

      if (response.statusCode == 200 && response.data != null) {
        final responseData = response.data;

        if (responseData['status'] == 'success' && responseData['data'] != null) {
          final vendor = responseData['data'];
          
          // Get the business from vendor profile
          // Most vendors have a single business, so we'll treat it as a list with one item
          final businessId = vendor['businessId'];
          
          if (businessId != null) {
            // Fetch business details
            final businessResponse = await _apiService.get('/business/$businessId');
            
            if (businessResponse.statusCode == 200) {
              final businessData = businessResponse.data;
              
              if (businessData['status'] == 'success' && businessData['data'] != null) {
                final business = businessData['data'];
                final verification = business['verification'] ?? {};
                final kycStatus = verification['kycStatus'] ?? 'pending';
                
                // Map status to display status
                String displayStatus = 'Pending';
                if (kycStatus == 'approved' || kycStatus == 'verified') {
                  displayStatus = 'Active';
                } else if (kycStatus == 'rejected' || kycStatus == 'declined') {
                  displayStatus = 'Rejected';
                }

                businesses.value = [{
                  '_id': business['_id'],
                  'name': business['name'] ?? business['businessName'] ?? 'My Business',
                  'businessType': business['businessType'] ?? 'Restaurant',
                  'branchCount': business['outlets']?.length ?? 0,
                  'logo': business['logo'] ?? business['logoUrl'] ?? '',
                  'status': displayStatus,
                  'kycStatus': kycStatus,
                }];
                
                // Auto-select the only business
                selectedBusinessId.value = business['_id'];
                
                print('[OutletSelection] Loaded business: ${business['name']}');
              }
            }
          }
        }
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
      final response = await _apiService.get('/business/$businessId/outlets');

      if (response.statusCode == 200 && response.data != null) {
        final responseData = response.data;
        
        if (responseData['status'] == 'success' && responseData['data'] != null) {
          final List<dynamic> outlets = responseData['data'];
          
          // Store in outlets store by setting the outlets directly
          _outletsStore.outlets.value = outlets.map((o) => Map<String, dynamic>.from(o)).toList();
          
          print('[OutletSelection] Loaded ${outlets.length} outlets for business');
        }
      }
    } catch (e) {
      print('[OutletSelection] Error loading outlets: $e');
    }
  }

  void registerNewBusiness() {
    // Navigate to business registration
    Get.toNamed(Routes.BUSINESS_REGISTRATION);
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
