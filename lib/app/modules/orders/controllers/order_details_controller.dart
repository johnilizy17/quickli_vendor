import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../constants/api_route.dart';
import '../../../constants/color_constant.dart';
import '../../../models/vendor_user.dart';
import '../../../services/api_service.dart';
import '../../../store/orders_store.dart';
import '../../../utils/app_logger.dart';

class OrderDetailsController extends GetxController {
  final _apiService = ApiService.to;
  
  // Order data passed from previous screen
  late Map<String, dynamic> order;
  
  final isLoading = false.obs;
  final selectedTab = 'items'.obs; // items | timeline | customer | rider | payment | report
  
  // IDs from VendorUser
  String get businessId => VendorUser.businessId.value;
  String get outletId => VendorUser.outletId.value;
  
  @override
  void onInit() {
    super.onInit();
    // Get order from arguments
    order = Get.arguments ?? {};
    appLog('[OrderDetailsController] Order ID: ${order['_id']}');
  }
  
  // Get order ID
  String get orderId => order['_id'] ?? order['id'] ?? 'N/A';
  
  // Get order number (human-readable)
  String get orderNumber =>
      order['orderNumber'] ?? order['orderCode'] ?? order['code'] ?? orderId;

  // Get order status
  String get status => order['status'] ?? 'unknown';

  // Get customer name
  String get customerName =>
      order['customer']?['name'] ??
      order['customer'] ??
      order['customerName'] ??
      'Guest';

  // Get customer initial
  String get customerInitial => customerName.substring(0, 1).toUpperCase();

  // Get customer address (backend stores it under dropoff for delivery orders
  // and pickup for walk-in orders)
  String get customerLocation =>
      _addressFromMap(order['dropoff']) ??
      _addressFromMap(order['deliveryAddress']) ??
      _addressFromMap(order['pickup']) ??
      order['address']?.toString() ??
      order['location']?.toString() ??
      'No address';

  String? _addressFromMap(dynamic value) {
    if (value is! Map) return null;
    final address = value['address'] ?? value['formattedAddress'];
    if (address == null || address.toString().isEmpty) return null;
    return address.toString();
  }

  // Get the date the customer joined, exposed by the API on the customer object
  String get customerMemberSince {
    final customer = order['customer'];
    final value = customer is Map
        ? (customer['createdAt'] ??
              customer['joinedAt'] ??
              customer['memberSince'])
        : null;
    final source = value ?? order['customerCreatedAt'] ?? order['memberSince'];
    if (source == null) return 'N/A';

    try {
      final DateTime date;
      if (source is DateTime) {
        date = source;
      } else {
        date = DateTime.parse(source.toString());
      }
      return DateFormat('MMM yyyy').format(date);
    } catch (_) {
      return 'N/A';
    }
  }

  // Walk-in / pickup orders must not show the delivery-only rider timeline
  bool get isPickupOrder {
    final deliveryType = (order['deliveryType'] ?? '').toString().toLowerCase();
    final orderType = (order['orderType'] ?? order['type'] ?? '')
        .toString()
        .toLowerCase();
    return deliveryType == 'walk-in' ||
        deliveryType == 'pickup' ||
        orderType == 'walk-in' ||
        orderType == 'pickup';
  }

  // Get order time
  String get orderTime {
    try {
      final timeValue = order['createdAt'] ?? order['time'] ?? order['orderTime'];
      if (timeValue == null) return '--:--';
      
      DateTime orderDateTime;
      if (timeValue is String) {
        orderDateTime = DateTime.parse(timeValue);
      } else if (timeValue is DateTime) {
        orderDateTime = timeValue;
      } else {
        return '--:--';
      }
      
      return DateFormat('HH:mm').format(orderDateTime);
    } catch (e) {
      return '--:--';
    }
  }
  
  // Get order type
  String get orderType => isPickupOrder
      ? 'Pickup'
      : (order['orderType'] ?? order['type'] ?? 'Delivery');

  // Get items count
  int get itemsCount => (order['items']?.length ?? order['itemsCount'] ?? order['totalItems'] ?? 0);
  
  // Get total amount
  double get totalAmount {
    final amount = order['totalAmount'] ?? order['total'] ?? order['amount'] ?? 0;
    return amount is double ? amount : double.tryParse(amount.toString()) ?? 0.0;
  }
  
  // Get payment method
  String get paymentMethod {
    final method = order['paymentMethod'] ?? order['payment']?['method'] ?? 'Cash';
    return method.toString();
  }
  
