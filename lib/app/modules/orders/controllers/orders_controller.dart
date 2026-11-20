import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../constants/api_route.dart';
import '../../../constants/color_constant.dart';
import '../../../models/vendor_user.dart';
import '../../../services/api_service.dart';
import '../../../store/orders_store.dart';
import '../../../utils/app_logger.dart';

class OrdersController extends GetxController {
  final ordersStore = OrdersStore.to;
  final _apiService = ApiService.to;
  
  // Backend statuses: awaiting, accepted, ready, completed, cancelled
  final selectedTab = 'All'.obs;
  
  // Search functionality
  final searchQuery = ''.obs;
  final isSearching = false.obs;
  final searchController = TextEditingController();

  // Format time to user-friendly display
  String formatTime(dynamic timeValue) {
    try {
      if (timeValue == null) return 'Just now';
      
      DateTime orderTime;
      
      // Parse the time value
      if (timeValue is String) {
        orderTime = DateTime.parse(timeValue);
      } else if (timeValue is DateTime) {
        orderTime = timeValue;
      } else {
        return 'Just now';
      }
      
      final now = DateTime.now();
      final difference = now.difference(orderTime);
      
      // Less than 1 minute
      if (difference.inSeconds < 60) {
        return 'Just now';
      }
      
      // Less than 1 hour
      if (difference.inMinutes < 60) {
        return '${difference.inMinutes} min${difference.inMinutes > 1 ? 's' : ''} ago';
      }
      
      // Less than 24 hours
      if (difference.inHours < 24) {
        return '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
      }
      
      // Yesterday
      if (difference.inDays == 1) {
        return 'Yesterday at ${DateFormat('HH:mm').format(orderTime)}';
      }
      
      // Less than 7 days
      if (difference.inDays < 7) {
        return '${difference.inDays} days ago';
      }
      
      // More than 7 days - show date
      return DateFormat('MMM d, HH:mm').format(orderTime);
    } catch (e) {
      appLog('[OrdersController] Error formatting time: $e');
      return 'Just now';
    }
  }

  @override
  void onInit() {
    super.onInit();
    _ensureStoreInitialized();
  }

  /// Ensure orders store is initialized with business and outlet IDs
  Future<void> _ensureStoreInitialized() async {
    appLog('[OrdersController] Checking store initialization...');
    appLog('[OrdersController] Current IDs - businessId: ${ordersStore.businessId.value}, outletId: ${ordersStore.outletId.value}');
    
    // If store is not initialized, try to initialize it
    if (ordersStore.businessId.value.isEmpty || ordersStore.outletId.value.isEmpty) {
      appLog('[OrdersController] Store not initialized, attempting to initialize...');
      
      try {
        // Try to get from VendorUser first
        if (VendorUser.businessId.value.isNotEmpty && VendorUser.outletId.value.isNotEmpty) {
          appLog('[OrdersController] Using VendorUser IDs');
          ordersStore.initialize(VendorUser.businessId.value, VendorUser.outletId.value);
        } else {
          // Fetch from API
          appLog('[OrdersController] Fetching IDs from API...');
          final response = await _apiService.get(ApiRoute.getVendorBusiness);
          
          if (response.statusCode == 200) {
            final data = response.data;
            
            if (data['status'] == 'success' && data['data'] != null) {
              final businessData = data['data'];
              final businessId = businessData['_id'];
              
              if (businessData['outlets'] != null && businessData['outlets'] is List) {
                final outlets = businessData['outlets'] as List;
                if (outlets.isNotEmpty) {
                  final hqOutlet = outlets.firstWhere(
                    (outlet) => outlet['isHq'] == true,
                    orElse: () => outlets.first,
                  );
                  
                  final outletId = hqOutlet['_id'];
                  
                  if (businessId != null && outletId != null) {
                    appLog('[OrdersController] Initializing store with IDs from API');
                    ordersStore.initialize(businessId, outletId);
                    
                    // Also store in VendorUser for future use
                    VendorUser.businessId.value = businessId;
                    VendorUser.outletId.value = outletId;
                  }
                }
              }
            }
          }
        }
        
        // Now fetch orders
        if (ordersStore.businessId.value.isNotEmpty && ordersStore.outletId.value.isNotEmpty) {
          appLog('[OrdersController] Store initialized successfully, fetching orders...');
          await ordersStore.fetchOrders();
        } else {
          appLog('[OrdersController] ❌ Failed to initialize store');
        }
      } catch (e) {
        appLog('[OrdersController] ❌ Error initializing store: $e');
      }
    } else {
      // Store is already initialized, just fetch if needed
      appLog('[OrdersController] Store already initialized');
      if (ordersStore.orders.isEmpty || ordersStore.isDataStale) {
        appLog('[OrdersController] Fetching orders...');
        await ordersStore.fetchOrders();
      }
    }
  }

