import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../constants/api_route.dart';
import '../../../constants/color_constant.dart';
import '../../../services/api_service.dart';
import '../../../models/vendor_user.dart';
import '../../../store/products_store.dart';
import '../../../utils/app_logger.dart';

class AllProductsController extends GetxController {
  final _apiService = ApiService.to;
  final _productsStore = ProductsStore.to;

  // Use store's products
  RxList<Map<String, dynamic>> get storeProducts => _productsStore.products;
  
  // Observable lists for filtered view
  final filteredProducts = <Map<String, dynamic>>[].obs;

  // Loading states (use store's loading state)
  RxBool get isLoading => _productsStore.isLoading;
  final isRefreshing = false.obs;

  // Filters
  final selectedCategory = 'All'.obs;
  final searchQuery = ''.obs;
  final minPrice = 0.obs;
  final maxPrice = 100000.obs;
  final selectedStatus = <String>[].obs;
  final selectedCategories = <String>[].obs;

  // Categories
  final categories = <String>['All', 'Main Dishes', 'Soups', 'Sides', 'Drinks'].obs;
  
  // Available categories for filter
  final filterCategories = <Map<String, dynamic>>[
    {'name': 'Rice Dishes', 'count': 2},
    {'name': 'Soups & Stews', 'count': 3},
    {'name': 'Grills & Proteins', 'count': 2},
    {'name': 'Sides & Extras', 'count': 1},
    {'name': 'Drinks & Beverages', 'count': 2},
    {'name': 'Snacks & Small Plates', 'count': 1},
    {'name': 'Desserts & Sweets', 'count': 0},
  ].obs;

  // Business info
  final businessId = ''.obs;
  final outletId = ''.obs;

  @override
  void onInit() {
    super.onInit();
    
    // Load products from store (uses cache if available)
    _productsStore.loadProducts();
    
    // Listen to store changes and update filtered list
    ever(storeProducts, (_) => filterProducts());
    
    // Initial filter
    filterProducts();
  }

  void changeCategory(String category) {
    selectedCategory.value = category;
    filterProducts();
  }

  void onSearchChanged(String query) {
    searchQuery.value = query;
    filterProducts();
  }

  void filterProducts() {
    filteredProducts.value = storeProducts.where((product) {
      // Category filter
      bool matchesCategory = selectedCategory.value == 'All' ||
          (product['category']?['name'] ?? '') == selectedCategory.value;

      // Search filter
      bool matchesSearch = searchQuery.value.isEmpty ||
          (product['name'] ?? '')
              .toLowerCase()
              .contains(searchQuery.value.toLowerCase());

      return matchesCategory && matchesSearch;
    }).toList();
  }

  Future<void> fetchProducts() async {
    // Fetch from store
    await _productsStore.loadProducts();
  }

  Future<void> refreshProducts() async {
    isRefreshing.value = true;
    await _productsStore.refreshProducts();
    isRefreshing.value = false;
  }

  String getStockStatus(Map<String, dynamic> product) {
    final inStock = product['inStock'] ?? true;
    final available = product['available'] ?? true;

    if (!inStock) return 'Out of Stock';
    if (!available) return 'Inactive';
    return 'Active';
  }

  String getStockStatusColor(String status) {
    switch (status) {
      case 'Active':
        return 'green';
      case 'Low Stock':
        return 'orange';
      case 'Out of Stock':
        return 'red';
      case 'Inactive':
        return 'grey';
      default:
        return 'green';
    }
  }

  void goToAddProduct() {
    Get.toNamed('/products/add');
  }

  void goToProductDetails(String productId) {
    Get.toNamed('/products/$productId');
  }
  
  void showFilterDrawer() {
    Get.bottomSheet(
      _FilterDrawer(controller: this),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }
  
  void toggleStatus(String status) {
    if (selectedStatus.contains(status)) {
      selectedStatus.remove(status);
    } else {
      selectedStatus.add(status);
    }
  }
  
  void toggleCategory(String category) {
    if (selectedCategories.contains(category)) {
      selectedCategories.remove(category);
    } else {
      selectedCategories.add(category);
    }
  }
  
  void resetFilters() {
    minPrice.value = 0;
    maxPrice.value = 100000;
    selectedStatus.clear();
    selectedCategories.clear();
    Get.back();
  }
  
  void applyFilters() {
    filterProducts();
    Get.back();
  }
}

// Filter Drawer Widget
class _FilterDrawer extends StatelessWidget {
  final AllProductsController controller;
  
  const _FilterDrawer({required this.controller});
  
