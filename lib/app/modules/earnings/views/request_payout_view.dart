import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../constants/color_constant.dart';
import '../controllers/request_payout_controller.dart';

class RequestPayoutView extends GetView<RequestPayoutController> {
  const RequestPayoutView({super.key});

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;
    final screenHeight = MediaQuery.of(context).size.height;
    
    return Container(
      constraints: BoxConstraints(
        maxHeight: bottomPadding > 0 
            ? screenHeight - bottomPadding - 50.h  // When keyboard is visible
            : screenHeight * 0.75, // Max 75% when keyboard hidden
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
          _buildHeader(),
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildAvailableBalance(),
                  SizedBox(height: 24.h),
                  _buildAmountField(),
                  SizedBox(height: 32.h),
                  _buildWithdrawButton(),
                  SizedBox(height: bottomPadding > 0 ? bottomPadding : 0),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: ColorConstant.borderColor,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Request Payout',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                    color: ColorConstant.black,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'Withdraw money to your saved bank account',
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w400,
                    color: ColorConstant.grey,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 12.w),
          GestureDetector(
            onTap: () => Get.back(),
            child: Container(
              padding: EdgeInsets.all(4.w),
              child: Icon(
                Icons.close,
                size: 24.sp,
                color: ColorConstant.grey,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvailableBalance() {
    return Obx(() => Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: ColorConstant.lightPurple.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: ColorConstant.brandColor.withOpacity(0.2),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Available Balance',
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                  color: ColorConstant.grey,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                '₦${_formatAmount(controller.withdrawableBalance)}',
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w700,
                  color: ColorConstant.brandColor,
                ),
              ),
            ],
          ),
          GestureDetector(
            onTap: controller.setMaxAmount,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: ColorConstant.brandColor,
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Text(
                'Use Max',
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    ));
  }

  Widget _buildAmountField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Amount',
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: ColorConstant.black,
          ),
        ),
        SizedBox(height: 8.h),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          decoration: BoxDecoration(
            color: ColorConstant.whiteCard,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: ColorConstant.borderColor),
          ),
          child: Row(
            children: [
              Text(
                '₦',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: ColorConstant.black,
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: TextField(
                  controller: controller.amountController,
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                    color: ColorConstant.black,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                  ],
                  decoration: InputDecoration(
                    hintText: '0',
                    hintStyle: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w600,
                      color: ColorConstant.grey.withOpacity(0.4),
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 16.h),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 8.h),
        Obx(() {
          if (!controller.isValidAmount.value &&
              controller.amountController.text.isNotEmpty) {
            final text = controller.amountController.text.replaceAll(',', '');
            final amount = double.tryParse(text) ?? 0;
            
            if (amount > controller.withdrawableBalance) {
              return Text(
                'Amount exceeds available balance',
                style: TextStyle(
                  fontSize: 12.sp,
                  color: ColorConstant.red,
                ),
              );
            }
          }
          return const SizedBox.shrink();
        }),
      ],
    );
  }

  Widget _buildWithdrawButton() {
    return Obx(() => GestureDetector(
      onTap: controller.isValidAmount.value && !controller.isLoading.value
          ? controller.requestPayout
          : null,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 16.h),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: controller.isValidAmount.value && !controller.isLoading.value
                ? [
                    ColorConstant.brandColor,
                    ColorConstant.brandColor.withOpacity(0.9),
                  ]
                : [
                    ColorConstant.grey.withOpacity(0.3),
                    ColorConstant.grey.withOpacity(0.3),
                  ],
          ),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: controller.isLoading.value
            ? Center(
                child: SizedBox(
                  width: 24.w,
                  height: 24.w,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                ),
              )
            : Text(
                'Withdraw Money',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
      ),
    ));
  }

  String _formatAmount(double amount) {
    return amount.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
  }
}