  // Get orders from store
  List<Map<String, dynamic>> get orders => ordersStore.orders;
  
  // Get loading state from store
  bool get isLoading => ordersStore.isLoading.value;
  
  // Get fetching state for pull-to-refresh
  bool get isFetching => ordersStore.isFetching.value;

  // Filter orders by selected tab
  List<Map<String, dynamic>> get filteredOrders {
    var orders = ordersStore.getOrdersByStatus(selectedTab.value);
    
    // Apply search filter if search is active
    if (searchQuery.value.isNotEmpty) {
      final query = searchQuery.value.toLowerCase();
      orders = orders.where((order) {
        // Search in order ID
        final orderId = (order['_id'] ?? order['id'] ?? order['orderId'] ?? '').toString().toLowerCase();
        if (orderId.contains(query)) return true;
        
        // Search in customer name
        final customerName = (order['customer']?['name'] ?? 
                              order['customer']?['fullname'] ?? 
                              order['customer'] ?? 
                              order['customerName'] ?? '').toString().toLowerCase();
        if (customerName.contains(query)) return true;
        
        // Search in customer phone
        final customerPhone = (order['customer']?['phone'] ?? 
                              order['customer']?['phoneNumber'] ?? '').toString().toLowerCase();
        if (customerPhone.contains(query)) return true;
        
        // Search in delivery address - multiple possible fields
        final address1 = (order['deliveryAddress']?['address'] ?? '').toString().toLowerCase();
        final address2 = (order['deliveryAddress']?['formattedAddress'] ?? '').toString().toLowerCase();
        final address3 = (order['location'] ?? '').toString().toLowerCase();
        final address4 = (order['address'] ?? '').toString().toLowerCase();
        if (address1.contains(query) || address2.contains(query) || 
            address3.contains(query) || address4.contains(query)) return true;
        
        // Search in rider name
        final riderName = (order['rider']?['name'] ?? 
                          order['rider']?['fullname'] ?? 
                          order['riderName'] ?? '').toString().toLowerCase();
        if (riderName.contains(query)) return true;
        
        // Search in rider phone
        final riderPhone = (order['rider']?['phone'] ?? 
                           order['rider']?['phoneNumber'] ?? '').toString().toLowerCase();
        if (riderPhone.contains(query)) return true;
        
        // Search in rider plate number
        final plateNumber = (order['rider']?['plateNumber'] ?? 
                            order['rider']?['vehiclePlateNumber'] ?? '').toString().toLowerCase();
        if (plateNumber.contains(query)) return true;
        
        // Search in status
        final status = (order['status'] ?? '').toString().toLowerCase();
        if (status.contains(query)) return true;
        
        // Search in order type (delivery, pickup)
        final orderType = (order['orderType'] ?? order['type'] ?? '').toString().toLowerCase();
        if (orderType.contains(query)) return true;
        
        // Search in payment method
        final paymentMethod = (order['payment']?['method'] ?? 
                              order['payment']?['paymentMethod'] ?? 
                              order['paymentMethod'] ?? '').toString().toLowerCase();
        if (paymentMethod.contains(query)) return true;
        
        // Search in payment reference
        final paymentRef = (order['payment']?['reference'] ?? 
                           order['payment']?['transactionReference'] ?? '').toString().toLowerCase();
        if (paymentRef.contains(query)) return true;
        
        // Search in order items (product names)
        if (order['items'] != null && order['items'] is List) {
          final items = order['items'] as List;
          for (var item in items) {
            final productName = (item['name'] ?? 
                               item['productName'] ?? 
                               item['product']?['name'] ?? '').toString().toLowerCase();
            if (productName.contains(query)) return true;
            
            // Search in variant name
            final variantName = (item['variant']?['name'] ?? 
                               item['variantName'] ?? '').toString().toLowerCase();
            if (variantName.contains(query)) return true;
          }
        }
        
        // Search in total amount (convert to string)
        final totalAmount = (order['totalAmount'] ?? order['total'] ?? order['amount'] ?? 0).toString();
        if (totalAmount.contains(query)) return true;
        
        // Search in prep time
        final prepTime = (order['prepTime'] ?? order['preparationTime'] ?? '').toString().toLowerCase();
        if (prepTime.contains(query)) return true;
        
        return false;
      }).toList();
    }
    
    return orders;
  }