  @override
  Widget build(BuildContext context) {
    return Container(
      height: Get.height * 0.85,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.r),
          topRight: Radius.circular(20.r),
        ),
      ),
      child: Column(
        children: [
          // Header
          Padding(
            padding: EdgeInsets.all(20.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Filter Products',
                      style: TextStyle(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w700,
                        color: ColorConstant.black,
                      ),
                    ),
                    Text(
                      'All products',
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w400,
                        color: ColorConstant.grey,
                      ),
                    ),
                  ],
                ),
                GestureDetector(
                  onTap: () => Get.back(),
                  child: Icon(Icons.close, size: 24.sp),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: const Color(0xFFF0F0F0)),
          
          // Filter content
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Price Range
                  Text(
                    'PRICE RANGE (₦)',
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w600,
                      color: ColorConstant.grey,
                      letterSpacing: 0.5,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Row(
                    children: [
                      Expanded(
                        child: _buildPriceInput('Min', controller.minPrice),
                      ),
                      SizedBox(width: 16.w),
                      Expanded(
                        child: _buildPriceInput('Max', controller.maxPrice),
                      ),
                    ],
                  ),
                  
                  SizedBox(height: 32.h),
                  
                  // Status
                  Text(
                    'STATUS',
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w600,
                      color: ColorConstant.grey,
                      letterSpacing: 0.5,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Obx(() => Wrap(
                    spacing: 8.w,
                    runSpacing: 8.h,
                    children: ['Active', 'Inactive', 'Out of Stock', 'Archived']
                        .map((status) => _buildStatusChip(status))
                        .toList(),
                  )),
                  
                  SizedBox(height: 32.h),
                  
                  // Category
                  Text(
                    'CATEGORY',
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w600,
                      color: ColorConstant.grey,
                      letterSpacing: 0.5,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Obx(() => Column(
                    children: controller.filterCategories
                        .map((category) => _buildCategoryCheckbox(category))
                        .toList(),
                  )),
                ],
              ),
            ),
          ),
          
          // Bottom buttons
          Container(
            padding: EdgeInsets.all(20.w),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 4,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: controller.resetFilters,
                    child: Container(
                      height: 52.h,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14.r),
                        border: Border.all(color: ColorConstant.borderColor),
                      ),
                      child: Center(
                        child: Text(
                          'Reset',
                          style: TextStyle(
                            color: ColorConstant.black,
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  flex: 2,
                  child: GestureDetector(
                    onTap: controller.applyFilters,
                    child: Container(
                      height: 52.h,
                      decoration: BoxDecoration(
                        color: ColorConstant.brandColor,
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                      child: Center(
                        child: Text(
                          'Apply Filters',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildPriceInput(String label, RxInt value) {
    return Column(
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
        SizedBox(height: 8.h),
        Container(
          height: 44.h,
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          decoration: BoxDecoration(
            color: ColorConstant.whiteCard,
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: ColorConstant.borderColor),
          ),
          child: TextField(
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              border: InputBorder.none,
              hintText: value.value.toString(),
              hintStyle: TextStyle(
                fontSize: 14.sp,
                color: ColorConstant.grey,
              ),
            ),
            onChanged: (val) {
              value.value = int.tryParse(val) ?? value.value;
            },
          ),
        ),
      ],
    );
  }
  
  Widget _buildStatusChip(String status) {
    return Obx(() {
      final isSelected = controller.selectedStatus.contains(status);
      return GestureDetector(
        onTap: () => controller.toggleStatus(status),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
          decoration: BoxDecoration(
            color: isSelected ? ColorConstant.brandColor.withValues(alpha: 0.1) : ColorConstant.whiteCard,
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(
              color: isSelected ? ColorConstant.brandColor : ColorConstant.borderColor,
            ),
          ),
          child: Text(
            status,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w500,
              color: isSelected ? ColorConstant.brandColor : ColorConstant.black,
            ),
          ),
        ),
      );
    });
  }
  
  Widget _buildCategoryCheckbox(Map<String, dynamic> category) {
    final categoryName = category['name'];
    final count = category['count'];
    
    return Obx(() {
      final isSelected = controller.selectedCategories.contains(categoryName);
      return GestureDetector(
        onTap: () => controller.toggleCategory(categoryName),
        child: Container(
          margin: EdgeInsets.only(bottom: 12.h),
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: ColorConstant.whiteCard,
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(
              color: isSelected ? ColorConstant.brandColor : ColorConstant.borderColor,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 20.w,
                height: 20.w,
                decoration: BoxDecoration(
                  color: isSelected ? ColorConstant.brandColor : Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected ? ColorConstant.brandColor : ColorConstant.borderColor,
                    width: 2,
                  ),
                ),
                child: isSelected
                    ? Icon(
                        Icons.check,
                        color: Colors.white,
                        size: 14.sp,
                      )
                    : null,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  categoryName,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    color: ColorConstant.black,
                  ),
                ),
              ),
              Text(
                count.toString(),
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w500,
                  color: ColorConstant.grey,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
