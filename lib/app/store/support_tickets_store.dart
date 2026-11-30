import 'package:get/get.dart';
import '../models/support_ticket.dart';
import '../services/support_tickets_api_service.dart';
import '../services/api_service.dart';
import '../utils/app_logger.dart';

/// Global Support Tickets Store (Redux-like pattern with GetX)
/// Manages support tickets state across the entire app
class SupportTicketsStore extends GetxService {
  static SupportTicketsStore get to => Get.find();

  late final SupportTicketsApiService _supportApi;

  // Observable state
  final tickets = <SupportTicket>[].obs;
  final isLoading = false.obs;
  final isFetching = false.obs; // For pull-to-refresh
  final lastFetchTime = Rxn<DateTime>();
  final error = Rxn<String>();

  // Pagination
  final currentPage = 1.obs;
  final totalPages = 1.obs;
  final pageLimit = 10;

  // Business and outlet IDs
  final businessId = ''.obs;
  final outletId = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _supportApi = SupportTicketsApiService(ApiService.to);
    appLog('[SupportTicketsStore] Initialized');
  }

  /// Initialize store with business and outlet IDs
  void initialize(String businessIdValue, String outletIdValue) {
    businessId.value = businessIdValue;
    outletId.value = outletIdValue;
    appLog('[SupportTicketsStore] Initialized with businessId: $businessIdValue, outletId: $outletIdValue');
  }

  /// Computed properties
  List<SupportTicket> get openTickets => tickets
      .where((t) => t.status == 'open' || t.status == 'in_progress')
      .toList();

  List<SupportTicket> get resolvedTickets => tickets
      .where((t) => t.status == 'resolved' || t.status == 'closed')
      .toList();

  /// Fetch tickets from API
  /// silentFetch: if true, won't show main loading indicator (for background refresh)
  Future<void> fetchTickets({bool silentFetch = false, bool refresh = false}) async {
    try {
      if (refresh) {
        currentPage.value = 1;
        tickets.clear();
      }

      if (!silentFetch) {
        isLoading.value = true;
      } else {
        isFetching.value = true;
      }
      
      error.value = null;

      if (businessId.value.isEmpty || outletId.value.isEmpty) {
        appLog('[SupportTicketsStore] ❌ Missing businessId or outletId');
        error.value = 'Missing business or outlet information';
        return;
      }

      appLog('[SupportTicketsStore] Fetching tickets...');
      
      final paginatedData = await _supportApi.getSupportTickets(
        businessId: businessId.value,
        outletId: outletId.value,
        page: currentPage.value,
        limit: pageLimit,
      );

      tickets.addAll(paginatedData.docs);
      totalPages.value = paginatedData.totalPages;
      currentPage.value = paginatedData.page;
      lastFetchTime.value = DateTime.now();
      
      appLog('[SupportTicketsStore] ✅ Fetched ${paginatedData.docs.length} tickets (page ${currentPage.value}/${totalPages.value})');
    } catch (e) {
      appLog('[SupportTicketsStore] ❌ Error fetching tickets: $e');
      error.value = e.toString();
    } finally {
      isLoading.value = false;
      isFetching.value = false;
    }
  }

  /// Load more tickets (pagination)
  Future<void> loadMoreTickets() async {
    if (currentPage.value < totalPages.value && !isFetching.value) {
      currentPage.value++;
      await fetchTickets();
    }
  }

  /// Add a new ticket to the store
  void addTicket(SupportTicket ticket) {
    tickets.insert(0, ticket); // Add to beginning
    appLog('[SupportTicketsStore] ✅ Added new ticket: ${ticket.id}');
  }

  /// Update an existing ticket in the store
  void updateTicket(SupportTicket updatedTicket) {
    final index = tickets.indexWhere((t) => t.id == updatedTicket.id);
    if (index != -1) {
      tickets[index] = updatedTicket;
      appLog('[SupportTicketsStore] ✅ Updated ticket: ${updatedTicket.id}');
    }
  }

  /// Find ticket by ID
  SupportTicket? getTicketById(String ticketId) {
    try {
      return tickets.firstWhere((t) => t.id == ticketId);
    } catch (e) {
      return null;
    }
  }

  /// Refresh tickets (pull-to-refresh)
  Future<void> refreshTickets() async {
    await fetchTickets(silentFetch: true, refresh: true);
  }

  /// Clear all state
  void clear() {
    tickets.clear();
    currentPage.value = 1;
    totalPages.value = 1;
    error.value = null;
    lastFetchTime.value = null;
    appLog('[SupportTicketsStore] ✅ Cleared all state');
  }
}