  // Get payment status
  String get paymentStatus {
    if (order['paid'] == true) return 'paid';
    if (order['refunded'] == true) return 'refunded';
    return 'pending';
  }
  
  // Get prep time
  String get prepTime => order['prepTime'] ?? order['preparationTime'] ?? '20 min';
  
  // Get remaining time (calculated)
  String get remainingTime {
    try {
      final timeValue = order['createdAt'] ?? order['time'];
      if (timeValue == null) return '--';
      
      final prepMinutes = int.tryParse(prepTime.replaceAll(RegExp(r'[^\d]'), '')) ?? 20;
      
      DateTime orderDateTime;
      if (timeValue is String) {
        orderDateTime = DateTime.parse(timeValue);
      } else if (timeValue is DateTime) {
        orderDateTime = timeValue;
      } else {
        return '--';
      }
      
      final targetTime = orderDateTime.add(Duration(minutes: prepMinutes));
      final now = DateTime.now();
      final difference = targetTime.difference(now);
      
      if (difference.isNegative) {
        return 'Overdue';
      }
      
      return '${difference.inMinutes} min';
    } catch (e) {
      return '--';
    }
  }
  
  // Get progress percentage
  double get progressPercentage {
    try {
      final timeValue = order['createdAt'] ?? order['time'];
      if (timeValue == null) return 0.0;
      
      final prepMinutes = int.tryParse(prepTime.replaceAll(RegExp(r'[^\d]'), '')) ?? 20;
      
      DateTime orderDateTime;
      if (timeValue is String) {
        orderDateTime = DateTime.parse(timeValue);
      } else if (timeValue is DateTime) {
        orderDateTime = timeValue;
      } else {
        return 0.0;
      }
      
      final now = DateTime.now();
      final elapsed = now.difference(orderDateTime).inMinutes;
      
      final progress = (elapsed / prepMinutes).clamp(0.0, 1.0);
      return progress;
    } catch (e) {
      return 0.0;
    }
  }
  
  // Get rider ETA
  String get riderEta => order['riderEta'] ?? order['rider']?['eta'] ?? '12 min';
  
  // Get order items
  List<Map<String, dynamic>> get items {
    if (order['items'] is List) {
      return (order['items'] as List).cast<Map<String, dynamic>>();
    }
    return [];
  }
  
  // Titles are defined in the app; backend timeline events only supply timestamps/details
  List<Map<String, dynamic>> get timeline {
    final baseTimeline = _determineCompletionFromStatus(
      _getFrontendTimelineTitles(),
    );
    if (order['timeline'] is List && (order['timeline'] as List).isNotEmpty) {
      return _mergeBackendTimeline(baseTimeline);
    }
    return baseTimeline;
  }

  static const Map<String, List<String>> _timelineStatusAliases = {
    'created': ['created', 'awaiting', 'order_created'],
    'payment_confirmed': ['payment_confirmed', 'payment:confirmed', 'paid'],
    'accepted': ['accepted', 'order_accepted'],
    'rider_assigned': ['rider_assigned', 'rider:searching', 'rider:accepted'],
    'ready': ['ready', 'order_ready'],
    'customer_notified': ['customer_notified', 'ready'],
    'rider_arrived': ['rider_arrived', 'rider:at-vendor', 'rider:arrived'],
    'pickup_verified': ['pickup_verified', 'pickup:verified'],
    'handed_to_rider': ['handed_to_rider', 'rider:picked-up-order'],
    'delivered': ['delivered', 'rider:dropped-off-order'],
    'completed': ['completed', 'delivered'],
  };

