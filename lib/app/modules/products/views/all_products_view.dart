import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../constants/color_constant.dart';
import '../controllers/all_products_controller.dart';

class AllProductsView extends GetView<AllProductsController> {
  const AllProductsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, size: 20.sp, color: ColorConstant.samantic),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'All Products',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: ColorConstant.samantic,
          ),
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 16.w),
            child: ElevatedButton.icon(
              onPressed: controller.goToAddProduct,
              icon: Icon(Icons.add, size: 18.sp),
              label: Text('Add Product'),
              style: ElevatedButton.styleFrom(
                backgroundColor: ColorConstant.brandColor,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 44.h,
                    decoration: BoxDecoration(
                      color: ColorConstant.lightestGrey,
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: TextField(
                      onChanged: controller.onSearchChanged,
                      decoration: InputDecoration(
                        hintText: 'Search products...',
                        hintStyle: TextStyle(
                          fontSize: 14.sp,
                          color: Colors.grey.shade500,
                        ),
                        prefixIcon: Icon(Icons.search, color: Colors.grey.shade500),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                GestureDetector(
                  onTap: controller.showFilterDrawer,
                  child: Container(
                    height: 44.h,
                    width: 44.h,
                    decoration: BoxDecoration(
                      color: ColorConstant.lightestGrey,
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Icon(Icons.filter_list, color: ColorConstant.samantic),
                  ),
                ),
              ],
            ),
          ),

          // Category tabs
          SizedBox(
            height: 44.h,
            child: Obx(() => ListView.separated(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              scrollDirection: Axis.horizontal,
              itemCount: controller.categories.length,
              separatorBuilder: (context, index) => SizedBox(width: 8.w),
              itemBuilder: (context, index) {
                final category = controller.categories[index];
                final isSelected = controller.selectedCategory.value == category;
                return GestureDetector(
                  onTap: () => controller.changeCategory(category),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                    decoration: BoxDecoration(
                      color: isSelected ? ColorConstant.brandColor : Colors.transparent,
                      borderRadius: BorderRadius.circular(22.r),
                    ),
                    child: Center(
                      child: Text(
                        category,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                          color: isSelected ? Colors.white : ColorConstant.darkGrey,
                        ),
                      ),
                    ),
                  ),
                );
              },
            )),
          ),

          SizedBox(height: 16.h),

          // Products list
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return Center(
                  child: CircularProgressIndicator(color: ColorConstant.brandColor),
                );
              }

              if (controller.filteredProducts.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.inventory_2_outlined, size: 64.sp, color: Colors.grey.shade300),
                      SizedBox(height: 16.h),
                      Text(
                        'No products found',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        'Try adjusting your filters',
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: Colors.grey.shade400,
                        ),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: controller.refreshProducts,
                child: ListView.separated(
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                  itemCount: controller.filteredProducts.length,
                  separatorBuilder: (context, index) => SizedBox(height: 12.h),
                  itemBuilder: (context, index) {
                    final product = controller.filteredProducts[index];
                    return _ProductCard(product: product, controller: controller);
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final Map<String, dynamic> product;
  final AllProductsController controller;

  const _ProductCard({
    required this.product,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final productId = product['_id'] ?? '';
    final name = product['name'] ?? 'Unknown Product';
    final category = product['category']?['name'] ?? 'Uncategorized';
    final price = product['price'] ?? 0;
    final images = product['images'] as List?;
    final imageUrl = (images != null && images.isNotEmpty) ? images[0] : '';
    final stockStatus = controller.getStockStatus(product);
    final stockColor = controller.getStockStatusColor(stockStatus);
    final variant = product['variant'] ?? '';

    return GestureDetector(
      onTap: () => controller.goToProductDetails(productId),
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: ColorConstant.lightGrey, width: 1),
        ),
        child: Row(
          children: [
            // Product image
            ClipRRect(
              borderRadius: BorderRadius.circular(8.r),
              child: imageUrl.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: imageUrl,
                      width: 56.w,
                      height: 56.h,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        width: 56.w,
                        height: 56.h,
                        color: ColorConstant.lightestGrey,
                        child: Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: ColorConstant.brandColor,
                          ),
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        width: 56.w,
                        height: 56.h,
                        color: ColorConstant.lightestGrey,
                        child: Icon(Icons.image_not_supported, color: Colors.grey.shade400),
                      ),
                    )
                  : Container(
                      width: 56.w,
                      height: 56.h,
                      color: ColorConstant.lightestGrey,
                      child: Icon(Icons.fastfood, color: Colors.grey.shade400),
                    ),
            ),
            SizedBox(width: 12.w),

            // Product info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                      color: ColorConstant.samantic,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    category,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Row(
                    children: [
                      Text(
                        '₦${price.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                          color: ColorConstant.samantic,
                        ),
                      ),
                      if (variant.isNotEmpty) ...[
                        SizedBox(width: 8.w),
                        Text(
                          '• $variant',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),

            // Stock status
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: _getStatusBackgroundColor(stockColor),
                borderRadius: BorderRadius.circular(6.r),
              ),
              child: Text(
                stockStatus,
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w600,
                  color: _getStatusTextColor(stockColor),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusBackgroundColor(String color) {
    switch (color) {
      case 'green':
        return Colors.green.shade50;
      case 'orange':
        return Colors.orange.shade50;
      case 'red':
        return Colors.red.shade50;
      case 'grey':
        return Colors.grey.shade100;
      default:
        return Colors.green.shade50;
    }
  }

  Color _getStatusTextColor(String color) {
    switch (color) {
      case 'green':
        return Colors.green.shade700;
      case 'orange':
        return Colors.orange.shade700;
      case 'red':
        return Colors.red.shade700;
      case 'grey':
        return Colors.grey.shade700;
      default:
        return Colors.green.shade700;
    }
  }
}
