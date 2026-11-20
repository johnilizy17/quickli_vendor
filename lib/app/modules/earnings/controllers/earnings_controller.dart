import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../store/earnings_store.dart';
import '../views/request_payout_view.dart';
import '../controllers/request_payout_controller.dart';

class EarningsController extends GetxController {
  // Get store instance
  EarningsStore get _earningsStore => EarningsStore.to;

  // Use store's observable data
  RxDouble get totalEarnings => _earningsStore.totalEarnings;
  RxDouble get pendingPayout => _earningsStore.pendingPayout;
  RxDouble get referralEarnings => _earningsStore.referralEarnings;
  RxDouble get withdrawableBalance => _earningsStore.withdrawableBalance;
  RxList<Map<String, dynamic>> get transactions => _earningsStore.transactions;
  RxBool get isLoading => _earningsStore.isLoading;
  RxBool get isRefreshing => _earningsStore.isRefreshing;
  RxInt get currentPage => _earningsStore.currentPage;
  RxInt get totalPages => _earningsStore.totalPages;
  RxBool get hasMore => _earningsStore.hasMore;

  @override
  void onInit() {
    super.onInit();
    // Load from store (uses cache if available)
    _earningsStore.loadEarnings();
  }

  Future<void> refreshEarnings() async {
    await _earningsStore.refreshEarnings();
  }

  Future<void> loadMoreTransactions() async {
    await _earningsStore.loadMoreTransactions();
  }

  void requestPayout() {
    // Create controller instance
    Get.put(RequestPayoutController());
    
    // Show bottom sheet modal
    Get.bottomSheet(
      const RequestPayoutView(),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      enableDrag: true,
      isDismissible: true,
    );
  }

  void goToPayoutDetails() {
    Get.toNamed('/earnings/payout-detail');
  }

  void goToBankAccount() {
    Get.toNamed('/earnings/bank-account');
  }

  void viewAllTransactions() {
    Get.toNamed('/earnings/transactions');
  }

  String formatAmount(double amount) {
    return _earningsStore.formatAmount(amount);
  }
}
