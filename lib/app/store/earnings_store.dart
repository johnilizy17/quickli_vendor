import 'package:get/get.dart';
import '../models/vendor_user.dart';
import '../services/api_service.dart';
import '../utils/app_logger.dart';

/// Global reactive store for earnings - Redux pattern
/// Avoids loading screens by caching data and updating in background
class EarningsStore extends GetxController {
  static EarningsStore get to => Get.find<EarningsStore>();

  final ApiService _apiService = Get.find<ApiService>();

  // State - Earnings stats
  final totalEarnings = 0.0.obs;
  final pendingPayout = 0.0.obs;
  final referralEarnings = 0.0.obs;
  final withdrawableBalance = 0.0.obs;

  // State - Transactions
  final transactions = <Map<String, dynamic>>[].obs;
  final currentPage = 1.obs;
  final totalPages = 1.obs;
  final hasMore = false.obs;

  // Loading states
  final isLoading = false.obs;
  final isRefreshing = false.obs;
  final error = Rxn<String>();
  final lastFetchTime = Rxn<DateTime>();

  // Business info
  final businessId = ''.obs;
  final outletId = ''.obs;

  // Cache duration - 5 minutes for earnings (updates less frequently)
  static const _cacheDuration = Duration(minutes: 5);

  /// Check if cached data is stale
  bool get isDataStale {
    if (lastFetchTime.value == null) return true;
    return DateTime.now().difference(lastFetchTime.value!) >= _cacheDuration;
  }

  /// Initialize store with business and outlet IDs
  void initialize(String bid, String oid) {
    businessId.value = bid;
    outletId.value = oid;
    appLog('[EarningsStore] Initialized with businessId: $bid, outletId: $oid');
  }

  /// Load earnings - uses cache if available and fresh
  Future<void> loadEarnings({bool forceRefresh = false}) async {
    // If we have cached data and it's fresh, return it
    if (!forceRefresh && !isDataStale && totalEarnings.value > 0) {
      appLog('[EarningsStore] Using cached data');
      return;
    }

    // If we have cached data, refresh in background (no loading indicator)
    if (totalEarnings.value > 0) {
      isRefreshing.value = true;
    } else {
      isLoading.value = true;
    }

    try {
      if (businessId.value.isEmpty || outletId.value.isEmpty) {
        appLog('[EarningsStore] Missing businessId or outletId');
        return;
      }

      // Fetch earnings stats and transactions in parallel
      await Future.wait([
        _fetchEarningsStats(),
        _fetchTransactions(),
      ]);

      lastFetchTime.value = DateTime.now();
      error.value = null;
      appLog('[EarningsStore] Data loaded successfully');
    } catch (e) {
      error.value = 'Failed to load earnings';
      appLog('[EarningsStore] Error loading earnings: $e');
    } finally {
      isLoading.value = false;
      isRefreshing.value = false;
    }
  }

  /// Fetch earnings statistics
  Future<void> _fetchEarningsStats() async {
    try {
      final response = await _apiService.get(
        '/business/${businessId.value}/outlets/${outletId.value}/earnings/stats',
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data['data'];
        
        totalEarnings.value = (data['totalEarnings'] ?? 0).toDouble();
        pendingPayout.value = (data['pendingPayout'] ?? 0).toDouble();
        referralEarnings.value = (data['promotionEarnings'] ?? 0).toDouble();
        withdrawableBalance.value = (data['withdrawableBalance'] ?? 0).toDouble();
        
        appLog('[EarningsStore] Stats loaded: Total=${totalEarnings.value}, Withdrawable=${withdrawableBalance.value}');
      }
    } catch (e) {
      appLog('[EarningsStore] Error fetching stats: $e');
      throw e;
    }
  }

  /// Fetch transaction history
  Future<void> _fetchTransactions({int page = 1, int limit = 10}) async {
    try {
      final response = await _apiService.get(
        '/business/${businessId.value}/outlets/${outletId.value}/earnings/transactions',
        queryParameters: {
          'page': page,
          'limit': limit,
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data['data'];
        
        if (data['docs'] != null) {
          final List<dynamic> transactionsList = data['docs'];
          transactions.value = transactionsList
              .map((item) => Map<String, dynamic>.from(item as Map))
              .toList();
        }
        
        // Pagination info
        currentPage.value = data['page'] ?? 1;
        totalPages.value = data['totalPages'] ?? 1;
        hasMore.value = currentPage.value < totalPages.value;
        
        appLog('[EarningsStore] Loaded ${transactions.length} transactions');
      }
    } catch (e) {
      appLog('[EarningsStore] Error fetching transactions: $e');
      throw e;
    }
  }

  /// Fetch earnings stats from API (direct call, no cache)
  Future<void> fetchEarningsStats({bool silentFetch = false}) async {
    if (!silentFetch) {
      isLoading.value = true;
    } else {
      isRefreshing.value = true;
    }

    try {
      await _fetchEarningsStats();
      lastFetchTime.value = DateTime.now();
      error.value = null;
    } catch (e) {
      error.value = 'Failed to fetch earnings stats';
      appLog('[EarningsStore] Error: $e');
    } finally {
      isLoading.value = false;
      isRefreshing.value = false;
    }
  }

  /// Load more transactions (for pagination)
  Future<void> loadMoreTransactions() async {
    if (!hasMore.value || isLoading.value) return;

    try {
      final nextPage = currentPage.value + 1;
      final response = await _apiService.get(
        '/business/${businessId.value}/outlets/${outletId.value}/earnings/transactions',
        queryParameters: {
          'page': nextPage,
          'limit': 10,
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data['data'];
        
        if (data['docs'] != null) {
          final List<dynamic> transactionsList = data['docs'];
          final newTransactions = transactionsList
              .map((item) => Map<String, dynamic>.from(item as Map))
              .toList();
          
          transactions.addAll(newTransactions);
        }
        
        currentPage.value = data['page'] ?? nextPage;
        totalPages.value = data['totalPages'] ?? 1;
        hasMore.value = currentPage.value < totalPages.value;
      }
    } catch (e) {
      appLog('[EarningsStore] Error loading more transactions: $e');
    }
  }

  /// Refresh earnings (force fetch)
  Future<void> refreshEarnings() async {
    await loadEarnings(forceRefresh: true);
  }

  /// Format amount with commas
  String formatAmount(double amount) {
    return amount.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
  }
}
