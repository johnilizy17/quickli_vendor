import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../constants/color_constant.dart';

class VariantModal extends StatefulWidget {
  final List<Map<String, dynamic>>? initialVariants;
  final Function(List<Map<String, dynamic>>) onSave;

  const VariantModal({
    Key? key,
    this.initialVariants,
    required this.onSave,
  }) : super(key: key);

  @override
  State<VariantModal> createState() => _VariantModalState();
}

class _VariantModalState extends State<VariantModal> {
  List<VariantItem> variants = [];

  @override
  void initState() {
    super.initState();
    if (widget.initialVariants != null && widget.initialVariants!.isNotEmpty) {
      variants = widget.initialVariants!.map((v) {
        return VariantItem(
          nameController: TextEditingController(text: v['name']),
          priceController: TextEditingController(text: v['price'].toString()),
          stockController: TextEditingController(text: v['stock'].toString()),
        );
      }).toList();
    } else {
      // Start with one empty variant
      _addVariant();
    }
  }

  void _addVariant() {
    setState(() {
      variants.add(VariantItem(
        nameController: TextEditingController(),
        priceController: TextEditingController(),
        stockController: TextEditingController(),
      ));
    });
  }

  void _removeVariant(int index) {
    setState(() {
      variants[index].dispose();
      variants.removeAt(index);
    });
  }

  bool _validateVariants() {
    for (var variant in variants) {
      if (variant.nameController.text.trim().isEmpty ||
          variant.priceController.text.trim().isEmpty ||
          variant.stockController.text.trim().isEmpty) {
        return false;
      }
    }
    return variants.isNotEmpty;
  }

  List<Map<String, dynamic>> _getVariantData() {
    return variants.map((v) {
      return {
        'name': v.nameController.text.trim(),
        'price': double.tryParse(v.priceController.text) ?? 0,
        'stock': int.tryParse(v.stockController.text) ?? 0,
      };
    }).toList();
  }

  String _getPriceSummary() {
    if (variants.isEmpty) return '';
    return variants
        .map((v) =>
            '${v.nameController.text}: ₦${v.priceController.text}')
        .join(' • ');
  }

  @override
  void dispose() {
    for (var variant in variants) {
      variant.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;
    final isValid = _validateVariants();

    return Padding(
      padding: EdgeInsets.only(bottom: bottomPadding),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20.r),
            topRight: Radius.circular(20.r),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Center(
                child: Container(
                  margin: EdgeInsets.only(top: 12.h),
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: ColorConstant.borderColor,
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
              ),

              // Header
              Padding(
                padding: EdgeInsets.all(20.w),
                child: Row(
                  children: [
                    Text(
                      'Add variant',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                        color: ColorConstant.black,
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => Get.back(),
                      child: Icon(
                        Icons.close,
                        size: 24.sp,
                        color: ColorConstant.grey,
                      ),
                    ),
                  ],
                ),
              ),

              // Content
              Flexible(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'VARIANT PRICING',
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w600,
                          color: ColorConstant.grey,
                          letterSpacing: 0.5,
                        ),
                      ),
                      SizedBox(height: 16.h),

                      // Variants list
                      ...List.generate(variants.length, (index) {
                        return _buildVariantFields(index);
                      }),

                      // Add variant button
                      GestureDetector(
                        onTap: _addVariant,
                        child: Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(vertical: 14.h),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(
                              color: ColorConstant.brandColor,
                              style: BorderStyle.solid,
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.add,
                                color: ColorConstant.brandColor,
                                size: 18.sp,
                              ),
                              SizedBox(width: 6.w),
                              Text(
                                'Add variant',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w600,
                                  color: ColorConstant.brandColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      SizedBox(height: 24.h),

                      // Success indicator
                      if (isValid)
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(16.w),
                          decoration: BoxDecoration(
                            color: ColorConstant.green.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.check_circle,
                                color: ColorConstant.green,
                                size: 20.sp,
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Price set',
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w600,
                                        color: ColorConstant.green,
                                      ),
                                    ),
                                    SizedBox(height: 2.h),
                                    Text(
                                      _getPriceSummary(),
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        color: ColorConstant.green,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                      SizedBox(height: 20.h),
                    ],
                  ),
                ),
              ),

              // Save button
              Container(
                padding: EdgeInsets.all(20.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    top: BorderSide(
                      color: ColorConstant.borderColor,
                      width: 1,
                    ),
                  ),
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isValid
                        ? () {
                            widget.onSave(_getVariantData());
                            Get.back();
                          }
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isValid
                          ? ColorConstant.brandColor
                          : ColorConstant.grey,
                      padding: EdgeInsets.symmetric(vertical: 16.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      'Save change',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVariantFields(int index) {
    final variant = variants[index];
    final canRemove = variants.length > 1;

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      child: Column(
        children: [
          // Variant name with remove button
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: variant.nameController,
                  decoration: InputDecoration(
                    hintText: 'Variant name (e.g., Regular)',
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
                      borderSide: BorderSide(
                        color: ColorConstant.brandColor,
                        width: 2,
                      ),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 14.h,
                    ),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              if (canRemove) ...[
                SizedBox(width: 12.w),
                GestureDetector(
                  onTap: () => _removeVariant(index),
                  child: Icon(
                    Icons.close,
                    color: ColorConstant.red,
                    size: 24.sp,
                  ),
                ),
              ],
            ],
          ),

          SizedBox(height: 12.h),

          // Price field
          TextField(
            controller: variant.priceController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: 'Price',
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
                borderSide: BorderSide(
                  color: ColorConstant.brandColor,
                  width: 2,
                ),
              ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16.w,
                vertical: 14.h,
              ),
            ),
            onChanged: (_) => setState(() {}),
          ),

          SizedBox(height: 12.h),

          // Stock field
          TextField(
            controller: variant.stockController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: 'Stock quantity',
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
                borderSide: BorderSide(
                  color: ColorConstant.brandColor,
                  width: 2,
                ),
              ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16.w,
                vertical: 14.h,
              ),
            ),
            onChanged: (_) => setState(() {}),
          ),

          SizedBox(height: 16.h),
        ],
      ),
    );
  }
}

class VariantItem {
  final TextEditingController nameController;
  final TextEditingController priceController;
  final TextEditingController stockController;

  VariantItem({
    required this.nameController,
    required this.priceController,
    required this.stockController,
  });

  void dispose() {
    nameController.dispose();
    priceController.dispose();
    stockController.dispose();
  }
}
