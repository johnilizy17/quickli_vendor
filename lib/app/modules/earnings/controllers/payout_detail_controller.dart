import 'package:get/get.dart';
import '../../../constants/api_route.dart';
import '../../../services/api_service.dart';
import '../../../store/earnings_store.dart';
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

      final businessId = EarningsStore.to.businessId.value;
      final outletId = EarningsStore.to.outletId.value;

      if (businessId.isEmpty || outletId.isEmpty) {
        appLog('[PayoutDetailController] Missing businessId or outletId');
        return;
      }

      final now = DateTime.now();
      final startDate = DateTime(now.year, now.month, 1);
      final endDate = DateTime(now.year, now.month, now.day, 23, 59, 59, 999);

      final response = await _apiService.get(
        ApiRoute.outletCommissionDetail(businessId, outletId),
        queryParameters: {
          'startDate': startDate.toUtc().toIso8601String(),
          'endDate': endDate.toUtc().toIso8601String(),
        },
      );

      final payload = response.data is Map
          ? Map<String, dynamic>.from(response.data as Map)
          : <String, dynamic>{};
      final data = payload['data'] is Map
          ? Map<String, dynamic>.from(payload['data'] as Map)
          : <String, dynamic>{};

      payoutData.value = data;
      _updateFromData(data);
    } catch (e) {
      appLog('[PayoutDetailController] Error loading payout detail: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void _updateFromData(Map<String, dynamic> data) {
    dateRange.value = data['dateRange'] ?? '';
    grossRevenue.value = _toDouble(data['grossRevenue']);

    final deductions = _asMap(data['deductions']);
    platformFee.value = _toDouble(deductions['platformFee']);
    platformFeePercentage.value = _toDouble(
      deductions['platformFeePercentage'],
    );
    paymentProcessingFee.value = _toDouble(deductions['paymentProcessing']);
    paymentProcessingPercentage.value = _toDouble(
      deductions['paymentProcessingPercentage'],
    );
    logisticsCoordination.value = _toDouble(
      deductions['logisticsCoordination'],
    );
    logisticsCoordinationPercentage.value = _toDouble(
      deductions['logisticsCoordinationPercentage'],
    );
    totalDeductions.value = _toDouble(deductions['total']);

    netToVendor.value = _toDouble(data['netToVendor']);

    final refunds = _asMap(data['refunds']);
    totalRefundsDeducted.value = _toDouble(refunds['totalRefundsDeducted']);
    refundCount.value = _toInt(refunds['refundCount']);

    final lineItems = refunds['lineItems'];
    if (lineItems is List) {
      refundLineItems.value = lineItems
          .whereType<Map>()
          .map((item) => _mapRefundLineItem(item))
          .toList();
    } else {
      refundLineItems.clear();
    }
  }

  Map<String, dynamic> _asMap(dynamic value) {
    return value is Map ? Map<String, dynamic>.from(value) : {};
  }

  double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0.0;
  }

  int _toInt(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  Map<String, dynamic> _mapRefundLineItem(Map item) {
    final refund = Map<String, dynamic>.from(item);
    final orderId = refund['orderId']?.toString() ?? '';
    refund['orderId'] = orderId.startsWith('#') ? orderId : '#$orderId';
    refund['amount'] = _toDouble(refund['amount']);

    final rawDate = refund['date'];
    if (rawDate is String && rawDate.isNotEmpty) {
      final parsedDate = DateTime.tryParse(rawDate);
      if (parsedDate != null) {
        const months = [
          'Jan',
          'Feb',
          'Mar',
          'Apr',
          'May',
          'Jun',
          'Jul',
          'Aug',
          'Sep',
          'Oct',
          'Nov',
          'Dec',
        ];
        refund['date'] =
            '${months[parsedDate.month - 1]} ${parsedDate.day}, ${parsedDate.year}';
      }
    }

    return refund;
  }

  String formatAmount(double amount) {
    return amount
        .toStringAsFixed(0)
        .replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );
  }

  void viewRefundDetail(Map<String, dynamic> refund) {
    // TODO: Navigate to refund detail page or show details
    appLog('[PayoutDetailController] View refund: ${refund['orderId']}');
  }
}
