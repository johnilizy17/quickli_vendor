import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../services/api_service.dart';
import '../../../models/vendor_user.dart';
import '../../../utils/app_logger.dart';
import '../../../constants/api_route.dart';
import '../../../constants/color_constant.dart';
import 'bank_account_controller.dart' as earnings_bank;

class ChangeBankController extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();

  // Controllers
  final accountNumberController = TextEditingController();

  // Observable fields
  final accountNumber = ''.obs;
  final selectedBank = ''.obs;
  final accountName = ''.obs;
  final isVerifying = false.obs;
  final isSaving = false.obs;
  final isLoading = false.obs;
  final searchQuery = ''.obs;

  // Computed properties
  String get selectedBankName => selectedBank.value;
  bool get canSave => selectedBank.value.isNotEmpty &&
      accountNumber.value.length == 10 &&
      accountName.value.isNotEmpty &&
      !isSaving.value;

  // Nigerian banks list with codes (same as auth controller)
  final Map<String, String> bankCodeMap = {
    'Access Bank': '044',
    'Access Bank (Diamond)': '063',
    'Citibank Nigeria': '023',
    'Ecobank Nigeria': '050',
    'Fidelity Bank': '070',
    'First Bank of Nigeria': '011',
    'First City Monument Bank (FCMB)': '214',
    'Globus Bank': '00103',
    'Guaranty Trust Bank (GTBank)': '058',
    'Heritage Bank': '030',
    'Jaiz Bank': '301',
    'Keystone Bank': '082',
    'Kuda Bank': '50211',
    'Moniepoint': '50515',
    'Opay': '999992',
    'PalmPay': '999991',
    'Parallex Bank': '526',
    'Polaris Bank': '076',
    'Providus Bank': '101',
    'Stanbic IBTC Bank': '221',
    'Standard Chartered Bank': '068',
    'Sterling Bank': '232',
    'SunTrust Bank': '100',
    'Titan Trust Bank': '102',
    'Union Bank of Nigeria': '032',
    'United Bank for Africa (UBA)': '033',
    'Unity Bank': '215',
    'Wema Bank': '035',
    'Zenith Bank': '057',
  };

  // Get bank list from map keys
  List<String> get banks => bankCodeMap.keys.toList()..sort();
  
  // Get filtered banks based on search
  List<String> get filteredBanks {
    if (searchQuery.value.isEmpty) {
      return banks;
    }
    return banks
        .where((bank) =>
            bank.toLowerCase().contains(searchQuery.value.toLowerCase()))
        .toList();
  }

  @override
  void onInit() {
    super.onInit();
    loadCurrentBankDetails();
  }

  @override
  void onClose() {
    accountNumberController.dispose();
    super.onClose();
  }

  Future<void> loadCurrentBankDetails() async {
    try {
      isLoading.value = true;
      appLog('[ChangeBankController] Loading current bank details...');
      
      final response = await _apiService.get('/business');
      
      if (response.statusCode == 200 && response.data != null) {
        final business = response.data['data'];
        final bankInfo = business['bankInfo'];
        
        if (bankInfo != null && bankInfo is Map) {
          final loadedAccountNumber =
              bankInfo['accountNumber']?.toString() ?? '';
          accountNumberController.text = loadedAccountNumber;
          accountNumber.value = loadedAccountNumber;
          selectedBank.value = bankInfo['bankName']?.toString() ?? '';
          accountName.value = bankInfo['accountName']?.toString() ?? '';
          
          appLog('[ChangeBankController] Loaded current bank details');
        }
      }
    } catch (e) {
      appLog('[ChangeBankController] Error loading bank details: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> verifyAccountNumber(String value) async {
    accountNumber.value = value;

    if (value.length == 10 && selectedBank.value.isNotEmpty) {
      isVerifying.value = true;
      accountName.value = '';

      try {
        final bankCode = bankCodeMap[selectedBank.value];
        
        if (bankCode == null) {
          throw Exception('Bank code not found');
        }

        appLog(
          '[ChangeBankController] Verifying account ending ${value.substring(6)} with bank code: $bankCode',
        );

        final response = await _apiService.post(
          ApiRoute.resolveBankAccount,
          data: {
            'account_number': value,
            'bank_code': bankCode,
          },
        );

        if (response.statusCode == 200 && response.data != null) {
          final data = response.data['data'];
          if (data != null && data['account_name'] != null) {
            accountName.value = data['account_name'].toString();
            appLog('[ChangeBankController] ✅ Account verified: ${accountName.value}');
          } else {
            throw Exception('Invalid response format');
          }
        } else {
          throw Exception('Verification failed');
        }
      } catch (e) {
        appLog('[ChangeBankController] ❌ Verification error: $e');
        Get.snackbar(
          'Verification Failed',
          'Could not verify account number. Please check and try again.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      } finally {
        isVerifying.value = false;
      }
    } else {
      accountName.value = '';
    }
  }

  void _showSaveError(String message) {
    Get.snackbar(
      'Error',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red,
      colorText: Colors.white,
    );
  }

  bool _validateBeforeSave() {
    if (selectedBank.value.isEmpty) {
      _showSaveError('Please select a bank');
      return false;
    }

    if (accountNumber.value.length != 10) {
      _showSaveError('Please enter a 10-digit account number');
      return false;
    }

    if (accountName.value.isEmpty) {
      _showSaveError('Please wait for account verification');
      return false;
    }

    return true;
  }

  Future<void> saveBankDetails() async {
    if (isSaving.value || !_validateBeforeSave()) return;

    isSaving.value = true;
    Get.dialog(
      PopScope(
        canPop: false,
        child: Center(
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(ColorConstant.brandColor),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Updating bank details...',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
      barrierDismissible: false,
    );

    try {
      final businessId = VendorUser.businessId.value;
      if (businessId.isEmpty) {
        throw Exception('Business ID not found');
      }

      final resolvedAccountNumber = accountNumber.value.trim();
      if (resolvedAccountNumber.length != 10) {
        throw Exception('Please enter a 10-digit account number');
      }

      final data = {
        'businessId': businessId,
        'accountName': accountName.value,
        'accountNumber': resolvedAccountNumber,
        'bankName': selectedBank.value,
        'bankCode': bankCodeMap[selectedBank.value] ?? '',
      };

      appLog(
        '[ChangeBankController] Updating bank details for ${selectedBank.value} ending ${resolvedAccountNumber.substring(6)}',
      );

      final response = await _apiService.post(
        ApiRoute.setupBankDetails,
        data: data,
      );

      final responseData = response.data;
      final isSuccess =
          (response.statusCode == 200 || response.statusCode == 201) &&
          responseData is Map &&
          responseData['status'] == 'success';

      if (!isSuccess) {
        final message = responseData is Map
            ? responseData['message']?.toString()
            : null;
        throw Exception(message ?? 'Failed to update bank details');
      }

      Get.back();

      try {
        await Get.find<
          earnings_bank.EarningsBankAccountController
        >().refreshBankAccount();
      } catch (e) {
        appLog('[ChangeBankController] Could not refresh parent controller: $e');
      }

      Get.back();
      Get.snackbar(
        'Success',
        'Bank details updated successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      appLog('[ChangeBankController] Error saving: $e');
      Get.back();
      Get.snackbar(
        'Error',
        'Failed to update bank details: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isSaving.value = false;
    }
  }

  void showBankSelectionDialog() {
    searchQuery.value = '';
    
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Container(
          height: 600,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Select your bank',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Get.back(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              // Search field
              TextField(
                onChanged: (value) => searchQuery.value = value,
                decoration: InputDecoration(
                  hintText: 'Search for your bank...',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              
              // Bank list
              Expanded(
                child: Obx(() {
                  final filtered = filteredBanks;
                  
                  if (filtered.isEmpty) {
                    return const Center(
                      child: Text('No banks found'),
                    );
                  }
                  
                  return ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final bank = filtered[index];
                      final isSelected = bank == selectedBank.value;
                      
                      return ListTile(
                        leading: const Icon(Icons.account_balance),
                        title: Text(bank),
                        trailing: isSelected
                            ? const Icon(Icons.check_circle, color: Colors.blue)
                            : null,
                        onTap: () {
                          selectedBank.value = bank;
                          Get.back();
                          
                          // Re-verify account if number already entered
                          if (accountNumber.value.length == 10) {
                            verifyAccountNumber(accountNumber.value);
                          }
                        },
                      );
                    },
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
