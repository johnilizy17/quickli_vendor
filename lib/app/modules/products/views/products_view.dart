import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../constants/color_constant.dart';
import '../controllers/products_controller.dart';

class ProductsView extends GetView<ProductsController> {
  const ProductsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: RefreshIndicator(
          color: ColorConstant.brandColor,
          onRefresh: () async {
            await controller.loadProducts();
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 20.h),
                  _buildHeader(),
                  SizedBox(height: 24.h),
                  _buildStatsCards(),
                  SizedBox(height: 24.h),
                  _buildProductStatusSection(),
                  SizedBox(height: 24.h),
                  _buildActionButtons(),
                  SizedBox(height: 24.h),
                  _buildTopProductsSection(),
                  SizedBox(height: 32.h),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        GestureDetector(
          onTap: () => Get.offAllNamed('/wrapper'),
          child: Container(
            width: 40.w,
            height: 40.h,
            child: const Icon(
              Icons.arrow_back_ios_new,
              size: 20,
            ),
          ),
        ),
        SizedBox(width: 12.w),
        Text(
          'Products',
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.w700,
            color: ColorConstant.black,
          ),
        ),
        const Spacer(),
        GestureDetector(
          onTap: controller.addNewProduct,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: ColorConstant.gradientStart,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Row(
              children: [
                Icon(Icons.add, color: Colors.white, size: 18.sp),
                SizedBox(width: 4.w),
                Text(
                  'Add Product',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsCards() {
    return Obx(() => Row(
      children: [
        Expanded(
          child: _buildStatCard(
            title: 'Revenue (7d)',
            value: controller.isStatsLoading.value
                ? '...'
                : controller.revenue.value,
            change: controller.revenueChange.value,
            isPositive: controller.revenue7dChange.value >= 0,
          ),
        ),
        SizedBox(width: 16.w),
        Expanded(
          child: _buildStatCard(
            title: 'Orders (7d)',
            value: controller.isStatsLoading.value
                ? '...'
                : controller.ordersCount.value,
            change: controller.ordersChange.value,
            isPositive: true,
          ),
        ),
      ],
    ));
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required String change,
    required bool isPositive,
  }) {
    final isLoading = value == '...';
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w400,
              color: ColorConstant.lighengrey,
            ),
          ),
          SizedBox(height: 8.h),
          isLoading
              ? Container(
                  height: 24.h,
                  width: 80.w,
                  decoration: BoxDecoration(
                    color: ColorConstant.lightestGrey,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                )
              : Text(
                  value,
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w700,
                    color: ColorConstant.blackGrey,
                  ),
                ),
          SizedBox(height: 4.h),
          if (change.isNotEmpty)
            Text(
              change,
              style: TextStyle(
                fontSize: 10.sp,
                fontWeight: FontWeight.w600,
                color: isPositive ? ColorConstant.deepGreen : ColorConstant.red,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildProductStatusSection() {
    return Obx(() => Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'PRODUCT STATUS',
            style: TextStyle(
              fontSize: 10.sp,
              fontWeight: FontWeight.w700,
              color: ColorConstant.lighengrey,
              letterSpacing: 0.5,
            ),
          ),
          SizedBox(height: 16.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatusItem(
                count: controller.activeProductsCount.value.toString(),
                label: 'Active',
                color: ColorConstant.deepGreen,
              ),
              _buildStatusItem(
                count: controller.inactiveProductsCount.value.toString(),
                label: 'Inactive',
                color: ColorConstant.grey,
              ),
              _buildStatusItem(
                count: controller.outOfStockCount.value.toString(),
                label: 'Out of stock',
                color: ColorConstant.redWine,
              ),
              _buildStatusItem(
                count: controller.allProductsCount.value.toString(),
                label: 'All',
                color: ColorConstant.gradientStart,
              ),
            ],
          ),
        ],
      ),
    ));
  }

  Widget _buildStatusItem({
    required String count,
    required String label,
    required Color color,
  }) {
    return Column(
      children: [
        Text(
          count,
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          label,
          style: TextStyle(
            fontSize: 8.sp,
            fontWeight: FontWeight.w400,
            color: ColorConstant.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: _buildActionButton(
            emoji: '🏷️',
            label: 'Manage Category',
            onTap: controller.manageCategory,
            color: ColorConstant.orange,
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: _buildActionButton(
            emoji: '➕',
            label: 'Add New Product',
            onTap: controller.addNewProduct,
            color: ColorConstant.brandColor,
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: _buildActionButton(
            emoji: '📋',
            label: 'View All Products',
            onTap: controller.viewAllProducts,
            color: ColorConstant.green,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required String emoji,
    required String label,
    required VoidCallback onTap,
    required Color color,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 16.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: ColorConstant.borderColor,
            width: 1,
          ),
        ),
        child: Column(
          children: [
            Container(
              width: 48.w,
              height: 48.w,
              child: Center(
                child: Text(
                  emoji,
                  style: TextStyle(fontSize: 24.sp),
                ),
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.w500,
                color: ColorConstant.black,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopProductsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'TOP PRODUCTS THIS WEEK',
              style: TextStyle(
                fontSize: 10.sp,
                fontWeight: FontWeight.w700,
                color: ColorConstant.lighengrey,
                letterSpacing: 0.5,
              ),
            ),
            GestureDetector(
              onTap: controller.viewAllProducts,
              child: Text(
                'View all',
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w600,
                  color: ColorConstant.gradientStart,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 16.h),
        Obx(() {
          if (controller.isStoreLoading.value && controller.topProducts.isEmpty) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(40.h),
                child: CircularProgressIndicator(
                  color: ColorConstant.brandColor,
                ),
              ),
            );
          }
          
          if (controller.topProducts.isEmpty) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(40.h),
                child: Column(
                  children: [
                    Text(
                      '📦',
                      style: TextStyle(fontSize: 48.sp),
                    ),
                    SizedBox(height: 12.h),
                    Text(
                      'No products yet',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: ColorConstant.grey,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'Add your first product to get started',
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: ColorConstant.lighengrey,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
          
          return ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: controller.topProducts.length,
            separatorBuilder: (context, index) => SizedBox(height: 12.h),
            itemBuilder: (context, index) {
              final product = controller.topProducts[index];
              return _buildProductItem(
                rank: index + 1,
                product: product,
              );
            },
          );
        }),
      ],
    );
  }

  Widget _buildProductItem({
    required int rank,
    required Map<String, dynamic> product,
  }) {
    return GestureDetector(
      onTap: () => Get.toNamed('/products/detail', arguments: product),
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: ColorConstant.lightestGrey,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            // Rank
            Container(
              width: 28.w,
              height: 28.w,
              child: Center(
                child: Text(
                  rank.toString(),
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                    color: ColorConstant.greyTick,
                  ),
                ),
              ),
            ),
            SizedBox(width: 12.w),
            // Product image placeholder
            Container(
              width: 48.w,
              height: 48.w,
              decoration: BoxDecoration(
                color: ColorConstant.lightestGrey,
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: product['image'] != null && product['image'].isNotEmpty
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(8.r),
                      child: Image.network(
                        product['image'],
                        fit: BoxFit.cover,
                      ),
                    )
                  : Icon(
                      Icons.fastfood,
                      color: ColorConstant.darkGrey,
                      size: 24.sp,
                    ),
            ),
            SizedBox(width: 12.w),
            // Product details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product['name'],
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: ColorConstant.blackBold,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    '${product['orders']} · ${product['revenue']}',
                    style: TextStyle(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w400,
                      color: ColorConstant.lighengrey,
                    ),
                  ),
                ],
              ),
            ),
            // Status badge
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: ColorConstant.greenCard,
                borderRadius: BorderRadius.circular(26823.r),
              ),
              child: Text(
                product['status'],
                style: TextStyle(
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w700,
                  color: ColorConstant.deepGreen,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}