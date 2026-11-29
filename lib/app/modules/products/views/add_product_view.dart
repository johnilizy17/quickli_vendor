import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../constants/color_constant.dart';
import '../../../widgets/variant_modal.dart';
import '../../../widgets/discount_modal.dart';
import '../controllers/products_controller.dart';

class AddProductView extends GetView<ProductsController> {
  const AddProductView({super.key});

  @override
  Widget build(BuildContext context) {
    // Ensure controller is initialized before building
    if (!controller.isControllerInitialized) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: CircularProgressIndicator(
            color: ColorConstant.brandColor,
          ),
        ),
      );
    }
    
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
                    _buildImageUpload(),
                    SizedBox(height: 24.h),
                    _buildProductNameField(),
                    SizedBox(height: 20.h),
                    _buildDescriptionField(),
                    SizedBox(height: 20.h),
                    _buildCategoryDropdown(),
                    SizedBox(height: 20.h),
                    _buildBasePriceField(),
                    SizedBox(height: 20.h),
                    _buildProductTypeField(),
                    SizedBox(height: 20.h),
                    if (controller.productType.value == 'fixed') ...[
                      _buildQuantityField(),
                      SizedBox(height: 20.h),
                    ],
                    _buildTagsField(),
                    SizedBox(height: 20.h),
                    _buildPrepTimeField(),
                    SizedBox(height: 24.h),
                    _buildVariantsToggle(),
                    SizedBox(height: 16.h),
                    _buildDiscountToggle(),
                    SizedBox(height: 16.h),
                    _buildStockToggle(),
                    SizedBox(height: 16.h),
                    _buildVisibilityToggle(),
                    // SizedBox(height: 24.h),
                    // _buildBranchesSection(),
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
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Add Product',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w700,
                  color: ColorConstant.black,
                ),
              ),
              Text(
                'New product for all branches',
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
    );
  }

  Widget _buildImageUpload() {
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
        
        // Show uploaded images if any
        if (controller.images.isNotEmpty) ...[
          Wrap(
            spacing: 12.w,
            runSpacing: 12.h,
            children: [
              ...controller.images.asMap().entries.map((entry) {
                final index = entry.key;
                final imageUrl = entry.value;
                return _buildImagePreview(imageUrl, index);
              }),
              
              // Add more button if less than 3 images
              if (controller.images.length < 3)
                _buildAddImageButton(),
            ],
          ),
        ] else ...[
          // Show upload button when no images
          _buildAddImageButton(),
        ],
        
        SizedBox(height: 8.h),
        Row(
          children: [
            Icon(
              Icons.info_outline,
              size: 14.sp,
              color: ColorConstant.grey,
            ),
            SizedBox(width: 4.w),
            Text(
              'Upload up to 3 images • Max 5MB each',
              style: TextStyle(
                fontSize: 11.sp,
                color: ColorConstant.grey,
              ),
            ),
          ],
        ),
      ],
    ));
  }

  Widget _buildImagePreview(String imageUrl, int index) {
    return Stack(
      children: [
        Container(
          width: 100.w,
          height: 100.w,
          decoration: BoxDecoration(
            color: ColorConstant.lightestGrey,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: ColorConstant.borderColor,
              width: 1,
            ),
            image: DecorationImage(
              image: NetworkImage(imageUrl),
              fit: BoxFit.cover,
            ),
          ),
        ),
        Positioned(
          top: 4.h,
          right: 4.w,
          child: GestureDetector(
            onTap: () => controller.removeImage(index),
            child: Container(
              padding: EdgeInsets.all(4.w),
              decoration: BoxDecoration(
                color: ColorConstant.red.withValues(alpha: 0.9),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.close,
                size: 16.sp,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAddImageButton() {
    return GestureDetector(
      onTap: controller.isUploading.value ? null : () => controller.pickAndUploadImage(),
      child: Container(
        width: 100.w,
        height: 100.w,
        decoration: BoxDecoration(
          color: ColorConstant.lightestGrey,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: ColorConstant.borderColor,
            width: 1,
            style: BorderStyle.solid,
          ),
        ),
        child: controller.isUploading.value
            ? Center(
                child: SizedBox(
                  width: 24.w,
                  height: 24.w,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: ColorConstant.brandColor,
                  ),
                ),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_photo_alternate_outlined,
                    size: 32.sp,
                    color: ColorConstant.brandColor,
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    'Upload',
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w500,
                      color: ColorConstant.brandColor,
                    ),
                  ),
                ],
              ),
      ),
    );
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
          style: TextStyle(
            fontSize: 14.sp,
            color: ColorConstant.black,
          ),
          decoration: InputDecoration(
            hintText: 'Jollof Rice & Chicken',
            hintStyle: TextStyle(
              fontSize: 14.sp,
              color: ColorConstant.grey,
            ),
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
          style: TextStyle(
            fontSize: 14.sp,
            color: ColorConstant.black,
          ),
          decoration: InputDecoration(
            hintText: 'Classic smoky party Jollof rice with a whole quarter chicken, served with fried plantain and coleslaw.',
            hintStyle: TextStyle(
              fontSize: 14.sp,
              color: ColorConstant.grey,
            ),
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
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: ColorConstant.grey,
                  ),
                ),
                isExpanded: true,
                icon: Icon(Icons.keyboard_arrow_down, color: ColorConstant.grey),
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
                items: categories.map((category) {
                  return DropdownMenuItem<String>(
                    value: category['id'],
                    child: Text(
                      category['name'],
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: ColorConstant.black,
                      ),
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

  Widget _buildBasePriceField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Base price (₦)',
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
          keyboardType: TextInputType.number,
          style: TextStyle(
            fontSize: 14.sp,
            color: ColorConstant.black,
          ),
          decoration: InputDecoration(
            hintText: '₦ 0.00',
            hintStyle: TextStyle(
              fontSize: 14.sp,
              color: ColorConstant.grey,
            ),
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
        SizedBox(height: 6.h),
        Text(
          'Customers see this price',
          style: TextStyle(
            fontSize: 11.sp,
            fontWeight: FontWeight.w400,
            color: ColorConstant.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildPrepTimeField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Prep time (minutes)',
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
            color: ColorConstant.black,
          ),
        ),
        SizedBox(height: 8.h),
        TextField(
          controller: controller.prepTimeController,
          keyboardType: TextInputType.number,
          style: TextStyle(
            fontSize: 14.sp,
            color: ColorConstant.black,
          ),
          decoration: InputDecoration(
            hintText: '15',
            hintStyle: TextStyle(
              fontSize: 14.sp,
              color: ColorConstant.grey,
            ),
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

  Widget _buildProductTypeField() {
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
                      width: controller.productType.value == 'fixed' ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Fixed',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w500,
                          color: controller.productType.value == 'fixed'
                              ? ColorConstant.brandColor
                              : ColorConstant.grey,
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Container(
                        width: 18.w,
                        height: 18.w,
                        decoration: BoxDecoration(
                          color: controller.productType.value == 'fixed'
                              ? ColorConstant.brandColor
                              : Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: controller.productType.value == 'fixed'
                                ? ColorConstant.brandColor
                                : ColorConstant.borderColor,
                            width: 2,
                          ),
                        ),
                        child: controller.productType.value == 'fixed'
                            ? Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 12.sp,
                              )
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(width: 12.w),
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
                      width: controller.productType.value == 'on-demand' ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'On-demand',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w500,
                          color: controller.productType.value == 'on-demand'
                              ? ColorConstant.brandColor
                              : ColorConstant.grey,
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Container(
                        width: 18.w,
                        height: 18.w,
                        decoration: BoxDecoration(
                          color: controller.productType.value == 'on-demand'
                              ? ColorConstant.brandColor
                              : Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: controller.productType.value == 'on-demand'
                                ? ColorConstant.brandColor
                                : ColorConstant.borderColor,
                            width: 2,
                          ),
                        ),
                        child: controller.productType.value == 'on-demand'
                            ? Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 12.sp,
                              )
                            : null,
                      ),
                    ],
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Available Quantity',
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
          controller: controller.quantityController,
          keyboardType: TextInputType.number,
          style: TextStyle(
            fontSize: 14.sp,
            color: ColorConstant.black,
          ),
          decoration: InputDecoration(
            hintText: '0',
            hintStyle: TextStyle(
              fontSize: 14.sp,
              color: ColorConstant.grey,
            ),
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

  Widget _buildTagsField() {
    return Obx(() => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Tags (Optional)',
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: ColorConstant.black,
              ),
            ),
            Text(
              '${controller.tags.length}/8 • Max 30 chars',
              style: TextStyle(
                fontSize: 11.sp,
                color: ColorConstant.grey,
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        if (controller.tags.isNotEmpty) ...[
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: controller.tags.map((tag) {
              return Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: ColorConstant.brandColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      tag,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: ColorConstant.brandColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(width: 4.w),
                    GestureDetector(
                      onTap: () {
                        controller.tags.remove(tag);
                      },
                      child: Icon(
                        Icons.close,
                        size: 16.sp,
                        color: ColorConstant.brandColor,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
          SizedBox(height: 12.h),
        ],
        if (controller.tags.length < 8)
          TextField(
            onSubmitted: (value) {
              if (value.trim().isNotEmpty && value.length <= 30) {
                if (!controller.tags.contains(value.trim())) {
                  controller.tags.add(value.trim());
                }
              }
            },
            maxLength: 30,
            style: TextStyle(
              fontSize: 14.sp,
              color: ColorConstant.black,
            ),
            decoration: InputDecoration(
              hintText: 'Enter tag and press enter',
              hintStyle: TextStyle(
                fontSize: 14.sp,
                color: ColorConstant.grey,
              ),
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
              counterText: '',
            ),
          ),
      ],
    ));
  }

  Widget _buildVariantsToggle() {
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
                  'Has variants?',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: ColorConstant.black,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'e.g. Small / Large, Mild / Spicy',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w400,
                    color: ColorConstant.grey,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: controller.hasVariants.value,
            onChanged: (value) {
              if (value) {
                // Show variant modal when toggle is turned on
                _showVariantModal();
              } else {
                // Clear variants when toggle is turned off
                controller.hasVariants.value = false;
                controller.variants.clear();
              }
            },
            activeColor: ColorConstant.brandColor,
          ),
        ],
      ),
    ));
  }

  void _showVariantModal() {
    Get.bottomSheet(
      VariantModal(
        initialVariants: controller.variants.isNotEmpty 
            ? controller.variants 
            : null,
        onSave: (variants) {
          controller.variants.value = variants;
          controller.hasVariants.value = true;
        },
      ),
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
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
                  'Add discount price to this  product',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w400,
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'In Stock',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: ColorConstant.black,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'Product is available for orders',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w400,
                    color: ColorConstant.grey,
                  ),
                ),
              ],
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
                  'Is Visible',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: ColorConstant.black,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'Product is visible to customers',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w400,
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

  // Widget _buildBranchesSection() {
  //   return Column(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     children: [
  //       Text(
  //         'AVAILABLE IN BRANCHES',
  //         style: TextStyle(
  //           fontSize: 11.sp,
  //           fontWeight: FontWeight.w600,
  //           color: ColorConstant.grey,
  //           letterSpacing: 0.5,
  //         ),
  //       ),
  //       SizedBox(height: 12.h),
  //       ...controller.branches.map((branch) => _buildBranchItem(branch)),
  //     ],
  //   );
  // }

  // Widget _buildBranchItem(Map<String, dynamic> branch) {
  //   return Obx(() {
  //     final isSelected = controller.isBranchSelected(branch['id']);
  //     return GestureDetector(
  //       onTap: () => controller.toggleBranch(branch['id']),
  //       child: Container(
  //         margin: EdgeInsets.only(bottom: 12.h),
  //         padding: EdgeInsets.all(16.w),
  //         decoration: BoxDecoration(
  //           color: ColorConstant.whiteCard,
  //           borderRadius: BorderRadius.circular(12.r),
  //           border: Border.all(
  //             color: isSelected ? ColorConstant.brandColor : ColorConstant.borderColor,
  //             width: isSelected ? 1.5 : 1,
  //           ),
  //         ),
  //         child: Row(
  //           children: [
  //             Container(
  //               width: 20.w,
  //               height: 20.w,
  //               decoration: BoxDecoration(
  //                 color: isSelected ? ColorConstant.brandColor : Colors.white,
  //                 shape: BoxShape.circle,
  //                 border: Border.all(
  //                   color: isSelected ? ColorConstant.brandColor : ColorConstant.borderColor,
  //                   width: 2,
  //                 ),
  //               ),
  //               child: isSelected
  //                   ? Icon(
  //                       Icons.check,
  //                       color: Colors.white,
  //                       size: 14.sp,
  //                     )
  //                   : null,
  //             ),
  //             SizedBox(width: 12.w),
  //             Text(
  //               branch['name'],
  //               style: TextStyle(
  //                 fontSize: 14.sp,
  //                 fontWeight: FontWeight.w500,
  //                 color: ColorConstant.black,
  //               ),
  //             ),
  //           ],
  //         ),
  //       ),
  //     );
  //   });
  // }

  Widget _buildSaveButton() {
    return Obx(() => GestureDetector(
      onTap: controller.isLoading.value ? null : controller.saveProduct,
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
