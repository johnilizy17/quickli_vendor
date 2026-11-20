import 'package:get/get.dart';
import '../../../store/earnings_store.dart';

class TransactionHistoryController extends GetxController {
  // Get store instance
  EarningsStore get _earningsStore => EarningsStore.to;

  // Use store's observable data
  RxList<Map<String, dynamic>> get transactions => _earningsStore.transactions;
  RxBool get isLoading => _earningsStore.isLoading;
  RxBool get isRefreshing => _earningsStore.isRefreshing;
  RxInt get currentPage => _earningsStore.currentPage;
  RxInt get totalPages => _earningsStore.totalPages;
  RxBool get hasMore => _earningsStore.hasMore;

  final isLoadingMore = false.obs;

  @override
  void onInit() {
    super.onInit();
    // Data already loaded by WrapperController or EarningsController
  }

  Future<void> refreshTransactions() async {
    await _earningsStore.refreshEarnings();
  }

  Future<void> loadMoreTransactions() async {
    if (isLoadingMore.value || !hasMore.value) return;
    
    isLoadingMore.value = true;
    await _earningsStore.loadMoreTransactions();
    isLoadingMore.value = false;
  }

  String formatAmount(double amount) {
    return _earningsStore.formatAmount(amount);
  }

  void viewTransactionDetail(Map<String, dynamic> transaction) {
    // Navigate to transaction detail page with transaction data
    Get.toNamed('/earnings/transaction-detail', arguments: transaction);
  }
}
