import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../constants/color_constant.dart';
import '../../../widgets/variant_modal.dart';
import '../../../widgets/discount_modal.dart';
import '../controllers/edit_product_controller.dart';

class EditProductView extends GetView<EditProductController> {
  const EditProductView({super.key});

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
                padding: EdgeInsets.all(20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildProductImagesSection(),
                    SizedBox(height: 24.h),
                    _buildProductNameField(),
                    SizedBox(height: 20.h),
                    _buildDescriptionField(),
                    SizedBox(height: 20.h),
                    _buildCategoryDropdown(),
                    SizedBox(height: 20.h),
                    _buildPriceField(),
                    SizedBox(height: 20.h),
                    _buildProductTypeSelector(),
                    SizedBox(height: 20.h),
                    _buildQuantityField(),
                    SizedBox(height: 20.h),
                    _buildTagsField(),
                    SizedBox(height: 20.h),
                    _buildStockToggle(),
                    SizedBox(height: 12.h),
                    _buildVisibilityToggle(),
                    SizedBox(height: 24.h),
                    _buildVariantsSection(),
                    SizedBox(height: 24.h),
                    _buildDiscountToggle(),
                    SizedBox(height: 24.h),
                    _buildDangerZone(),
                    SizedBox(height: 32.h),
                    _buildSaveButton(),
                    SizedBox(height: 16.h),
                    _buildDiscardButton(),
                    SizedBox(height: 20.h),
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
        children: [
          GestureDetector(
            onTap: () => Get.back(),
            child: Container(
              width: 40.w,
              height: 40.h,
              child: const Icon(Icons.arrow_back_ios_new, size: 20),
            ),
          ),
          SizedBox(width: 12.w),
          Obx(() => Text(
            controller.nameController.text.isEmpty 
                ? 'Edit Product' 
                : controller.nameController.text,
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w700,
              color: ColorConstant.black,
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildProductImagesSection() {
    return Obx(() => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Product Images',
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
            color: ColorConstant.black,
          ),
        ),
        SizedBox(height: 8.h),
        Text(
          'Add up to 3 images',
          style: TextStyle(
            fontSize: 12.sp,
            color: ColorConstant.grey,
          ),
        ),
        SizedBox(height: 12.h),
        Row(
          children: [
            // Existing images
            ...controller.images.asMap().entries.map((entry) {
              final index = entry.key;
              final imageUrl = entry.value;
              return Container(
                margin: EdgeInsets.only(right: 12.w),
                child: Stack(
                  children: [
                    Container(
                      width: 80.w,
                      height: 80.w,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(color: ColorConstant.borderColor),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12.r),
                        child: CachedNetworkImage(
                          imageUrl: imageUrl,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: ColorConstant.brandColor,
                            ),
                          ),
                          errorWidget: (context, url, error) => Icon(
                            Icons.broken_image,
                            color: ColorConstant.grey,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: GestureDetector(
                        onTap: () => controller.removeImage(index),
                        child: Container(
                          padding: EdgeInsets.all(4.w),
                          decoration: BoxDecoration(
                            color: ColorConstant.red,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.close,
                            size: 12.sp,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
            
            // Add image button
            if (controller.images.length < 3)
              GestureDetector(
                onTap: controller.isUploading.value 
                    ? null 
                    : controller.pickAndUploadImage,
                child: Container(
                  width: 80.w,
                  height: 80.w,
                  decoration: BoxDecoration(
                    color: ColorConstant.whiteCard,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: ColorConstant.brandColor,
                      width: 2,
                    ),
                  ),
                  child: controller.isUploading.value
                      ? Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: ColorConstant.brandColor,
                          ),
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add_photo_alternate_outlined,
                              size: 24.sp,
                              color: ColorConstant.brandColor,
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              'Add',
                              style: TextStyle(
                                fontSize: 11.sp,
                                color: ColorConstant.brandColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
          ],
        ),
      ],
    ));
  }

  Widget _buildProductNameField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Product name',
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
            color: ColorConstant.black,
          ),
        ),
        SizedBox(height: 8.h),
        TextField(
          controller: controller.nameController,
          style: TextStyle(fontSize: 14.sp, color: ColorConstant.black),
          decoration: InputDecoration(
            hintText: 'Jollof Rice & Chicken',
            hintStyle: TextStyle(fontSize: 14.sp, color: ColorConstant.grey),
            filled: true,
            fillColor: ColorConstant.whiteCard,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(color: ColorConstant.borderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(color: ColorConstant.borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(color: ColorConstant.brandColor, width: 1.5),
            ),
            contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
          ),
        ),
      ],
    );
  }

  Widget _buildDescriptionField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Description',
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
            color: ColorConstant.black,
          ),
        ),
        SizedBox(height: 8.h),
        TextField(
          controller: controller.descriptionController,
          maxLines: 3,
          style: TextStyle(fontSize: 14.sp, color: ColorConstant.black),
          decoration: InputDecoration(
            hintText: 'Classic smoky party Jollof rice...',
            hintStyle: TextStyle(fontSize: 14.sp, color: ColorConstant.grey),
            filled: true,
            fillColor: ColorConstant.whiteCard,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(color: ColorConstant.borderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(color: ColorConstant.borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(color: ColorConstant.brandColor, width: 1.5),
            ),
            contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Category',
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: ColorConstant.black,
              ),
            ),
            Text(
              ' *',
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: ColorConstant.red,
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        Obx(() {
          final categories = controller.categories;
          return Container(
            decoration: BoxDecoration(
              color: ColorConstant.whiteCard,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: ColorConstant.borderColor),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: controller.selectedCategory.value.isEmpty
                    ? null
                    : controller.selectedCategory.value,
                hint: Text(
                  'Select a category...',
                  style: TextStyle(fontSize: 14.sp, color: ColorConstant.grey),
                ),
                isExpanded: true,
                icon: Icon(Icons.keyboard_arrow_down, color: ColorConstant.grey),
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
                items: categories.map((category) {
                  return DropdownMenuItem<String>(
                    value: category['id'],
                    child: Text(
                      category['name'],
                      style: TextStyle(fontSize: 14.sp, color: ColorConstant.black),
                    ),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    controller.selectedCategory.value = newValue;
                  }
                },
              ),
            ),
          );
        }),
        SizedBox(height: 8.h),
        GestureDetector(
          onTap: controller.manageCategory,
          child: Text(
            'Add category',
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: ColorConstant.brandColor,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPriceField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Base Price',
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: ColorConstant.black,
              ),
            ),
            Text(
              ' *',
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: ColorConstant.red,
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        TextField(
          controller: controller.priceController,
          keyboardType: TextInputType.numberWithOptions(decimal: true),
          style: TextStyle(fontSize: 14.sp, color: ColorConstant.black),
          decoration: InputDecoration(
            hintText: '0.00',
            hintStyle: TextStyle(fontSize: 14.sp, color: ColorConstant.grey),
            prefixText: '₦ ',
            prefixStyle: TextStyle(fontSize: 14.sp, color: ColorConstant.black),
            filled: true,
            fillColor: ColorConstant.whiteCard,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(color: ColorConstant.borderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(color: ColorConstant.borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(color: ColorConstant.brandColor, width: 1.5),
            ),
            contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
          ),
        ),
      ],
    );
  }

  Widget _buildProductTypeSelector() {
    return Obx(() => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Product Type',
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
            color: ColorConstant.black,
          ),
        ),
        SizedBox(height: 8.h),
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => controller.productType.value = 'on-demand',
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 14.h),
                  decoration: BoxDecoration(
                    color: controller.productType.value == 'on-demand'
                        ? ColorConstant.brandColor.withValues(alpha: 0.1)
                        : ColorConstant.whiteCard,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: controller.productType.value == 'on-demand'
                          ? ColorConstant.brandColor
                          : ColorConstant.borderColor,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      'On Demand',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: controller.productType.value == 'on-demand'
                            ? ColorConstant.brandColor
                            : ColorConstant.grey,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: GestureDetector(
                onTap: () => controller.productType.value = 'fixed',
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 14.h),
                  decoration: BoxDecoration(
                    color: controller.productType.value == 'fixed'
                        ? ColorConstant.brandColor.withValues(alpha: 0.1)
                        : ColorConstant.whiteCard,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: controller.productType.value == 'fixed'
                          ? ColorConstant.brandColor
                          : ColorConstant.borderColor,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      'Fixed',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: controller.productType.value == 'fixed'
                            ? ColorConstant.brandColor
                            : ColorConstant.grey,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    ));
  }

  Widget _buildQuantityField() {
    return Obx(() {
      if (controller.productType.value != 'fixed') {
        return const SizedBox.shrink();
      }
      
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Available Quantity',
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: ColorConstant.black,
            ),
          ),
          SizedBox(height: 8.h),
          TextField(
            controller: controller.quantityController,
            keyboardType: TextInputType.number,
            style: TextStyle(fontSize: 14.sp, color: ColorConstant.black),
            decoration: InputDecoration(
              hintText: '0',
              hintStyle: TextStyle(fontSize: 14.sp, color: ColorConstant.grey),
              filled: true,
              fillColor: ColorConstant.whiteCard,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide(color: ColorConstant.borderColor),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide(color: ColorConstant.borderColor),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide(color: ColorConstant.brandColor, width: 1.5),
              ),
              contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
            ),
          ),
        ],
      );
    });
  }

  Widget _buildTagsField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tags (comma separated)',
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
            color: ColorConstant.black,
          ),
        ),
        SizedBox(height: 8.h),
        TextField(
          controller: controller.tagsController,
          style: TextStyle(fontSize: 14.sp, color: ColorConstant.black),
          decoration: InputDecoration(
            hintText: 'e.g. spicy, vegetarian, gluten-free',
            hintStyle: TextStyle(fontSize: 14.sp, color: ColorConstant.grey),
            filled: true,
            fillColor: ColorConstant.whiteCard,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(color: ColorConstant.borderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(color: ColorConstant.borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(color: ColorConstant.brandColor, width: 1.5),
            ),
            contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
          ),
        ),
      ],
    );
  }

  Widget _buildStockToggle() {
    return Obx(() => Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: ColorConstant.whiteCard,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: ColorConstant.borderColor),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              'In Stock',
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: ColorConstant.black,
              ),
            ),
          ),
          Switch(
            value: controller.inStock.value,
            onChanged: (value) => controller.inStock.value = value,
            activeColor: ColorConstant.brandColor,
          ),
        ],
      ),
    ));
  }

  Widget _buildVisibilityToggle() {
    return Obx(() => Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: ColorConstant.whiteCard,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: ColorConstant.borderColor),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Visible to customers',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: ColorConstant.black,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'Product will appear in menu',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: ColorConstant.grey,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: controller.isVisible.value,
            onChanged: (value) => controller.isVisible.value = value,
            activeColor: ColorConstant.brandColor,
          ),
        ],
      ),
    ));
  }

  Widget _buildVariantsSection() {
    return Obx(() {
      final hasVariants = controller.variants.isNotEmpty;
      
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'VARIANTS & PRICING',
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w600,
              color: ColorConstant.grey,
              letterSpacing: 0.5,
            ),
          ),
          SizedBox(height: 12.h),
          
          if (hasVariants) ...[
            ...controller.variants.map((variant) => _buildVariantItem(
              variant['name'],
              variant['price'].toString(),
              variant['stock'].toString(),
            )),
            SizedBox(height: 12.h),
          ],
          
          GestureDetector(
            onTap: _showVariantModal,
            child: Container(
              padding: EdgeInsets.symmetric(vertical: 14.h),
              decoration: BoxDecoration(
                color: ColorConstant.whiteCard,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: ColorConstant.brandColor, style: BorderStyle.solid),
              ),
              child: Center(
                child: Text(
                  hasVariants ? 'Edit variants' : '+ Add variant',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: ColorConstant.brandColor,
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    });
  }

  void _showVariantModal() {
    Get.bottomSheet(
      VariantModal(
        initialVariants: controller.variants.isNotEmpty 
            ? controller.variants 
            : null,
        onSave: (variants) {
          controller.variants.value = variants;
          controller.hasVariants.value = variants.isNotEmpty;
        },
      ),
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
    );
  }

  Widget _buildVariantItem(String name, String price, String stock) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: ColorConstant.whiteCard,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: ColorConstant.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  name,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                    color: ColorConstant.black,
                  ),
                ),
              ),
              Icon(Icons.edit, size: 18.sp, color: ColorConstant.grey),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Price (₦)',
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: ColorConstant.grey,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      price,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                        color: ColorConstant.black,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Stock',
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: ColorConstant.grey,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      stock,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                        color: ColorConstant.black,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDiscountToggle() {
    return Obx(() => Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: ColorConstant.whiteCard,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: ColorConstant.borderColor),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Add a discount',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: ColorConstant.black,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'Add discount price to the  product',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: ColorConstant.grey,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: controller.addDiscount.value,
            onChanged: (value) {
              if (value) {
                // Show discount modal when toggle is turned on
                _showDiscountModal();
              } else {
                // Clear discount when toggle is turned off
                controller.addDiscount.value = false;
                controller.discount.value = null;
              }
            },
            activeColor: ColorConstant.brandColor,
          ),
        ],
      ),
    ));
  }

  void _showDiscountModal() {
    Get.bottomSheet(
      DiscountModal(
        initialDiscount: controller.discount.value,
        onSave: (discount) {
          controller.discount.value = discount;
          controller.addDiscount.value = true;
        },
      ),
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
    );
  }

  Widget _buildBranchesSection() {
    // Branches section removed - now commenting this as products are available for all branches
    return const SizedBox.shrink();
    /*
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
        ...controller.branches.map((branch) => _buildBranchToggle(branch)),
      ],
    );
    */
  }

  Widget _buildBranchToggle(Map<String, dynamic> branch) {
    return Obx(() {
      final isSelected = controller.isBranchSelected(branch['id']);
      return Container(
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: ColorConstant.whiteCard,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: ColorConstant.borderColor),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                branch['name'],
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: ColorConstant.black,
                ),
              ),
            ),
            Switch(
              value: isSelected,
              onChanged: (value) => controller.toggleBranch(branch['id']),
              activeColor: ColorConstant.brandColor,
            ),
          ],
        ),
      );
    });
  }

  Widget _buildDangerZone() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'DANGER ZONE',
          style: TextStyle(
            fontSize: 11.sp,
            fontWeight: FontWeight.w600,
            color: ColorConstant.grey,
            letterSpacing: 0.5,
          ),
        ),
        SizedBox(height: 12.h),
        GestureDetector(
          onTap: () {
            // TODO: Archive product
            Get.defaultDialog(
              title: 'Archive Product',
              middleText: 'Are you sure you want to archive this product?',
              textConfirm: 'Archive',
              textCancel: 'Cancel',
              confirmTextColor: Colors.white,
              buttonColor: ColorConstant.red,
              onConfirm: () {
                Get.back();
                Get.back();
                Get.snackbar('Success', 'Product archived successfully');
              },
            );
          },
          child: Container(
            padding: EdgeInsets.symmetric(vertical: 14.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: ColorConstant.red),
            ),
            child: Center(
              child: Text(
                'Archive product',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: ColorConstant.red,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSaveButton() {
    return Obx(() => GestureDetector(
      onTap: controller.isLoading.value ? null : controller.updateProduct,
      child: Container(
        height: 52.h,
        decoration: BoxDecoration(
          color: ColorConstant.brandColor,
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Center(
          child: controller.isLoading.value
              ? SizedBox(
                  width: 24.w,
                  height: 24.w,
                  child: const CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(
                  'Save Changes',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
        ),
      ),
    ));
  }

  Widget _buildDiscardButton() {
    return GestureDetector(
      onTap: controller.discardProduct,
      child: Container(
        height: 52.h,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: ColorConstant.borderColor),
        ),
        child: Center(
          child: Text(
            'Discard',
            style: TextStyle(
              color: ColorConstant.black,
              fontSize: 15.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