  // Toggle search mode
  void toggleSearch() {
    isSearching.value = !isSearching.value;
    if (!isSearching.value) {
      // Clear search when closing
      searchQuery.value = '';
      searchController.clear();
    }
  }

  // Update search query
  void updateSearch(String query) {
    searchQuery.value = query;
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  // Get count for a specific tab
  int getTabCount(String tab) {
    return ordersStore.getOrderCountByStatus(tab);
  }

  // Refresh orders (pull-to-refresh)
  Future<void> refreshOrders() async {
    await ordersStore.refreshOrders();
  }

  void showTimeline(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildTimelineModal(),
    );
  }

  Widget _buildTimelineModal() {
    return Container(
      height: 700.h,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24.r),
          topRight: Radius.circular(24.r),
        ),
      ),
      child: Column(
        children: [
          // Modal header
          Container(
            padding: EdgeInsets.all(20.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Order Timeline',
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                GestureDetector(
                  onTap: () => Get.back(),
                  child: Icon(Icons.close, size: 24.sp),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: ColorConstant.lightestGrey),
          // Timeline content
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(20.w),
              child: _buildTimelineContent(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineContent() {
    final timelineEvents = [
      {
        'title': 'Order created',
        'subtitle': 'System',
        'description': 'Customer placed order via Quickli app',
        'time': '13:30',
      },
      {
        'title': 'Payment confirmed',
        'subtitle': 'System',
        'description': '₦3,600 via Cash',
        'time': '13:30',
      },
      {
        'title': 'Order accepted',
        'subtitle': 'Lena Okonkwo',
        'description': 'Prep time set to 15 min',
        'time': '13:31',
      },
      {
        'title': 'Rider assigned',
        'subtitle': 'System',
        'description': 'Chidi Eze (LAG-421-AK) dispatched',
        'time': '13:31',
      },
      {
        'title': 'Order marked ready',
        'subtitle': 'Lena Okonkwo',
        'description': '',
        'time': '13:47',
      },
      {
        'title': 'Rider arrived',
        'subtitle': 'Chidi Eze',
        'description': 'Rider at branch — awaiting handoff',
        'time': '13:48',
      },
      {
        'title': 'Pickup code verified',
        'subtitle': 'Lena Okonkwo',
        'description': '4-digit code matched',
        'time': '13:49',
      },
      {
        'title': 'Handed to rider',
        'subtitle': 'Lena Okonkwo',
        'description': 'All items confirmed and transferred',
        'time': '13:49',
      },
      {
        'title': 'Delivered',
        'subtitle': 'Chidi Eze',
        'description': 'Delivered to customer',
        'time': '13:49',
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'TIMELINE',
          style: TextStyle(
            fontSize: 11.sp,
            fontWeight: FontWeight.w600,
            color: ColorConstant.darkGrey,
            letterSpacing: 0.5,
          ),
        ),
        SizedBox(height: 16.h),
        ...timelineEvents.asMap().entries.map((entry) {
          final isLast = entry.key == timelineEvents.length - 1;
          final event = entry.value;
          return _buildTimelineItem(
            title: event['title']!,
            subtitle: event['subtitle']!,
            description: event['description']!,
            time: event['time']!,
            isLast: isLast,
          );
        }),
      ],
    );
  }

  Widget _buildTimelineItem({
    required String title,
    required String subtitle,
    required String description,
    required String time,
    required bool isLast,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 20.w,
              height: 20.w,
              decoration: BoxDecoration(
                color: ColorConstant.green,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.check, color: Colors.white, size: 14.sp),
            ),
            if (!isLast)
              Container(
                width: 2.w,
                height: 60.h,
                color: ColorConstant.lightestGrey,
              ),
          ],
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: ColorConstant.black,
                    ),
                  ),
                  Text(
                    time,
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w500,
                      color: ColorConstant.darkGrey,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 4.h),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                  color: subtitle == 'System'
                      ? ColorConstant.brandColor
                      : ColorConstant.darkGrey,
                ),
              ),
              if (description.isNotEmpty) ...[
                SizedBox(height: 4.h),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w400,
                    color: ColorConstant.darkGrey,
                  ),
                ),
              ],
              if (!isLast) SizedBox(height: 16.h),
            ],
          ),
        ),
      ],
    );
  }
}
