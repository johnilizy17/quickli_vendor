import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../constants/color_constant.dart';
import '../controllers/product_details_controller.dart';

class ProductDetailsView extends GetView<ProductDetailsController> {
  const ProductDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildProductImage(),
                    Padding(
                      padding: EdgeInsets.all(20.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildProductHeader(),
                          SizedBox(height: 16.h),
                          _buildDescription(),
                          SizedBox(height: 24.h),
                          _buildActionButtons(),
                          SizedBox(height: 24.h),
                          _buildAvailabilityToggle(),
                          SizedBox(height: 24.h),
                          _buildStats(),
                          SizedBox(height: 24.h),
                          _buildPricingSection(),
                          SizedBox(height: 24.h),
                          _buildBranchAvailability(),
                          SizedBox(height: 20.h),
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
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () => Get.back(),
            child: Container(
              width: 40.w,
              height: 40.h,
              child: const Icon(Icons.arrow_back_ios_new, size: 20),
            ),
          ),
          GestureDetector(
            onTap: controller.editProduct,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
              decoration: BoxDecoration(
                color: ColorConstant.brandColor,
                borderRadius: BorderRadius.circular(24.r),
              ),
              child: Row(
                children: [
                  Icon(Icons.edit, color: Colors.white, size: 16.sp),
                  SizedBox(width: 6.w),
                  Text(
                    'Edit',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductImage() {
    return Container(
      width: double.infinity,
      height: 200.h,
      margin: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: ColorConstant.lightestGrey,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: controller.product['image'] != null &&
              controller.product['image'].toString().isNotEmpty
          ? ClipRRect(
              borderRadius: BorderRadius.circular(16.r),
              child: Image.network(
                controller.product['image'],
                fit: BoxFit.cover,
              ),
            )
          : Center(
              child: Icon(
                Icons.fastfood,
                size: 64.sp,
                color: ColorConstant.grey,
              ),
            ),
    );
  }

  Widget _buildProductHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                controller.product['name'] ?? 'Product Name',
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w700,
                  color: ColorConstant.black,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                'PRD 001 · ${controller.product['category'] ?? 'Category'}',
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w400,
                  color: ColorConstant.grey,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
          decoration: BoxDecoration(
            color: ColorConstant.green.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20.r),
          ),
          child: Text(
            controller.product['status'] ?? 'Active',
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: ColorConstant.green,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDescription() {
    return Text(
      controller.product['description'] ?? 'No description available.',
      style: TextStyle(
        fontSize: 14.sp,
        fontWeight: FontWeight.w400,
        color: ColorConstant.darkGrey,
        height: 1.5,
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: _buildActionButton(
            icon: Icons.add_box_outlined,
            label: 'Manage Add-ons',
            onTap: controller.manageAddOns,
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: _buildActionButton(
            icon: Icons.edit_outlined,
            label: 'Edit Product',
            onTap: controller.editProductDetails,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 14.h),
        decoration: BoxDecoration(
          color: ColorConstant.whiteCard,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: ColorConstant.borderColor),
        ),
        child: Column(
          children: [
            Icon(icon, size: 24.sp, color: ColorConstant.brandColor),
            SizedBox(height: 6.h),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
                color: ColorConstant.black,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvailabilityToggle() {
    return Obx(() => Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: ColorConstant.whiteCard,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: ColorConstant.borderColor),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Product available',
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                    color: ColorConstant.black,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  controller.isAvailable.value
                      ? 'Customers can order this product'
                      : 'Product is paused from ordering',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w400,
                    color: controller.isAvailable.value 
                        ? ColorConstant.green 
                        : ColorConstant.grey,
                  ),
                ),
              ],
            ),
          ),
          if (controller.isTogglingAvailability.value)
            SizedBox(
              width: 20.w,
              height: 20.h,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(
                  ColorConstant.brandColor,
                ),
              ),
            )
          else
            Switch(
              value: controller.isAvailable.value,
              onChanged: (value) => controller.toggleAvailability(),
              activeColor: ColorConstant.brandColor,
            ),
        ],
      ),
    ));
  }

  Widget _buildStats() {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            value: controller.product['orders']?.toString() ?? '142',
            label: 'Orders (7d)',
          ),
        ),
        SizedBox(width: 16.w),
        Expanded(
          child: _buildStatCard(
            value: '₦${_formatAmount(controller.product['revenue'] ?? 639000)}',
            label: 'Revenue (7d)',
          ),
        ),
        SizedBox(width: 16.w),
        Expanded(
          child: _buildStatCard(
            value: '${controller.product['prepTime'] ?? 18}min',
            label: 'Prep time',
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({required String value, required String label}) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: ColorConstant.whiteCard,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: ColorConstant.borderColor),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.w700,
              color: ColorConstant.black,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w500,
              color: ColorConstant.grey,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPricingSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'PRICING & VARIANTS',
          style: TextStyle(
            fontSize: 11.sp,
            fontWeight: FontWeight.w600,
            color: ColorConstant.grey,
            letterSpacing: 0.5,
          ),
        ),
        SizedBox(height: 12.h),
        if (controller.product['variants'] != null)
          ...((controller.product['variants'] as List).map((variant) =>
              _buildVariantItem(variant))),
      ],
    );
  }

  Widget _buildVariantItem(Map<String, dynamic> variant) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: ColorConstant.whiteCard,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: ColorConstant.borderColor),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              variant['name'] ?? 'Regular',
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: ColorConstant.black,
              ),
            ),
          ),
          Text(
            '${variant['stock'] ?? 0} in stock',
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w500,
              color: ColorConstant.grey,
            ),
          ),
          SizedBox(width: 16.w),
          Text(
            '₦${_formatAmount(variant['price'] ?? 0)}',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
              color: ColorConstant.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBranchAvailability() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'BRANCH AVAILABILITY',
          style: TextStyle(
            fontSize: 11.sp,
            fontWeight: FontWeight.w600,
            color: ColorConstant.grey,
            letterSpacing: 0.5,
          ),
        ),
        SizedBox(height: 12.h),
        if (controller.product['branches'] != null)
          ...((controller.product['branches'] as List).map((branch) =>
              _buildBranchItem(branch))),
      ],
    );
  }

  Widget _buildBranchItem(Map<String, dynamic> branch) {
    final isAvailable = branch['status'] == 'Available';
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: ColorConstant.whiteCard,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: ColorConstant.borderColor),
      ),
      child: Row(
        children: [
          Container(
            width: 8.w,
            height: 8.w,
            decoration: BoxDecoration(
              color: isAvailable ? ColorConstant.green : ColorConstant.red,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              branch['name'] ?? 'Branch',
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: ColorConstant.black,
              ),
            ),
          ),
          Text(
            '${branch['stock'] ?? 0} in stock',
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w500,
              color: ColorConstant.grey,
            ),
          ),
          SizedBox(width: 16.w),
          Text(
            branch['status'] ?? 'Available',
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: isAvailable ? ColorConstant.green : ColorConstant.red,
            ),
          ),
        ],
      ),
    );
  }

  String _formatAmount(dynamic amount) {
    // Convert to int, handling String, int, double, or null
    int value;
    if (amount == null) {
      value = 0;
    } else if (amount is int) {
      value = amount;
    } else if (amount is double) {
      value = amount.toInt();
    } else if (amount is String) {
      value = int.tryParse(amount) ?? 0;
    } else {
      value = 0;
    }
    
    return value.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
  }
}
