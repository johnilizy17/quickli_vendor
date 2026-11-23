import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import '../../../constants/color_constant.dart';
import '../controllers/orders_controller.dart';

class OrdersView extends GetView<OrdersController> {
  const OrdersView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: 20.h),
            _buildHeader(),
            SizedBox(height: 24.h),
            _buildTabBar(),
            SizedBox(height: 16.h),
            Expanded(child: _buildOrderList()),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Obx(() {
        if (controller.isSearching.value) {
          // Search mode - show search field
          return Row(
            children: [
              Expanded(
                child: Container(
                  height: 44.h,
                  decoration: BoxDecoration(
                    color: ColorConstant.greyCard,
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: TextField(
                    controller: controller.searchController,
                    autofocus: true,
                    onChanged: controller.updateSearch,
                    decoration: InputDecoration(
                      hintText: 'Search orders...',
                      hintStyle: TextStyle(
                        fontSize: 14.sp,
                        color: ColorConstant.darkGrey,
                      ),
                      prefixIcon: Icon(
                        Icons.search,
                        size: 20.sp,
                        color: ColorConstant.darkGrey,
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 12.h,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              GestureDetector(
                onTap: controller.toggleSearch,
                child: Container(
                  width: 44.w,
                  height: 44.h,
                  decoration: BoxDecoration(
                    color: ColorConstant.greyCard,
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: const Center(
                    child: Icon(Icons.close, size: 20),
                  ),
                ),
              ),
            ],
          );
        }
        
        // Normal mode - show title and search button
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Back button and title grouped together
            Row(
              children: [
                GestureDetector(
                  onTap: () {
                    // Navigate to home (wrapper with index 0)
                    Get.offAllNamed('/wrapper');
                  },
                  child: Container(
                    width: 40.w,
                    height: 40.h,
                    child: const Icon(Icons.arrow_back_ios_new, size: 24),
                  ),
                ),
                SizedBox(width: 12.w),
                Text(
                  'Orders',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: ColorConstant.samantic,
                  ),
                ),
              ],
            ),
            // Search button
            GestureDetector(
              onTap: controller.toggleSearch,
              child: Container(
                width: 40.w,
                height: 40.h,
                decoration: BoxDecoration(
                  color: ColorConstant.greyCard,
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Center(
                  child: SvgPicture.asset(
                    'asset/svg/search.svg',
                    width: 20.w,
                    height: 20.h,
                  ),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildTabBar() {
    return SizedBox(
      height: 44.h,
      child: Obx(
        () => ListView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          children: [
            _buildTab('All', controller.getTabCount('All')),
            SizedBox(width: 8.w),
            _buildTab('awaiting', controller.getTabCount('awaiting')),
            SizedBox(width: 8.w),
            _buildTab('accepted', controller.getTabCount('accepted')),
            SizedBox(width: 8.w),
            _buildTab('ready', controller.getTabCount('ready')),
            SizedBox(width: 8.w),
            _buildTab('completed', controller.getTabCount('completed')),
            SizedBox(width: 8.w),
            _buildTab('cancelled', controller.getTabCount('cancelled')),
          ],
        ),
      ),
    );
  }

  Widget _buildTab(String label, int count) {
    final isSelected = controller.selectedTab.value == label;
    // Capitalize first letter for display
    final displayLabel = label == 'All' ? label : label[0].toUpperCase() + label.substring(1);
    
    return GestureDetector(
      onTap: () => controller.selectedTab.value = label,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: isSelected
              ? ColorConstant.brandColor
              : ColorConstant.whiteCard,
          borderRadius: BorderRadius.circular(44.r),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              displayLabel,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : ColorConstant.black,
              ),
            ),
            SizedBox(width: 6.w),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.white.withValues(alpha: 0.2)
                    : ColorConstant.darkGrey.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Text(
                count.toString(),
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? Colors.white : ColorConstant.darkGrey,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderList() {
    return Obx(() {
      if (controller.isLoading) {
        return const Center(child: CircularProgressIndicator());
      }

      final orders = controller.filteredOrders;
      if (orders.isEmpty) {
        return RefreshIndicator(
          onRefresh: controller.refreshOrders,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: SizedBox(
              height: Get.height * 0.5,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.receipt_long_outlined,
                      size: 64.sp,
                      color: ColorConstant.lightGrey,
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      'No orders yet',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: ColorConstant.darkGrey,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }

      return RefreshIndicator(
        onRefresh: controller.refreshOrders,
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          itemCount: orders.length,
          separatorBuilder: (context, index) => SizedBox(height: 12.h),
          itemBuilder: (context, index) {
            final order = orders[index];
            return _buildOrderCard(order);
          },
        ),
      );
    });
  }

  Widget _buildOrderCard(Map<String, dynamic> order) {
    // Safely extract values with fallbacks
    final orderId = order['orderId'] ?? order['orderNumber'] ?? order['_id'] ?? 'N/A';
    final status = order['status'] ?? 'unknown';

    // Address lives at dropoff.address per the Order model
    final dropoff = order['dropoff'];
    final location = (dropoff is Map ? dropoff['address'] : null)
        ?? order['deliveryAddress']?['address']
        ?? order['address']
        ?? 'No address';

    // Define status colors for backend statuses: awaiting, accepted, ready, completed, cancelled
    Color statusColor = ColorConstant.brandColor;
    if (status == 'awaiting') {
      statusColor = ColorConstant.orange;
    } else if (status == 'accepted') {
      statusColor = ColorConstant.brandColor;
    } else if (status == 'ready') {
      statusColor = ColorConstant.green;
    } else if (status == 'completed') {
      statusColor = ColorConstant.darkGrey;
    } else if (status == 'cancelled') {
      statusColor = ColorConstant.red;
    }

    return GestureDetector(
      onTap: () {
        // Navigate to order details
        Get.toNamed('/orders/detail', arguments: order);
      },
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: ColorConstant.borderColor, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order ID and Status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  orderId.toString(),
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.bold,
                    color: ColorConstant.blackGrey,
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 4.h,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Center(
                    child: Text(
                      status.toString().toUpperCase(),
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                        color: statusColor,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            // Location
            Row(
              children: [
                Icon(Icons.location_on, size: 16.sp, color: ColorConstant.red),
                SizedBox(width: 4.w),
                Expanded(
                  child: Text(
                    location.toString(),
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w500,
                      color: ColorConstant.darkGrey,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            // Customer
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 24.w,
                      height: 24.w,
                      decoration: BoxDecoration(
                        color: ColorConstant.brandColor.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          (order['customer']?['name'] ?? order['customer'] ?? order['customerName'] ?? 'N')
                              .toString()
                              .substring(0, 1)
                              .toUpperCase(),
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            color: ColorConstant.brandColor,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      (order['customer']?['name'] ?? order['customer'] ?? order['customerName'] ?? 'Guest').toString(),
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: ColorConstant.black,
                      ),
                    ),
                  ],
                ),
                Container(
                  child: Text(
                    (order['orderType'] ?? order['type'] ?? 'Delivery').toString().toUpperCase(),
                    style: TextStyle(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w400,
                      color: ColorConstant.grey,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Divider(height: 1, color: ColorConstant.lightestGrey),
            SizedBox(height: 12.h),
            // Items and Total
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${(order['items']?.length ?? order['itemsCount'] ?? order['totalItems'] ?? 0)} items',
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w500,
                    color: ColorConstant.darkGrey,
                  ),
                ),
                Row(
                  children: [
                    Text(
                      '₦${_formatAmount(order['total'] ?? order['totalAmount'] ?? order['amount'] ?? 0)}',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                        color: ColorConstant.black,
                      ),
                    ),
                    SizedBox(width: 6.w),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: _paymentColor(order).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                      child: Text(
                        _paymentLabel(order),
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w600,
                          color: _paymentColor(order),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 8.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.access_time,
                      size: 14.sp,
                      color: ColorConstant.darkGrey,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      'Prep ${order['prepTime'] ?? order['preparationTime'] ?? '20 min'}',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w500,
                        color: ColorConstant.darkGrey,
                      ),
                    ),
                    if ((order['elapsed'] ?? order['elapsedTime']) != null) ...[
                      Text(
                        ' · ${order['elapsed'] ?? order['elapsedTime']}',
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                          color: ColorConstant.darkGrey,
                        ),
                      ),
                    ],
                  ],
                ),
                Text(
                  controller.formatTime(order['createdAt'] ?? order['time'] ?? order['orderTime']),
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                    color: ColorConstant.darkGrey,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatAmount(dynamic amount) {
    final value = amount is num ? amount : double.tryParse(amount.toString()) ?? 0;
    return value.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
  }

  Color _paymentColor(Map<String, dynamic> order) {
    final payment = order['payment'];
    final status = (payment is Map ? payment['status'] : order['paid']) ?? '';
    switch (status.toString().toLowerCase()) {
      case 'successful':
      case true:
        return ColorConstant.green;
      case 'pending':
        return ColorConstant.orange;
      case 'failed':
        return ColorConstant.red;
      default:
        return ColorConstant.orange;
    }
  }

  String _paymentLabel(Map<String, dynamic> order) {
    final payment = order['payment'];
    final status = (payment is Map ? payment['status'] : order['paid']) ?? '';
    switch (status.toString().toLowerCase()) {
      case 'successful':
      case true:
        return 'Paid';
      case 'pending':
        return 'Pending';
      case 'failed':
        return 'Failed';
      default:
        return 'Pending';
    }
  }
}
