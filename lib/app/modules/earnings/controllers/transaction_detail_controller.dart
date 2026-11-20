import 'package:get/get.dart';
import '../../../services/api_service.dart';
import '../../../utils/app_logger.dart';

class TransactionDetailController extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();

  // Loading states
  final isLoading = false.obs;
  
  // Transaction data
  final transactionData = Rxn<Map<String, dynamic>>();
  
  // Transaction details
  final transactionId = ''.obs;
  final status = ''.obs; // processing, paid, failed, on_hold, pending
  final amount = 0.0.obs;
  final payoutAmount = 0.0.obs;
  final period = ''.obs;
  final transferInitiatedDate = ''.obs;
  final transactionReference = ''.obs;
  final bankName = ''.obs;
  final bankAccountNumber = ''.obs;
  
  // Status info
  final statusTitle = ''.obs;
  final statusMessage = ''.obs;
  final statusDate = ''.obs;
  
  // Breakdown
  final grossSales = 0.0.obs;
  final platformFee = 0.0.obs;
  final refundDeductions = 0.0.obs;
  final netPayout = 0.0.obs;
  
  // Failed payout - Steps to resolve
  final resolutionSteps = <String>[].obs;
  
  // On Hold - Document checklist
  final documentChecklist = <Map<String, dynamic>>[].obs;
  final estimatedRelease = ''.obs;

  @override
  void onInit() {
    super.onInit();
    
    // Get transaction ID from arguments
    if (Get.arguments != null) {
      transactionData.value = Get.arguments as Map<String, dynamic>;
      _updateFromData(transactionData.value!);
    }
    
    loadTransactionDetail();
  }

  Future<void> loadTransactionDetail() async {
    try {
      isLoading.value = true;
      
      // TODO: Replace with actual API call
      await Future.delayed(const Duration(milliseconds: 500));
      
      // Mock data will be replaced by API
      if (transactionData.value != null) {
        _updateFromData(transactionData.value!);
      }
      
    } catch (e) {
      appLog('[TransactionDetailController] Error loading transaction detail: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void _updateFromData(Map<String, dynamic> data) {
    transactionId.value = data['_id'] ?? '';
    status.value = data['status'] ?? 'pending';
    amount.value = (data['amount'] ?? 0).toDouble();
    payoutAmount.value = (data['netAmount'] ?? data['amount'] ?? 0).toDouble();
    period.value = data['period'] ?? '';
    transferInitiatedDate.value = data['transferInitiatedDate'] ?? '';
    transactionReference.value = data['reference'] ?? '';
    bankName.value = data['bankName'] ?? 'GTBank';
    bankAccountNumber.value = data['bankAccountNumber'] ?? '•••• 4821';
    
    // Breakdown
    grossSales.value = (data['grossSales'] ?? 209450).toDouble();
    platformFee.value = (data['platformFee'] ?? 18850).toDouble();
    refundDeductions.value = (data['refundDeductions'] ?? 6280).toDouble();
    netPayout.value = (data['netPayout'] ?? 184320).toDouble();
    
    // Update status info based on status
    _updateStatusInfo();
  }

  void _updateStatusInfo() {
    switch (status.value.toLowerCase()) {
      case 'processing':
        statusTitle.value = 'Processing';
        statusMessage.value = 'Expected today — bank transfer initiated';
        statusDate.value = 'Sep 9, 2026 at 10:14 AM';
        break;
      case 'paid':
      case 'success':
        statusTitle.value = 'Paid';
        statusMessage.value = '';
        statusDate.value = 'Sep 2, 2026 at 14:33';
        break;
      case 'failed':
        statusTitle.value = 'Payment Failed';
        statusMessage.value = 'Bank account verification expired';
        resolutionSteps.value = [
          'Update your bank account details below',
          'Allow 24 hours for re-verification',
          'Payout will retry automatically after verification',
        ];
        break;
      case 'on_hold':
        statusTitle.value = 'On Hold';
        statusMessage.value = 'Pending compliance document review';
        estimatedRelease.value = 'Est. release: 3-5 business days';
        documentChecklist.value = [
          {'title': 'CAC Certificate', 'status': 'completed'},
          {'title': 'Tax Identification Number', 'status': 'completed'},
          {'title': 'Proof of Business Address', 'status': 'required'},
        ];
        break;
      case 'pending':
      default:
        statusTitle.value = 'Pending Processing';
        statusMessage.value = 'Expected by Sep 5, 2026';
        break;
    }
  }

  String formatAmount(double amount) {
    return amount.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
  }

  void downloadReceipt() {
    // TODO: Implement download receipt
    appLog('[TransactionDetailController] Download receipt');
    Get.snackbar(
      'Success',
      'Receipt downloaded successfully',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void updateBankAccount() {
    // TODO: Navigate to update bank account
    appLog('[TransactionDetailController] Update bank account');
    Get.toNamed('/earnings/bank-account');
  }

  void contactSupport() {
    // TODO: Navigate to support
    appLog('[TransactionDetailController] Contact support');
    Get.snackbar(
      'Support',
      'Opening support chat...',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void viewComplianceStatus() {
    // TODO: Navigate to compliance status
    appLog('[TransactionDetailController] View compliance status');
    Get.snackbar(
      'Compliance',
      'Opening compliance status...',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  Future<void> refreshTransaction() async {
    await loadTransactionDetail();
  }
}
