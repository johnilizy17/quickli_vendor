import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../constants/color_constant.dart';

class DiscountModal extends StatefulWidget {
  final Map<String, dynamic>? initialDiscount;
  final Function(Map<String, dynamic>) onSave;

  const DiscountModal({
    Key? key,
    this.initialDiscount,
    required this.onSave,
  }) : super(key: key);

  @override
  State<DiscountModal> createState() => _DiscountModalState();
}

class _DiscountModalState extends State<DiscountModal> {
  final TextEditingController discountPriceController = TextEditingController();
  String discountType = 'percentage'; // 'percentage' or 'fixed'
  
  @override
  void initState() {
    super.initState();
    if (widget.initialDiscount != null) {
      discountPriceController.text = widget.initialDiscount!['value'].toString();
      discountType = widget.initialDiscount!['type'] ?? 'percentage';
    }
  }

  bool _isValid() {
    if (discountPriceController.text.trim().isEmpty) return false;
    final value = double.tryParse(discountPriceController.text) ?? 0;
    if (discountType == 'percentage') {
      return value > 0 && value <= 100;
    }
    return value > 0;
  }

  Map<String, dynamic> _getDiscountData() {
    return {
      'type': discountType,
      'value': double.tryParse(discountPriceController.text) ?? 0,
    };
  }

  String _getDiscountSummary() {
    if (!_isValid()) return '';
    final value = discountPriceController.text;
    if (discountType == 'percentage') {
      return '$value% off';
    }
    return '₦$value off';
  }

  @override
  void dispose() {
    discountPriceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;
    final isValid = _isValid();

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
                      'Add discount',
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
                        'DISCOUNT TYPE',
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w600,
                          color: ColorConstant.grey,
                          letterSpacing: 0.5,
                        ),
                      ),
                      SizedBox(height: 16.h),

                      // Discount type selector
                      Row(
                        children: [
                          Expanded(
                            child: _buildDiscountTypeOption(
                              'Percentage',
                              'percentage',
                              '%',
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: _buildDiscountTypeOption(
                              'Fixed Amount',
                              'fixed',
                              '₦',
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 24.h),

                      // Discount value field
                      Text(
                        'DISCOUNT VALUE',
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w600,
                          color: ColorConstant.grey,
                          letterSpacing: 0.5,
                        ),
                      ),
                      SizedBox(height: 12.h),

                      TextField(
                        controller: discountPriceController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          hintText: discountType == 'percentage'
                              ? 'e.g., 20'
                              : 'e.g., 500',
                          hintStyle: TextStyle(
                            fontSize: 14.sp,
                            color: ColorConstant.grey,
                          ),
                          prefixText: discountType == 'percentage' ? '' : '₦ ',
                          suffixText: discountType == 'percentage' ? '%' : '',
                          prefixStyle: TextStyle(
                            fontSize: 14.sp,
                            color: ColorConstant.black,
                            fontWeight: FontWeight.w500,
                          ),
                          suffixStyle: TextStyle(
                            fontSize: 14.sp,
                            color: ColorConstant.black,
                            fontWeight: FontWeight.w500,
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

                      if (discountType == 'percentage')
                        Padding(
                          padding: EdgeInsets.only(top: 8.h),
                          child: Text(
                            'Value must be between 1 and 100',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: ColorConstant.grey,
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
                                      'Discount set',
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w600,
                                        color: ColorConstant.green,
                                      ),
                                    ),
                                    SizedBox(height: 2.h),
                                    Text(
                                      _getDiscountSummary(),
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        color: ColorConstant.green,
                                      ),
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
                            widget.onSave(_getDiscountData());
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

  Widget _buildDiscountTypeOption(String label, String type, String symbol) {
    final isSelected = discountType == type;
    
    return GestureDetector(
      onTap: () {
        setState(() {
          discountType = type;
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 12.w),
        decoration: BoxDecoration(
          color: isSelected
              ? ColorConstant.brandColor.withValues(alpha: 0.1)
              : ColorConstant.whiteCard,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isSelected
                ? ColorConstant.brandColor
                : ColorConstant.borderColor,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Text(
              symbol,
              style: TextStyle(
                fontSize: 24.sp,
                fontWeight: FontWeight.w700,
                color: isSelected
                    ? ColorConstant.brandColor
                    : ColorConstant.grey,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
                color: isSelected
                    ? ColorConstant.brandColor
                    : ColorConstant.grey,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