  List<Map<String, dynamic>> _getFrontendTimelineTitles() {
    if (isPickupOrder) {
      return [
        {
          'status': 'created',
          'title': 'Order created',
          'defaultActor': 'System',
          'defaultDescription': 'Customer placed order via Quickli app',
        },
        {
          'status': 'payment_confirmed',
          'title': 'Payment confirmed',
          'defaultActor': 'System',
          'defaultDescription':
              '₦${_formatAmount(totalAmount)} via ${paymentMethod}',
        },
        {
          'status': 'accepted',
          'title': 'Order accepted',
          'defaultActor': VendorUser.userFullname.value,
          'defaultDescription': 'Prep time set to $prepTime',
        },
        {
          'status': 'ready',
          'title': 'Order marked ready',
          'defaultActor': VendorUser.userFullname.value,
          'defaultDescription': 'Order is ready for pickup',
        },
        {
          'status': 'customer_notified',
          'title': 'Customer notified',
          'defaultActor': 'System',
          'defaultDescription': 'Pickup details shared with customer',
        },
        {
          'status': 'completed',
          'title': 'Order completed',
          'defaultActor': VendorUser.userFullname.value,
          'defaultDescription': 'Customer picked up the order',
        },
      ];
    }

    return [
      {
        'status': 'created',
        'title': 'Order created',
        'defaultActor': 'System',
        'defaultDescription': 'Customer placed order via Quickli app',
      },
      {
        'status': 'payment_confirmed',
        'title': 'Payment confirmed',
        'defaultActor': 'System',
        'defaultDescription':
            '₦${_formatAmount(totalAmount)} via ${paymentMethod}',
      },
      {
        'status': 'accepted',
        'title': 'Order accepted',
        'defaultActor': VendorUser.userFullname.value,
        'defaultDescription': 'Prep time set to $prepTime',
      },
      {
        'status': 'rider_assigned',
        'title': 'Rider assigned',
        'defaultActor': 'System',
        'defaultDescription': 'Rider dispatched',
      },
      {
        'status': 'ready',
        'title': 'Order marked ready',
        'defaultActor': VendorUser.userFullname.value,
        'defaultDescription': '',
      },
      {
        'status': 'rider_arrived',
        'title': 'Rider arrived',
        'defaultActor': null,
        'defaultDescription': 'Rider at branch — awaiting handoff',
      },
      {
        'status': 'pickup_verified',
        'title': 'Pickup code verified',
        'defaultActor': null,
        'defaultDescription': '4-digit code matched',
      },
      {
        'status': 'handed_to_rider',
        'title': 'Handed to rider',
        'defaultActor': null,
        'defaultDescription': 'All items confirmed and transferred',
      },
      {
        'status': 'delivered',
        'title': 'Delivered',
        'defaultActor': null,
        'defaultDescription': 'Delivered to customer',
      },
    ];
  }

  List<Map<String, dynamic>> _mergeBackendTimeline(
    List<Map<String, dynamic>> baseTimeline,
  ) {
    final backendTimeline = (order['timeline'] as List)
        .whereType<Map>()
        .map((event) => Map<String, dynamic>.from(event))
        .toList();

    Map<String, dynamic>? backendEventFor(String statusKey) {
      final aliases = _timelineStatusAliases[statusKey] ?? [statusKey];
      for (final alias in aliases) {
        for (final event in backendTimeline) {
          if ((event['status'] ?? '').toString() == alias) return event;
        }
      }
      return null;
    }

    return baseTimeline.map((event) {
      final statusKey = event['status'];
      final backendEvent = backendEventFor(statusKey);
      return {
        ...event,
        'actor': backendEvent?['actor'] ?? event['actor'],
        'description': backendEvent?['description'] ?? event['description'],
        'timestamp': backendEvent?['timestamp'] ?? event['timestamp'],
        'completed': event['completed'] == true || backendEvent != null,
      };
    }).toList();
  }

  List<Map<String, dynamic>> _determineCompletionFromStatus(
    List<Map<String, dynamic>> frontendTimeline,
  ) {
    final currentStatus = status;
    final completedStatuses = <String>{'created', 'payment_confirmed'};

    if (['accepted', 'ready', 'completed'].contains(currentStatus)) {
      completedStatuses.add('accepted');
    }
    if (isPickupOrder) {
      if (['ready', 'completed'].contains(currentStatus)) {
        completedStatuses.addAll(['ready', 'customer_notified']);
      }
      if (currentStatus == 'completed') completedStatuses.add('completed');
    } else {
      if (['ready', 'completed'].contains(currentStatus)) {
        completedStatuses.addAll(['rider_assigned', 'ready']);
      }
      if (currentStatus == 'completed') {
        completedStatuses.addAll([
          'rider_arrived',
          'pickup_verified',
          'handed_to_rider',
          'delivered',
        ]);
      }
    }

    return frontendTimeline.map((event) {
      final statusKey = event['status'];
      final isCompleted = completedStatuses.contains(statusKey);
      return {
        ...event,
        'actor': isCompleted ? event['defaultActor'] : null,
        'description': isCompleted ? event['defaultDescription'] : '',
        'timestamp': isCompleted
            ? (order[statusKey + 'At'] ?? order['updatedAt'])
            : null,
        'completed': isCompleted,
      };
    }).toList();
  }

