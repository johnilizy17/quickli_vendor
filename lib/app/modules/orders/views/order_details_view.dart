import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../constants/color_constant.dart';
import '../controllers/order_details_controller.dart';

class OrderDetailsView extends GetView<OrderDetailsController> {
  const OrderDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstant.white,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildPrepProgress(),
                    SizedBox(height: 20.h),
                    _buildCustomerCard(),
                    SizedBox(height: 16.h),
                    _buildOrderDetailsCard(),
                    SizedBox(height: 16.h),
                    _buildActionButtonsGrid(),
                    SizedBox(height: 100.h), // Space for bottom button
                  ],
                ),
              ),
            ),
            _buildBottomActions(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      color: Colors.white,
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Get.back(),
            child: Container(
              padding: EdgeInsets.all(8.w),
              child: Icon(
                Icons.arrow_back_ios_new,
                size: 20.sp,
                color: ColorConstant.black,
              ),
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              'Order #${_getShortOrderId()}',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: ColorConstant.black,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          GetBuilder<OrderDetailsController>(
            builder: (_) => Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: _getStatusColor(),
                borderRadius: BorderRadius.circular(6.r),
              ),
              child: Text(
                _getStatusDisplayText(),
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  String _getShortOrderId() {
    final number = controller.orderNumber;
    if (number == null || number == 'N/A' || number.isEmpty) return 'N/A';
    // Return the full order code/number without truncation
    return number;
  }

  String _getStatusDisplayText() {
    final status = controller.status;
    if (status == 'awaiting') return 'Awaiting';
    if (status == 'accepted') return 'Preparing';
    if (status == 'ready') return 'Ready';
    if (status == 'completed') return 'Completed';
    if (status == 'cancelled') return 'Cancelled';
    return status.toUpperCase();
  }

  Color _getStatusColor() {
    final status = controller.status;
    if (status == 'awaiting') return ColorConstant.orange;
    if (status == 'accepted') return ColorConstant.brandColor;
    if (status == 'ready') return ColorConstant.green;
    if (status == 'completed') return ColorConstant.darkGrey;
    if (status == 'cancelled') return ColorConstant.red;
    return ColorConstant.brandColor;
  }

  Widget _buildPrepProgress() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'PREP PROGRESS',
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w600,
              color: ColorConstant.grey,
              letterSpacing: 0.5,
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  'Target: ${controller.prepTime}',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w400,
                    color: ColorConstant.black,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Flexible(
                child: Text(
                  'Remaining: ${controller.remainingTime}',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: ColorConstant.black,
                  ),
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(4.r),
            child: LinearProgressIndicator(
              value: controller.progressPercentage,
              backgroundColor: const Color(0xFFE8EAF6),
              valueColor: AlwaysStoppedAnimation<Color>(
                ColorConstant.brandColor,
              ),
              minHeight: 6.h,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerCard() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40.w,
            height: 40.w,
            decoration: BoxDecoration(
              color: ColorConstant.brandColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                controller.customerInitial,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: ColorConstant.brandColor,
                ),
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        controller.customerName,
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: ColorConstant.black,
                        ),
                      ),
                    ),
                    Text(
                      controller.orderTime,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w400,
                        color: ColorConstant.grey,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 6.h),
                Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 14.sp,
                      color: ColorConstant.grey,
                    ),
                    SizedBox(width: 4.w),
                    Expanded(
                      child: Text(
                        controller.customerLocation,
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w400,
                          color: ColorConstant.grey,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4.h),
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 14.sp,
                      color: ColorConstant.grey,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      'Member since ${controller.customerMemberSince}',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w400,
                        color: ColorConstant.grey,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderDetailsCard() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        children: [
          _buildDetailRow('Order Type', controller.orderType, isFirst: true),
          _buildDetailRow('Items', '${controller.itemsCount} items'),
          _buildDetailRow(
            'Total',
            '₦${_formatAmount(controller.totalAmount)}',
            isBold: true,
          ),
          _buildDetailRow(
            'Payment',
            '${controller.paymentMethod} · ${controller.paymentStatus}',
          ),
          _buildDetailRow('Rider ETA', controller.riderEta, isLast: true),
        ],
      ),
    );
  }

  Widget _buildDetailRow(
    String label,
    String value, {
    bool isBold = false,
    bool isFirst = false,
    bool isLast = false,
  }) {
    return Column(
      children: [
        if (!isFirst) Divider(height: 1, color: const Color(0xFFF0F0F0)),
        if (!isFirst) SizedBox(height: 12.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w400,
                color: ColorConstant.grey,
              ),
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: isBold ? 16.sp : 14.sp,
                fontWeight: isBold ? FontWeight.w600 : FontWeight.w400,
                color: isBold ? ColorConstant.brandColor : ColorConstant.black,
              ),
            ),
          ],
        ),
        if (!isLast) SizedBox(height: 12.h),
      ],
    );
  }

  String _formatAmount(num amount) {
    return amount
        .toStringAsFixed(0)
        .replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
  }

  Widget _buildActionButtonsGrid() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildActionButton('📋', 'Order Items', _showOrderItems),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: _buildActionButton('⏱️', 'Timeline', _showTimeline),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        Row(
          children: [
            Expanded(
              child: _buildActionButton(
                '👤',
                'Customer Info',
                _showCustomerInfo,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: _buildActionButton('🏍️', 'Rider Info', _showRiderInfo),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        Row(
          children: [
            Expanded(
              child: _buildActionButton('💳', 'Payment Info', _showPaymentInfo),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: _buildActionButton(
                '⚠️',
                'Report Item Issue',
                () {},
                isWarning: true,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButton(
    String emoji,
    String label,
    VoidCallback onTap, {
    bool isWarning = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 14.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(color: const Color(0xFFE8EAF6), width: 1),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: TextStyle(fontSize: 16.sp)),
            SizedBox(width: 6.w),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w500,
                  color: isWarning ? ColorConstant.red : ColorConstant.black,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  // Show order items bottom sheet
  void _showOrderItems() {
    Get.bottomSheet(
      Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20.r),
            topRight: Radius.circular(20.r),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Padding(
              padding: EdgeInsets.all(20.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Order Items',
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w600,
                      color: ColorConstant.black,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Get.back(),
                    child: Container(
                      padding: EdgeInsets.all(8.w),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F5F5),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.close,
                        size: 20.sp,
                        color: ColorConstant.black,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: const Color(0xFFF0F0F0)),
            // Items list
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ITEMS — #${controller.orderId.substring(0, controller.orderId.length > 8 ? 8 : controller.orderId.length).toUpperCase()}',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: ColorConstant.grey,
                        letterSpacing: 0.5,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    // Order items
                    ...controller.items
                        .map((item) => _buildOrderItem(item))
                        .toList(),
                    SizedBox(height: 24.h),
                    // Order summary
                    Text(
                      'ORDER SUMMARY',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: ColorConstant.grey,
                        letterSpacing: 0.5,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    _buildSummaryRow('Subtotal', controller.totalAmount),
                    SizedBox(height: 8.h),
                    _buildSummaryRow('Delivery Fee', 600), // Example fee
                    Divider(height: 24.h, color: const Color(0xFFF0F0F0)),
                    _buildSummaryRow(
                      'Total',
                      controller.totalAmount + 600,
                      isBold: true,
                    ),
                    SizedBox(height: 20.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      isDismissible: true,
      enableDrag: true,
      isScrollControlled: true,
    );
  }
  
  Widget _buildOrderItem(Map<String, dynamic> item) {
    final name = item['name'] ?? item['productName'] ?? 'Unknown Item';
    final quantity = item['quantity'] ?? 1;
    final price = item['price'] ?? item['amount'] ?? 0;
    final variant = item['variant'];
    final note = item['note'] ?? item['specialInstructions'];
    
    // Get image URL - try multiple possible fields
    final imageUrl = item['image'] ?? 
                     item['imageUrl'] ?? 
                     item['productImage'] ?? 
                     item['product']?['image'] ?? 
                     item['product']?['imageUrl'];
    
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product image
          Container(
            width: 48.w,
            height: 48.w,
            decoration: BoxDecoration(
              color: ColorConstant.grey.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: imageUrl != null && imageUrl.toString().isNotEmpty
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(8.r),
                    child: Image.network(
                      imageUrl.toString(),
                      width: 48.w,
                      height: 48.w,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(
                          Icons.restaurant,
                          size: 24.sp,
                          color: ColorConstant.grey,
                        );
                      },
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Center(
                          child: SizedBox(
                            width: 20.w,
                            height: 20.w,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                ColorConstant.brandColor,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  )
                : Icon(
                    Icons.restaurant,
                    size: 24.sp,
                    color: ColorConstant.grey,
                  ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                    color: ColorConstant.black,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'Qty: $quantity × ₦${_formatAmount(price.toDouble())}',
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w400,
                    color: ColorConstant.grey,
                  ),
                ),
                if (variant != null) ...[
                  SizedBox(height: 4.h),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: ColorConstant.brandColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                    child: Text(
                      variant.toString(),
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w500,
                        color: ColorConstant.brandColor,
                      ),
                    ),
                  ),
                ],
                if (note != null && note.toString().isNotEmpty) ...[
                  SizedBox(height: 4.h),
                  Text(
                    'Note: $note',
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w400,
                      color: ColorConstant.orange,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(width: 12.w),
          Text(
            '₦${_formatAmount((price * quantity).toDouble())}',
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w600,
              color: ColorConstant.black,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildSummaryRow(String label, double amount, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isBold ? 16.sp : 14.sp,
            fontWeight: isBold ? FontWeight.w600 : FontWeight.w400,
            color: ColorConstant.black,
          ),
        ),
        Text(
          '₦${_formatAmount(amount)}',
          style: TextStyle(
            fontSize: isBold ? 18.sp : 14.sp,
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w400,
            color: isBold ? ColorConstant.brandColor : ColorConstant.black,
          ),
        ),
      ],
    );
  }
  
  // Show customer info bottom sheet
  void _showCustomerInfo() {
    final customer = controller.order['customer'];
    final customerName = customer is Map
        ? (customer['name'] ?? customer['fullname'] ?? controller.customerName)
        : controller.customerName;
    final customerPhone = customer is Map
        ? (customer['phone'] ?? customer['phoneNumber'] ?? 'N/A')
        : 'N/A';
    final deliveryAddress = controller.customerLocation;
    final memberSinceText = controller.customerMemberSince;

    // Get customer initial
    final initial = customerName.isNotEmpty
        ? customerName.substring(0, 1).toUpperCase()
        : 'C';

    Get.bottomSheet(
      SafeArea(
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(Get.context!).size.height * 0.85,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20.r),
              topRight: Radius.circular(20.r),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Padding(
                padding: EdgeInsets.all(20.w),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Customer Information',
                      style: TextStyle(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w600,
                        color: ColorConstant.samantic,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Get.back(),
                      child: Container(
                        padding: EdgeInsets.all(8.w),
                        decoration: BoxDecoration(
                          color: ColorConstant.white,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.close,
                          size: 20.sp,
                          color: ColorConstant.black,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: const Color(0xFFF0F0F0)),
              // Customer info content - scrollable
              Flexible(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(20.w),
                  child: Column(
                    children: [
                      // Single unified customer card
                      Container(
                        padding: EdgeInsets.all(20.w),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8F9FA),
                          borderRadius: BorderRadius.circular(16.r),
                          border: Border.all(
                            color: const Color(0xFFE8EAF6),
                            width: 1,
                          ),
                        ),
                        child: Column(
                          children: [
                            // Customer avatar and name with action buttons
                            Row(
                              children: [
                                // Avatar
                                Container(
                                  width: 56.w,
                                  height: 56.w,
                                  decoration: BoxDecoration(
                                    color: ColorConstant.brandColor.withValues(
                                      alpha: 0.1,
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Text(
                                      initial,
                                      style: TextStyle(
                                        fontSize: 24.sp,
                                        fontWeight: FontWeight.w700,
                                        color: ColorConstant.brandColor,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                // Name
                                Expanded(
                                  child: Text(
                                    customerName,
                                    style: TextStyle(
                                      fontSize: 18.sp,
                                      fontWeight: FontWeight.w700,
                                      color: ColorConstant.black,
                                    ),
                                  ),
                                ),
                                // Call button
                                GestureDetector(
                                  onTap: () {
                                    // Handle call action
                                    Get.snackbar('Call', 'Calling $customerName...');
                                  },
                                  child: Container(
                                    width: 44.w,
                                    height: 44.w,
                                    decoration: BoxDecoration(
                                      color: ColorConstant.green,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.phone,
                                      size: 20.sp,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                // Message button
                                GestureDetector(
                                  onTap: () {
                                    // Handle message action
                                    Get.snackbar('Message', 'Messaging $customerName...');
                                  },
                                  child: Container(
                                    width: 44.w,
                                    height: 44.w,
                                    decoration: BoxDecoration(
                                      color: ColorConstant.brandColor,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.message,
                                      size: 20.sp,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 20.h),
                            // Divider
                            Divider(height: 1, color: const Color(0xFFE0E0E0)),
                            SizedBox(height: 20.h),
                            // Phone Number
                            _buildInfoRow(
                              icon: Icons.phone_outlined,
                              iconColor: ColorConstant.green,
                              label: 'Phone Number',
                              value: customerPhone,
                            ),
                            SizedBox(height: 16.h),
                            // Delivery Address
                            _buildInfoRow(
                              icon: Icons.location_on_outlined,
                              iconColor: ColorConstant.brandColor,
                              label: 'Delivery Address',
                              value: deliveryAddress,
                            ),
                            SizedBox(height: 16.h),
                            // Member Since
                            _buildInfoRow(
                              icon: Icons.calendar_today_outlined,
                              iconColor: ColorConstant.orange,
                              label: 'Member Since',
                              value: memberSinceText,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      isDismissible: true,
      enableDrag: true,
      isScrollControlled: true,
    );
  }

  // Show rider info bottom sheet
  void _showRiderInfo() {
    final rider = controller.order['rider'];
    if (rider == null) {
      Get.snackbar('Info', 'No rider assigned yet');
      return;
    }
    
    final riderName = rider['name'] ?? rider['fullname'] ?? 'Unknown Rider';
    final riderPhone = rider['phone'] ?? rider['phoneNumber'] ?? 'N/A';
    final plateNumber = rider['plateNumber'] ?? rider['vehiclePlateNumber'] ?? 'N/A';
    final rating = rider['rating'] ?? 0.0;
    final eta = rider['eta'] ?? controller.order['estimatedDeliveryTime'];
    final assignedOrder = '#${controller.orderId.substring(0, controller.orderId.length > 8 ? 8 : controller.orderId.length).toUpperCase()}';
    
    // Format ETA
    String etaText = 'N/A';
    if (eta != null) {
      try {
        if (eta is int) {
          etaText = '$eta min';
        } else if (eta is String) {
          // Try to parse if it's a duration or timestamp
          final minutes = int.tryParse(eta);
          if (minutes != null) {
            etaText = '$minutes min';
          } else {
            etaText = eta;
          }
        }
      } catch (e) {
        etaText = 'N/A';
      }
    }
    
    // Get rider initial
    final initial = riderName.isNotEmpty ? riderName.substring(0, 1).toUpperCase() : 'R';
    
    // Get rider location for map (mock data for now)
    final riderLat = rider['currentLocation']?['latitude'] ?? 0.0;
    final riderLng = rider['currentLocation']?['longitude'] ?? 0.0;
    final destinationLat = controller.order['deliveryAddress']?['latitude'] ?? 0.0;
    final destinationLng = controller.order['deliveryAddress']?['longitude'] ?? 0.0;
    
    Get.bottomSheet(
      Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20.r),
            topRight: Radius.circular(20.r),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Padding(
              padding: EdgeInsets.all(20.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Rider Information',
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w600,
                      color: ColorConstant.black,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Get.back(),
                    child: Container(
                      padding: EdgeInsets.all(8.w),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F5F5),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.close,
                        size: 20.sp,
                        color: ColorConstant.black,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: const Color(0xFFF0F0F0)),
            // Rider info content
            SingleChildScrollView(
              padding: EdgeInsets.all(20.w),
              child: Column(
                children: [
                  // Rider avatar and name with action buttons
                  Row(
                    children: [
                      // Avatar with motorcycle icon
                      Container(
                        width: 48.w,
                        height: 48.w,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF4E6),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text('🏍️', style: TextStyle(fontSize: 24.sp)),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      // Name
                      Expanded(
                        child: Text(
                          riderName,
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: ColorConstant.black,
                          ),
                        ),
                      ),
                      // Call button
                      GestureDetector(
                        onTap: () {
                          Get.snackbar('Call', 'Calling $riderName...');
                        },
                        child: Container(
                          width: 40.w,
                          height: 40.w,
                          decoration: BoxDecoration(
                            color: ColorConstant.green.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.phone,
                            size: 20.sp,
                            color: ColorConstant.green,
                          ),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      // Message button
                      GestureDetector(
                        onTap: () {
                          Get.snackbar('Message', 'Messaging $riderName...');
                        },
                        child: Container(
                          width: 40.w,
                          height: 40.w,
                          decoration: BoxDecoration(
                            color: ColorConstant.darkGrey.withValues(
                              alpha: 0.1,
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.message,
                            size: 20.sp,
                            color: ColorConstant.darkGrey,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 24.h),
                  // Rider details
                  _buildRiderInfoRow('Phone', riderPhone),
                  SizedBox(height: 16.h),
                  _buildRiderInfoRow('Plate Number', plateNumber),
                  SizedBox(height: 16.h),
                  _buildRiderInfoRow(
                    'Rating',
                    '⭐ ${rating.toStringAsFixed(1)}',
                  ),
                  SizedBox(height: 16.h),
                  _buildRiderInfoRow(
                    'ETA',
                    etaText,
                    valueColor: const Color(0xFF6366F1), // Purple/blue color
                  ),
                  SizedBox(height: 16.h),
                  _buildRiderInfoRow('Assigned Order', assignedOrder),
                  SizedBox(height: 24.h),
                  // Map placeholder
                  Container(
                    height: 180.h,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5E9), // Light green
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Stack(
                      children: [
                        // Map placeholder - you can integrate actual map here
                        Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.map_outlined,
                                size: 48.sp,
                                color: ColorConstant.green.withValues(
                                  alpha: 0.3,
                                ),
                              ),
                              SizedBox(height: 8.h),
                              Text(
                                'Rider Location Map',
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color: ColorConstant.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Route visualization (simplified)
                        Positioned(
                          left: 40.w,
                          top: 60.h,
                          child: Container(
                            width: 32.w,
                            height: 32.w,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFA726), // Orange
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: Center(
                              child: Text(
                                '🏍️',
                                style: TextStyle(fontSize: 16.sp),
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          right: 40.w,
                          top: 60.h,
                          child: Container(
                            width: 32.w,
                            height: 32.w,
                            decoration: BoxDecoration(
                              color: const Color(0xFF6366F1), // Purple
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: Icon(
                              Icons.location_on,
                              color: Colors.white,
                              size: 18.sp,
                            ),
                          ),
                        ),
                        // ETA badge at bottom
                        Positioned(
                          bottom: 12.h,
                          left: 0,
                          right: 0,
                          child: Center(
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12.w,
                                vertical: 6.h,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20.r),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.1),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.motorcycle,
                                    size: 16.sp,
                                    color: const Color(0xFFFFA726),
                                  ),
                                  SizedBox(width: 6.w),
                                  Text(
                                    '$etaText to destination',
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w600,
                                      color: ColorConstant.black,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 20.h),
                ],
              ),
            ),
          ],
        ),
      ),
      isDismissible: true,
      enableDrag: true,
      isScrollControlled: true,
    );
  }
  
  Widget _buildRiderInfoRow(String label, String value, {Color? valueColor}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w400,
              color: ColorConstant.grey,
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: Text(
            value,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              color: valueColor ?? ColorConstant.black,
            ),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }
  
  // Show payment info bottom sheet
  void _showPaymentInfo() {
    final payment = controller.order['payment'];
    final amountPaid = controller.totalAmount;
    final paymentMethod = payment?['method'] ?? payment?['paymentMethod'] ?? 'Wallet';
    final reference = payment?['reference'] ?? payment?['transactionReference'] ?? 'N/A';
    final paidAt = payment?['paidAt'] ?? payment?['createdAt'] ?? controller.order['createdAt'];
    final paymentStatus = payment?['status'] ?? 'paid';
    
    // Format paid at time
    String paidAtText = 'N/A';
    if (paidAt != null) {
      try {
        DateTime date;
        if (paidAt is String) {
          date = DateTime.parse(paidAt);
        } else if (paidAt is DateTime) {
          date = paidAt;
        } else {
          date = DateTime.now();
        }
        paidAtText = DateFormat('HH:mm').format(date);
      } catch (e) {
        paidAtText = 'N/A';
      }
    }
    
    // Calculate breakdown
    final items = controller.items;
    double subtotal = 0;
    for (var item in items) {
      final price = (item['price'] ?? item['amount'] ?? 0).toDouble();
      final quantity = (item['quantity'] ?? 1).toInt();
      subtotal += price * quantity;
    }
    
    final deliveryFee = controller.order['deliveryFee'] ?? 600;
    final total = subtotal + deliveryFee;
    
    // Settlement calculation (15% platform fee)
    final platformFeePercent = 15;
    final platformFee = (subtotal * platformFeePercent / 100).round();
    final vendorEarnings = subtotal - platformFee;
    
    // Settlement date - typically 7 days after delivery
    final settlementDate = DateTime.now().add(const Duration(days: 7));
    final settlementDateText = DateFormat('EEEE, HH:mm').format(settlementDate);
    
    Get.bottomSheet(
      Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(16.r),
            topRight: Radius.circular(16.r),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Padding(
              padding: EdgeInsets.all(20.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Payment Information',
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w600,
                      color: ColorConstant.black,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Get.back(),
                    child: Container(
                      padding: EdgeInsets.all(8.w),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F5F5),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.close,
                        size: 20.sp,
                        color: ColorConstant.black,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Payment info content
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Amount Paid Card
                    Container(
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(
                          color: const Color(0xFFE0E0E0),
                          width: 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                    Text(
                      'Amount Paid',
                      style: TextStyle(
                              fontSize: 11.sp,
                        fontWeight: FontWeight.w400,
                              color: ColorConstant.lighengrey,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '₦${_formatAmount(amountPaid)}',
                          style: TextStyle(
                                  fontSize: 24.sp,
                            fontWeight: FontWeight.w700,
                                  color: ColorConstant.blackGrey,
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 6.h,
                          ),
                          decoration: BoxDecoration(
                                  color: ColorConstant.green.withValues(
                                    alpha: 0.1,
                                  ),
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          child: Text(
                            paymentStatus == 'paid' ? 'Paid' : paymentStatus.toUpperCase(),
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                              color: ColorConstant.green,
                            ),
                          ),
                        ),
                      ],
                    ),
                          Divider(height: 24.h, color: const Color(0xFFE0E0E0)),
                          _buildPaymentInfoRow(
                            'Order Number',
                            controller.orderNumber,
                          ),
                          SizedBox(height: 12.h),
                          _buildPaymentInfoRow(
                            'Method',
                            _getPaymentMethodDisplay(paymentMethod),
                          ),
                          SizedBox(height: 12.h),
                          _buildPaymentInfoRow('Reference', reference),
                          SizedBox(height: 12.h),
                          _buildPaymentInfoRow('Paid At', paidAtText),
                        ],
                      ),
                    ),
                    SizedBox(height: 16.h),

                    // Price Breakdown Card
                    Container(
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(
                          color: const Color(0xFFE0E0E0),
                          width: 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Price Breakdown',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: ColorConstant.black,
                          ),
                        ),
                        Icon(
                          Icons.keyboard_arrow_up,
                          size: 20.sp,
                          color: ColorConstant.grey,
                        ),
                      ],
                    ),
                          Divider(height: 24.h, color: const Color(0xFFE0E0E0)),
                          _buildPaymentInfoRow(
                            'Subtotal',
                            '₦${_formatAmount(subtotal.toInt())}',
                          ),
                    SizedBox(height: 12.h),
                          _buildPaymentInfoRow(
                            'Delivery Fee',
                            '₦${_formatAmount(deliveryFee)}',
                          ),
                          Divider(height: 24.h, color: const Color(0xFFE0E0E0)),
                    _buildPaymentInfoRow(
                      'Total',
                      '₦${_formatAmount(total.toInt())}',
                      labelBold: true,
                            valueColor: const Color(0xFF6366F1),
                    ),
                        ],
                      ),
                    ),
                    SizedBox(height: 16.h),

                    // Settlement Card
                    Container(
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(
                          color: const Color(0xFFE0E0E0),
                          width: 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                    Text(
                      'SETTLEMENT',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: ColorConstant.grey,
                        letterSpacing: 0.5,
                      ),
                    ),
                          Divider(height: 24.h, color: const Color(0xFFE0E0E0)),
                    _buildPaymentInfoRow(
                      'Vendor Earnings',
                      '₦${_formatAmount(vendorEarnings)}',
                            valueColor: const Color(0xFF6366F1),
                    ),
                    SizedBox(height: 12.h),
                    _buildPaymentInfoRow(
                      'Platform Fee ($platformFeePercent%)',
                      '₦${_formatAmount(platformFee)}',
                    ),
                          Divider(height: 24.h, color: const Color(0xFFE0E0E0)),
                    _buildPaymentInfoRow(
                      'Payout Status',
                      'Pending settlement',
                      valueColor: ColorConstant.grey,
                    ),
                    SizedBox(height: 12.h),
                    _buildPaymentInfoRow(
                      'Settlement Date',
                      settlementDateText,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 20.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      isDismissible: true,
      enableDrag: true,
      isScrollControlled: true,
    );
  }
  
  String _getPaymentMethodDisplay(String method) {
    final methodLower = method.toLowerCase();
    if (methodLower.contains('wallet')) {
      return '🪙 Wallet';
    } else if (methodLower.contains('card')) {
      return '💳 Card';
    } else if (methodLower.contains('bank')) {
      return '🏦 Bank Transfer';
    } else if (methodLower.contains('cash')) {
      return '💵 Cash';
    }
    return '💳 $method';
  }
  
  Widget _buildPaymentInfoRow(
    String label,
    String value, {
    bool labelBold = false,
    Color? valueColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: labelBold ? FontWeight.w600 : FontWeight.w400,
              color: ColorConstant.grey,
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: Text(
            value,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              color: valueColor ?? ColorConstant.black,
            ),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }
  
  Widget _buildCustomerInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w400,
              color: ColorConstant.grey,
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: Text(
            value,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              color: ColorConstant.black,
            ),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }

  Widget _buildCustomerInfoCard({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
  }) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: const Color(0xFFE8EAF6),
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40.w,
            height: 40.w,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(
              icon,
              size: 20.sp,
              color: iconColor,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                    color: ColorConstant.grey,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: ColorConstant.black,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36.w,
          height: 36.w,
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Icon(
            icon,
            size: 18.sp,
            color: iconColor,
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                  color: ColorConstant.grey,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: ColorConstant.black,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
  
  // Show timeline bottom sheet
  void _showTimeline() {
    Get.bottomSheet(
      Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20.r),
            topRight: Radius.circular(20.r),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Padding(
              padding: EdgeInsets.all(20.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Order Timeline',
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w600,
                      color: ColorConstant.black,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Get.back(),
                    child: Container(
                      padding: EdgeInsets.all(8.w),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F5F5),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.close,
                        size: 20.sp,
                        color: ColorConstant.black,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: const Color(0xFFF0F0F0)),
            // Timeline list
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TIMELINE',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: ColorConstant.grey,
                        letterSpacing: 0.5,
                      ),
                    ),
                    SizedBox(height: 20.h),
                    ...controller.timeline.asMap().entries.map((entry) {
                      final index = entry.key;
                      final event = entry.value;
                      final isLast = index == controller.timeline.length - 1;
                      return _buildTimelineItem(event, isLast);
                    }).toList(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      isDismissible: true,
      enableDrag: true,
      isScrollControlled: true,
    );
  }
  
  Widget _buildTimelineItem(Map<String, dynamic> event, bool isLast) {
    final title = event['title'] ?? '';
    final actor = event['actor'];
    final description = event['description'] ?? '';
    final timestamp = event['timestamp'];
    final completed = event['completed'] ?? false;
    
    // Format time
    String timeText = '—';
    if (timestamp != null) {
      try {
        DateTime dateTime;
        if (timestamp is String) {
          dateTime = DateTime.parse(timestamp);
        } else if (timestamp is DateTime) {
          dateTime = timestamp;
        } else {
          dateTime = DateTime.now();
        }
        timeText = DateFormat('HH:mm').format(dateTime);
      } catch (e) {
        timeText = '—';
      }
    }
    
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Timeline indicator column
        SizedBox(
          width: 24.w,
          child: Column(
            children: [
              Container(
                width: 24.w,
                height: 24.w,
                decoration: BoxDecoration(
                  color: completed ? ColorConstant.green : Colors.white,
                  border: completed 
                      ? null 
                      : Border.all(
                          color: ColorConstant.grey.withValues(alpha: 0.3),
                          width: 2,
                        ),
                  shape: BoxShape.circle,
                ),
                child: completed
                    ? Icon(Icons.check, size: 14.sp, color: Colors.white)
                    : null,
              ),
              if (!isLast)
                Container(
                  width: 2,
                  height: 40.h,
                  margin: EdgeInsets.symmetric(vertical: 4.h),
                  color: ColorConstant.grey.withValues(alpha: 0.2),
                ),
            ],
          ),
        ),
        SizedBox(width: 12.w),
        // Timeline content
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : 16.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w700,
                          color: ColorConstant.black,
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      timeText,
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w400,
                        color: ColorConstant.grey,
                      ),
                    ),
                  ],
                ),
                if (actor != null && actor.toString().isNotEmpty) ...[
                  SizedBox(height: 4.h),
                  Text(
                    actor,
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w500,
                      color: ColorConstant.green,
                    ),
                  ),
                ],
                if (description.isNotEmpty) ...[
                  SizedBox(height: 2.h),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w400,
                      color: ColorConstant.grey.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomActions() {
    return GetBuilder<OrderDetailsController>(
      builder: (_) {
        final status = controller.status;
        final canCompletePickup = status == 'ready' && controller.isPickupOrder;

        if (status != 'awaiting' &&
            status != 'accepted' &&
            !canCompletePickup) {
          return const SizedBox.shrink();
        }

        return Container(
          padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 20.h),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 8,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Primary action button
              if (status == 'awaiting')
                Obx(
                  () => _buildPrimaryButton(
                    'Accept Order',
                    ColorConstant.brandColor,
                    controller.acceptOrder,
                  ),
                )
              else if (status == 'accepted')
                Obx(
                  () => _buildPrimaryButton(
                    'Mark as Ready',
                    ColorConstant.brandColor,
                    controller.showReadinessChecklist,
                  ),
                )
              else if (canCompletePickup)
                Obx(
                  () => _buildPrimaryButton(
                    'Complete Order',
                    ColorConstant.green,
                    controller.showCompleteOrderDialog,
                  ),
                ),

              // Cancel button
              if (status == 'awaiting' || status == 'accepted') ...[
                SizedBox(height: 12.h),
                Obx(
                  () => GestureDetector(
                    onTap: controller.isLoading.value
                        ? null
                        : controller.cancelOrder,
                    child: Text(
                      'Cancel Order',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: ColorConstant.red,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildPrimaryButton(String text, Color color, VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity,
      height: 52.h,
      child: ElevatedButton(
        onPressed: controller.isLoading.value ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
          elevation: 0,
        ),
        child: controller.isLoading.value
            ? SizedBox(
                width: 24.w,
                height: 24.h,
                child: const CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Text(
                text,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
      ),
    );
  }
}
