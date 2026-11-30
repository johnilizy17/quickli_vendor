import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../constants/color_constant.dart';
import '../../../services/api_service.dart';
import '../../../models/vendor_user.dart';
import '../../../store/earnings_store.dart';
import '../../../utils/app_logger.dart';

class RequestPayoutController extends GetxController {
  final _apiService = ApiService.to;
  final _earningsStore = EarningsStore.to;

  final amountController = TextEditingController();
  final isLoading = false.obs;
  final isValidAmount = false.obs;
  final isRefreshing = false.obs;

  double get withdrawableBalance => _earningsStore.withdrawableBalance.value;

  @override
  void onInit() {
    super.onInit();
    // Listen to amount changes for validation
    amountController.addListener(_validateAmount);
    // Refresh balance when modal opens
    refreshBalance();
  }

  Future<void> refreshBalance() async {
    if (isRefreshing.value) return;
    
    try {
      isRefreshing.value = true;
      await _earningsStore.refreshEarnings();
    } catch (e) {
      appLog('[RequestPayoutController] Error refreshing balance: $e');
    } finally {
      isRefreshing.value = false;
    }
  }

  void _validateAmount() {
    final text = amountController.text.replaceAll(',', '');
    if (text.isEmpty) {
      isValidAmount.value = false;
      return;
    }

    final amount = double.tryParse(text) ?? 0;
    isValidAmount.value = amount > 0 && amount <= withdrawableBalance;
  }

  Future<void> requestPayout() async {
    final text = amountController.text.replaceAll(',', '');
    final amount = double.tryParse(text);

    if (amount == null || amount <= 0) {
      Get.snackbar(
        'Invalid Amount',
        'Please enter a valid amount',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: ColorConstant.red.withOpacity(0.1),
        colorText: ColorConstant.red,
      );
      return;
    }

    // Refresh balance before validation
    await refreshBalance();

    if (amount > withdrawableBalance) {
      Get.snackbar(
        'Insufficient Balance',
        'Amount cannot exceed your withdrawable balance of ₦${_formatAmount(withdrawableBalance)}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: ColorConstant.red.withOpacity(0.1),
        colorText: ColorConstant.red,
      );
      return;
    }

    try {
      isLoading.value = true;

      final businessId = VendorUser.businessId.value;
      final outletId = VendorUser.outletId.value;

      if (businessId.isEmpty || outletId.isEmpty) {
        throw Exception('Business or outlet information not available');
      }

      // Call API to request payout
      final response = await _apiService.post(
        '/business/$businessId/outlets/$outletId/earnings/withdraw',
        data: {
          'amount': amount,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        Get.back(); // Close modal

        Get.snackbar(
          'Success',
          'Payout request submitted successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: ColorConstant.green.withOpacity(0.1),
          colorText: ColorConstant.green,
          duration: const Duration(seconds: 3),
        );

        // Refresh earnings data
        await _earningsStore.refreshEarnings();
      }
    } catch (e) {
      appLog('[RequestPayoutController] Error requesting payout: $e');
      Get.snackbar(
        'Error',
        'Failed to request payout. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: ColorConstant.red.withOpacity(0.1),
        colorText: ColorConstant.red,
      );
    } finally {
      isLoading.value = false;
    }
  }

  String _formatAmount(double amount) {
    return amount.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
  }

  void setMaxAmount() {
    final formattedAmount = withdrawableBalance.toStringAsFixed(0);
    amountController.text = formattedAmount;
  }

  @override
  void onClose() {
    amountController.removeListener(_validateAmount);
    amountController.dispose();
    super.onClose();
  }
}
