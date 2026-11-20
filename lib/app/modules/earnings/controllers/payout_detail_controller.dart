import 'package:get/get.dart';
import '../../../services/api_service.dart';
import '../../../utils/app_logger.dart';

class PayoutDetailController extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();

  // Loading states
  final isLoading = false.obs;
  
  // Payout detail data
  final payoutData = Rxn<Map<String, dynamic>>();
  
  // Date range
  final dateRange = ''.obs;
  
  // Commission breakdown
  final grossRevenue = 0.0.obs;
  final platformFee = 0.0.obs;
  final platformFeePercentage = 0.0.obs;
  final paymentProcessingFee = 0.0.obs;
  final paymentProcessingPercentage = 0.0.obs;
  final logisticsCoordination = 0.0.obs;
  final logisticsCoordinationPercentage = 0.0.obs;
  final totalDeductions = 0.0.obs;
  final netToVendor = 0.0.obs;
  
  // Refund deduction
  final totalRefundsDeducted = 0.0.obs;
  final refundCount = 0.obs;
  final refundLineItems = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadPayoutDetail();
  }

  Future<void> loadPayoutDetail() async {
    try {
      isLoading.value = true;
      
      // TODO: Replace with actual API call
      // For now, using mock data structure
      await Future.delayed(const Duration(milliseconds: 500));
      
      // Mock data based on design
      payoutData.value = {
        'dateRange': 'SEP 2-8, 2026',
        'grossRevenue': 231780,
        'deductions': {
          'platformFee': 18542,
          'platformFeePercentage': 8.0,
          'platformFeeDescription': 'Covers platform maintenance, customer support, marketing, and order management.',
          'paymentProcessing': 3477,
          'paymentProcessingPercentage': 1.5,
          'logisticsCoordination': 1159,
          'logisticsCoordinationPercentage': 0.5,
          'total': 23178,
        },
        'netToVendor': 208602,
        'refunds': {
          'totalRefundsDeducted': 6280,
          'refundCount': 3,
          'lineItems': [
            {
              'orderId': '#QL-48291',
              'reason': 'Item missing',
              'date': 'Sep 4, 2026',
              'amount': 3200,
            },
            {
              'orderId': '#QL-48156',
              'reason': 'Wrong order',
              'date': 'Sep 3, 2026',
              'amount': 1890,
            },
            {
              'orderId': '#QL-47923',
              'reason': 'Quality complaint',
              'date': 'Sep 2, 2026',
              'amount': 1190,
            },
          ],
        },
      };
      
      // Update observables
      _updateFromData(payoutData.value!);
      
    } catch (e) {
      appLog('[PayoutDetailController] Error loading payout detail: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void _updateFromData(Map<String, dynamic> data) {
    dateRange.value = data['dateRange'] ?? '';
    grossRevenue.value = (data['grossRevenue'] ?? 0).toDouble();
    
    final deductions = data['deductions'] as Map<String, dynamic>?;
    if (deductions != null) {
      platformFee.value = (deductions['platformFee'] ?? 0).toDouble();
      platformFeePercentage.value = (deductions['platformFeePercentage'] ?? 0).toDouble();
      paymentProcessingFee.value = (deductions['paymentProcessing'] ?? 0).toDouble();
      paymentProcessingPercentage.value = (deductions['paymentProcessingPercentage'] ?? 0).toDouble();
      logisticsCoordination.value = (deductions['logisticsCoordination'] ?? 0).toDouble();
      logisticsCoordinationPercentage.value = (deductions['logisticsCoordinationPercentage'] ?? 0).toDouble();
      totalDeductions.value = (deductions['total'] ?? 0).toDouble();
    }
    
    netToVendor.value = (data['netToVendor'] ?? 0).toDouble();
    
    final refunds = data['refunds'] as Map<String, dynamic>?;
    if (refunds != null) {
      totalRefundsDeducted.value = (refunds['totalRefundsDeducted'] ?? 0).toDouble();
      refundCount.value = refunds['refundCount'] ?? 0;
      
      if (refunds['lineItems'] != null) {
        refundLineItems.value = List<Map<String, dynamic>>.from(refunds['lineItems']);
      }
    }
  }

  String formatAmount(double amount) {
    return amount.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
  }

  void viewRefundDetail(Map<String, dynamic> refund) {
    // TODO: Navigate to refund detail page or show details
    appLog('[PayoutDetailController] View refund: ${refund['orderId']}');
  }
}
