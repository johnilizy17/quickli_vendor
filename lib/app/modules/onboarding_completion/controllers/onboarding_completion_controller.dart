import 'package:get/get.dart';
import '../../../services/api_service.dart';
import '../../../store/outlets_store.dart';
import '../../../store/products_store.dart';
import '../../../utils/app_logger.dart';

class OnboardingCompletionController extends GetxController {
  final _apiService = ApiService.to;
  
  // Current step (0: Agreement, 1: Products, 2: Hours)
  final currentStep = 0.obs;
  final totalSteps = 3;
  
  // Step completion status
  final agreementSigned = false.obs;
  final productsAdded = 0.obs;
  final hoursConfigured = false.obs;
  
  // Loading states
  final isLoading = false.obs;
  final isSigning = false.obs;
  
  // Contract data
  final contractText = ''.obs;
  final businessId = ''.obs;
  
  @override
  void onInit() {
    super.onInit();
    _checkCompletionStatus();
  }
  
  // Check which steps are already completed
  Future<void> _checkCompletionStatus() async {
    try {
      isLoading.value = true;
      
      // Fetch business profile to check contract + hours status
      final response = await _apiService.get('/business');
      if (response.statusCode == 200) {
        final data = response.data;
        if (data['status'] == 'success' && data['data'] != null) {
          final business = data['data'];
          businessId.value = business['_id'] ?? '';
          
          // Check contract
          final contract = business['contract'];
          agreementSigned.value = contract != null && contract['signed'] == true;
          
          // Check operating hours - openingHours is a List<{ day, open, close }>
          final outlet = OutletsStore.to.selectedOutlet.value;
          final hours = outlet?['openingHours'] ?? outlet?['operatingHours'];
          hoursConfigured.value = hours is List && hours.isNotEmpty;
        }
      }

      // Get product count from ProductsStore — it fetches from the real endpoint
      await _syncProductCount();
      
      appLog('OnboardingCompletionController: Status loaded - Agreement: ${agreementSigned.value}, Products: ${productsAdded.value}, Hours: ${hoursConfigured.value}');
    } catch (e) {
      appLog('OnboardingCompletionController: Error checking status: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _syncProductCount() async {
    try {
      final store = ProductsStore.to;
      // Load products if not already loaded
      await store.loadProducts();
      productsAdded.value = store.allProductsCount.value;
      appLog('OnboardingCompletionController: Product count from store: ${productsAdded.value}');
    } catch (e) {
      appLog('OnboardingCompletionController: Could not read ProductsStore: $e');
    }
  }
  
  // Refresh status from API
  Future<void> refreshStatus() async {
    await _checkCompletionStatus();
  }
  
  // Calculate completion percentage
  int get completionPercentage {
    int completed = 0;
    if (agreementSigned.value) completed++;
    if (productsAdded.value >= 5) completed++;
    if (hoursConfigured.value) completed++;
    return ((completed / totalSteps) * 100).round();
  }
  
  // Get completion text
  String get completionText {
    int completed = 0;
    if (agreementSigned.value) completed++;
    if (productsAdded.value >= 5) completed++;
    if (hoursConfigured.value) completed++;
    return '$completed / $totalSteps required tasks done';
  }
  
  // Navigate to next step
  void nextStep() {
    if (currentStep.value < totalSteps - 1) {
      currentStep.value++;
    }
  }
  
  // Navigate to previous step
  void previousStep() {
    if (currentStep.value > 0) {
      currentStep.value--;
    }
  }
  
  // Go to specific step
  void goToStep(int step) {
    if (step >= 0 && step < totalSteps) {
      currentStep.value = step;
    }
  }
  
  // Sign contract
  Future<void> signContract() async {
    try {
      isSigning.value = true;
      
      if (businessId.value.isEmpty) {
        Get.snackbar('Error', 'Business ID not found. Please try again.');
        isSigning.value = false;
        return;
      }
      
      appLog('OnboardingCompletionController: Accepting vendor agreement for business: ${businessId.value}');
      
      final response = await _apiService.post(
        '/business/accept-vendor-agreement',
        data: {
          'businessId': businessId.value,
        },
      );
      
      appLog('OnboardingCompletionController: Accept agreement response: ${response.statusCode} - ${response.data}');
      
      if (response.statusCode == 200) {
        agreementSigned.value = true;
        Get.snackbar(
          'Success',
          'Vendor agreement accepted successfully',
          snackPosition: SnackPosition.BOTTOM,
        );
      } else {
        final errorMsg = response.data['message'] ?? 'Failed to accept agreement';
        Get.snackbar('Error', errorMsg, snackPosition: SnackPosition.BOTTOM);
      }
      
      isSigning.value = false;
    } catch (e) {
      isSigning.value = false;
      appLog('OnboardingCompletionController: Error accepting agreement: $e');
      Get.snackbar(
        'Error',
        'Failed to accept agreement. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
  
  // Skip to add products
  void skipToProducts() {
    Get.toNamed('/products/add');
  }
  
  // Skip to operating hours
  void skipToHours() {
    Get.toNamed('/business-profile/operating-hours');
  }
  
  // Complete onboarding
  void completeOnboarding() {
    if (agreementSigned.value && productsAdded.value >= 5 && hoursConfigured.value) {
      Get.offAllNamed('/wrapper');
    } else {
      Get.snackbar('Incomplete', 'Please complete all required steps');
    }
  }
}
