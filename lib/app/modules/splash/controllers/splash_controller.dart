import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../constants/api_route.dart';
import '../../../models/vendor_user.dart';
import '../../../routes/app_pages.dart';
import '../../../services/api_service.dart';
import '../../../services/main_storage.dart';
import '../../../store/orders_store.dart';
import '../../../store/outlets_store.dart';
import '../../../utils/app_logger.dart';
import '../../auth/views/business_docs_view.dart';

class SplashController extends GetxController {
  final isLoading = true.obs;
  
  @override
  void onInit() {
    super.onInit();
    appLog('SplashController: onInit called');
    _setupNavigation();
  }
  
  @override
  void onReady() {
    super.onReady();
    appLog('SplashController: onReady called');
  }
  
  Future<void> _setupNavigation() async {
    try {
      appLog('SplashController: _setupNavigation started');
      
      // Wait for splash screen display
      await Future.delayed(const Duration(milliseconds: 1500));
      appLog('SplashController: Delay completed');
      
      // Load tokens from storage
      final tokens = await ApiService.to.loadTokens();
      appLog('SplashController: tokens=${tokens != null}');

      if (tokens == null || tokens.isEmpty) {
        // No tokens found - redirect to auth
        appLog('SplashController: No tokens found, navigating to AUTH');
        Get.offAllNamed(Routes.AUTH);
        return;
      }

      // Tokens exist - verify authentication and check vendor profile
      appLog('SplashController: Tokens found, checking vendor profile');
      await _checkVendorProfileAndNavigate();
      
    } catch (e, stackTrace) {
      appLog('SplashController: Error during navigation setup: $e');
      appLog('SplashController: StackTrace: $stackTrace');
      // On error, clear tokens and redirect to auth
      ApiService.to.clearTokens();
      Get.offAllNamed(Routes.AUTH);
    }
  }

  Future<void> _checkVendorProfileAndNavigate() async {
    try {
      appLog('SplashController: Fetching vendor profile...');
      // Fetch vendor profile to check verification status
      final response = await ApiService.to.get(ApiRoute.userProfile);
      
      appLog('SplashController: Response status code: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final data = response.data;
        appLog('SplashController: Profile fetch successful');
        appLog('SplashController: Response data: $data');
        
        if (data['status'] == 'success' && data['data'] != null) {
          final vendor = data['data'];
          
          // Extract verification info
          final verification = vendor['verification'];
          final kycStatus = verification?['kycStatus'] ?? 'pending';
          final isFullyVerified = verification?['isFullyVerified'] ?? false;
          final verificationSteps = verification?['verificationStepsCompleted'] as List? ?? [];
          
          appLog('SplashController: kycStatus=$kycStatus, isFullyVerified=$isFullyVerified');
          appLog('SplashController: verificationSteps=$verificationSteps');
          
          // Check if all onboarding steps are completed
          final hasBusinessInfo = verificationSteps.contains('business-information');
          final hasKycUpload = verificationSteps.contains('kyc-upload');
          final hasBankInfo = verificationSteps.contains('bank-info-setup');
          final allStepsCompleted = hasBusinessInfo && hasKycUpload && hasBankInfo;
          
          appLog('SplashController: allStepsCompleted=$allStepsCompleted');
          
          // Set vendor user data
          VendorUser.setUser(vendor);
          
          // Initialize orders store with business/outlet data
          await _initializeOrdersStore();
          
          // Mark onboarding as completed if tokens exist
          if (!MainStorage.getIsOnboarded) {
            MainStorage.saveOnboardingCompleted(true);
          }
          
          // Navigate based on verification status
          if (isFullyVerified || kycStatus == 'verified' || kycStatus == 'approved') {
            // Fully verified/approved - go to outlet selection
            appLog('SplashController: Vendor approved/verified - navigating to outlet selection');
            Get.offAllNamed(Routes.OUTLET_SELECTION);
          } else if (kycStatus == 'requested' && allStepsCompleted) {
            // Pending verification - all steps done, waiting for admin approval
            appLog('SplashController: Verification pending - navigating to application status');
            Get.offAllNamed(Routes.APPLICATION_STATUS);
          } else {
            // Incomplete onboarding or verification - needs to complete business documents
            appLog('SplashController: Verification incomplete - navigating to business docs');
            Get.offAllNamed(Routes.BUSINESS_DOCS);
          }
        } else {
          // Invalid response - redirect to auth
          appLog('SplashController: Invalid response format, navigating to auth');
          Get.offAllNamed(Routes.AUTH);
        }
      } else {
        // Failed to fetch profile - clear tokens and redirect to auth
        appLog('SplashController: Profile fetch failed with status ${response.statusCode}');
        ApiService.to.clearTokens();
        Get.offAllNamed(Routes.AUTH);
      }
    } catch (e, stackTrace) {
      appLog('SplashController: Error fetching profile: $e');
      appLog('SplashController: StackTrace: $stackTrace');
      // On error, clear tokens and redirect to auth
      ApiService.to.clearTokens();
      Get.offAllNamed(Routes.AUTH);
    }
  }

  /// Initialize orders store and fetch orders in background
  Future<void> _initializeOrdersStore() async {
    try {
      appLog('[SplashController] Initializing orders store...');
      
      // Get business profile first to extract businessId
      final businessResponse = await ApiService.to.get(ApiRoute.getVendorBusiness);
      
      appLog('[SplashController] Business API response status: ${businessResponse.statusCode}');
      
      if (businessResponse.statusCode == 200) {
        final businessData = businessResponse.data;
        
        if (businessData['status'] == 'success' && businessData['data'] != null) {
          final business = businessData['data'];
          final businessId = business['_id'];
          
          appLog('[SplashController] businessId extracted: $businessId');
          
          if (businessId != null) {
            // Initialize OutletsStore with businessId
            final outletsStore = OutletsStore.to;
            outletsStore.initialize(businessId);
            
            // Fetch outlets from /business/{businessId}/outlets (matching web implementation)
            appLog('[SplashController] Fetching outlets via OutletsStore...');
            await outletsStore.fetchOutlets(silentFetch: true);
            
            // Get HQ outlet from OutletsStore
            final outletId = outletsStore.hqOutletId;
            final hqOutlet = outletsStore.hqOutlet;
            
            if (outletId != null && hqOutlet != null) {
              appLog('[SplashController] outletId extracted: $outletId');
              appLog('[SplashController] Outlet name: ${hqOutlet['name']}');
              
              // Initialize OrdersStore with businessId and outletId
              final ordersStore = OrdersStore.to;
              ordersStore.initialize(businessId, outletId);
              
              // Store in VendorUser for future use
              VendorUser.businessId.value = businessId;
              VendorUser.outletId.value = outletId;
              
              appLog('[SplashController] Orders store initialized with businessId: $businessId, outletId: $outletId');
              
              // Fetch orders in background (don't await)
              ordersStore.fetchOrders(silentFetch: true);
              
              appLog('[SplashController] ✅ Outlets and orders store initialized successfully');
            } else {
              appLog('[SplashController] ❌ No HQ outlet found in OutletsStore');
            }
          } else {
            appLog('[SplashController] ❌ No businessId in business data');
          }
        } else {
          appLog('[SplashController] ❌ Invalid business response structure');
        }
      } else {
        appLog('[SplashController] ❌ Business API request failed with status: ${businessResponse.statusCode}');
      }
    } catch (e) {
      appLog('[SplashController] ⚠️ Failed to initialize orders store: $e');
      // Don't block navigation if orders fetch fails
    }
  }
}
