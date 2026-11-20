import 'package:get/get.dart';
import '../../../services/api_service.dart';
import '../../../models/vendor_user.dart';
import '../../../utils/app_logger.dart';
import '../../../routes/app_pages.dart';

class EarningsBankAccountController extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();

  // Loading states
  final isLoading = false.obs;
  
  // Bank account data
  final bankAccountData = Rxn<Map<String, dynamic>>();
  
  // Bank details
  final bankName = ''.obs;
  final accountName = ''.obs;
  final accountNumber = ''.obs;
  final isVerified = false.obs;
  final bankLogo = ''.obs;
  final bankCode = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadBankAccount();
  }

  Future<void> loadBankAccount() async {
    try {
      isLoading.value = true;
      
      final businessId = VendorUser.businessId.value;
      
      if (businessId.isEmpty) {
        appLog('[EarningsBankAccountController] Missing businessId');
        return;
      }
      
      // Fetch business details using the vendor business endpoint
      // The API automatically returns the business for the authenticated vendor
      final response = await _apiService.get('/business');
      
      if (response.statusCode == 200 && response.data != null) {
        final business = response.data['data'];
        
        // Get bank account from business bankInfo
        final bankInfo = business['bankInfo'];
        if (bankInfo != null && bankInfo is Map && bankInfo.isNotEmpty) {
          bankAccountData.value = Map<String, dynamic>.from(bankInfo);
          _updateFromData(bankAccountData.value!);
          appLog('[EarningsBankAccountController] Bank account loaded successfully');
        } else {
          // No bank account set up yet
          appLog('[EarningsBankAccountController] No bank account found');
        }
      }
      
    } catch (e) {
      appLog('[EarningsBankAccountController] Error loading bank account: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void _updateFromData(Map<String, dynamic> data) {
    bankName.value = data['bankName']?.toString() ?? '';
    accountName.value = data['accountName']?.toString() ?? '';
    accountNumber.value = data['accountNumber']?.toString() ?? '';
    isVerified.value = data['verified'] ?? true; // Assume verified if it exists in bankInfo
    bankLogo.value = data['bankLogo']?.toString() ?? '';
    bankCode.value = data['bankCode']?.toString() ?? '';
  }

  String get maskedAccountNumber {
    if (accountNumber.value.length < 4) return accountNumber.value;
    final lastFour = accountNumber.value.substring(accountNumber.value.length - 4);
    return '••••••$lastFour';
  }

  void changeBankDetails() {
    Get.toNamed(Routes.CHANGE_BANK_DETAILS);
  }

  Future<void> refreshBankAccount() async {
    await loadBankAccount();
  }
}