  String _formatAmount(double amount) {
    return amount
        .toStringAsFixed(0)
        .replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
  }
  
  // Checklist state
  final checklistItems = <RxBool>[
    true.obs, // All items prepared and complete
    true.obs, // Order is securely packaged
    true.obs, // Cutlery / sauces / extras included
  ].obs;
  
  bool get allChecklistItemsChecked => checklistItems.every((item) => item.value);
  
  // Show readiness checklist bottom sheet
  void showReadinessChecklist() {
    Get.bottomSheet(
      Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Readiness Checklist',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
                GestureDetector(
                  onTap: () => Get.back(),
                  child: Icon(Icons.close, size: 24),
                ),
              ],
            ),
            SizedBox(height: 24),
            _buildChecklistItem(
              0,
              'All items prepared and complete',
              'Check quantities match the order',
            ),
            SizedBox(height: 20),
            _buildChecklistItem(
              1,
              'Order is securely packaged',
              'No spills, items sealed correctly',
            ),
            SizedBox(height: 20),
            _buildChecklistItem(
              2,
              'Cutlery / sauces / extras included',
              'All condiments and add-ons packed',
            ),
            SizedBox(height: 32),
            Obx(
              () => SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: allChecklistItemsChecked ? _confirmMarkAsReady : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorConstant.brandColor,
                  disabledBackgroundColor: Colors.grey[300],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'Confirm & Mark Order ready',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
              ),
            ),
            SizedBox(height: 16),
          ],
        ),
      ),
      isDismissible: true,
      enableDrag: true,
      isScrollControlled: true,
    );
  }
  
  Widget _buildChecklistItem(int index, String title, String subtitle) {
    return Obx(
      () => GestureDetector(
      onTap: () => checklistItems[index].value = !checklistItems[index].value,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: checklistItems[index].value ? ColorConstant.green : Colors.transparent,
              border: Border.all(
                color: checklistItems[index].value ? ColorConstant.green : Colors.grey[300]!,
                width: 2,
              ),
              borderRadius: BorderRadius.circular(6),
            ),
            child: checklistItems[index].value
                ? Icon(Icons.check, size: 16, color: Colors.white)
                : null,
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }
  
  // Confirm and mark order as ready (after checklist)
  Future<void> _confirmMarkAsReady() async {
    try {
      Get.back(); // Close the bottom sheet
      
      if (businessId.isEmpty || outletId.isEmpty) {
        Get.snackbar(
          'Error',
          'Missing business or outlet ID',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }
      
      isLoading.value = true;
      appLog('[OrderDetailsController] Marking order as ready: $orderId');
      
      // Use correct endpoint: PATCH /business/{businessId}/outlets/{outletId}/orders/{orderId}/status
      final url = '/business/$businessId/outlets/$outletId/orders/$orderId/status';
      appLog('[OrderDetailsController] PATCH $url');
      
      final response = await _apiService.patch(url, data: {'status': 'ready'});
      
      if (response.statusCode == 200) {
        appLog('[OrderDetailsController] ✅ Order marked as ready');
        Get.snackbar(
          'Success',
          'Order marked as ready for pickup',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        
        // Update local order status
        order['status'] = 'ready';
        update();
        
        // Refresh OrdersStore
        OrdersStore.to.fetchOrders(silentFetch: true);
        
        // Go back to orders list
        Get.back(result: true);
      } else {
        throw Exception('Failed to update order status');
      }
    } catch (e) {
      appLog('[OrderDetailsController] ❌ Error marking order as ready: $e');
      Get.snackbar(
        'Error',
        'Failed to mark order as ready. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }
  
  // Accept order
  Future<void> acceptOrder() async {
    try {
      if (businessId.isEmpty || outletId.isEmpty) {
        Get.snackbar(
          'Error',
          'Missing business or outlet ID',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }
      
      isLoading.value = true;
      appLog('[OrderDetailsController] Accepting order: $orderId');
      
      // Use correct endpoint: PATCH /business/{businessId}/outlets/{outletId}/orders/{orderId}/status
      final url = '/business/$businessId/outlets/$outletId/orders/$orderId/status';
      appLog('[OrderDetailsController] PATCH $url');
      
      final response = await _apiService.patch(
        url,
        data: {'status': 'accepted'},
      );
      
      if (response.statusCode == 200) {
        appLog('[OrderDetailsController] ✅ Order accepted');
        Get.snackbar(
          'Success',
          'Order accepted successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        
        // Update local order status
        order['status'] = 'accepted';
        update();
        
        // Refresh OrdersStore
        OrdersStore.to.fetchOrders(silentFetch: true);
      } else {
        throw Exception('Failed to accept order');
      }
    } catch (e) {
      appLog('[OrderDetailsController] ❌ Error accepting order: $e');
      Get.snackbar(
        'Error',
        'Failed to accept order. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Ask for the customer's pickup code before completing a walk-in order
  void showCompleteOrderDialog() {
    final codeController = TextEditingController();

    Get.dialog(
      AlertDialog(
        title: const Text('Complete Order'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Enter the pickup code shared with the customer.'),
            const SizedBox(height: 16),
            TextField(
              controller: codeController,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: const InputDecoration(
                hintText: 'Pickup code',
                border: OutlineInputBorder(),
                counterText: '',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              final code = codeController.text.trim();
              if (!RegExp(r'^\d{4,6}$').hasMatch(code)) {
                Get.snackbar(
                  'Error',
                  'Enter the 4-6 digit pickup code',
                  snackPosition: SnackPosition.BOTTOM,
                );
                return;
              }
              Get.back();
              completeOrder(code);
            },
            child: const Text('Complete Order'),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  Future<void> completeOrder(String code) async {
    try {
      if (businessId.isEmpty || outletId.isEmpty) {
        Get.snackbar(
          'Error',
          'Missing business or outlet ID',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      isLoading.value = true;
      final url = ApiRoute.completeOrder(businessId, outletId, orderId);
      appLog('[OrderDetailsController] PATCH $url');

      final response = await _apiService.patch(url, data: {'code': code});

      if (response.statusCode == 200) {
        appLog('[OrderDetailsController] ✅ Order completed');
        Get.snackbar(
          'Success',
          'Order completed successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );

        order['status'] = 'completed';
        update();
        OrdersStore.to.fetchOrders(silentFetch: true);
        Get.back(result: true);
      } else {
        throw Exception('Failed to complete order');
      }
    } catch (e) {
      appLog('[OrderDetailsController] ❌ Error completing order: $e');
      Get.snackbar(
        'Error',
        'Failed to complete order. Check the pickup code and try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Cancel order
  Future<void> cancelOrder() async {
    try {
      if (businessId.isEmpty || outletId.isEmpty) {
        Get.snackbar(
          'Error',
          'Missing business or outlet ID',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }
      
      // Show dialog to get cancellation reason
      final TextEditingController reasonController = TextEditingController();
      
      final confirmed = await Get.dialog<bool>(
        AlertDialog(
          title: const Text('Cancel Order'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Please provide a reason for cancelling this order:'),
              const SizedBox(height: 16),
              TextField(
                controller: reasonController,
                decoration: const InputDecoration(
                  hintText: 'e.g., Out of stock',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(result: false),
              child: const Text('No'),
            ),
            TextButton(
              onPressed: () {
                if (reasonController.text.trim().isEmpty) {
                  Get.snackbar(
                    'Error',
                    'Please provide a reason',
                    snackPosition: SnackPosition.BOTTOM,
                  );
                  return;
                }
                Get.back(result: true);
              },
              child: const Text(
                'Yes, Cancel Order',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        ),
      );
      
      if (confirmed != true || reasonController.text.trim().isEmpty) return;
      
      isLoading.value = true;
      appLog('[OrderDetailsController] Cancelling order: $orderId');
      
      // Use correct endpoint: PATCH /business/{businessId}/outlets/{outletId}/orders/{orderId}/cancel
      final url = '/business/$businessId/outlets/$outletId/orders/$orderId/cancel';
      appLog('[OrderDetailsController] PATCH $url');
      
      final response = await _apiService.patch(
        url,
        data: {'cancelationReason': reasonController.text.trim()},
      );
      
      if (response.statusCode == 200) {
        appLog('[OrderDetailsController] ✅ Order cancelled');
        Get.snackbar(
          'Success',
          'Order cancelled successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
        
        // Update local order status
        order['status'] = 'cancelled';
        update();
        
        // Refresh OrdersStore
        OrdersStore.to.fetchOrders(silentFetch: true);
        
        // Go back to orders list
        Get.back(result: true);
      } else {
        throw Exception('Failed to cancel order');
      }
    } catch (e) {
      appLog('[OrderDetailsController] ❌ Error cancelling order: $e');
      Get.snackbar(
        'Error',
        'Failed to cancel order. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
