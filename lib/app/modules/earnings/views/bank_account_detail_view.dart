import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../constants/color_constant.dart';
import '../controllers/bank_account_controller.dart';

class BankAccountDetailView extends GetView<EarningsBankAccountController> {
  const BankAccountDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, size: 20.sp, color: ColorConstant.black),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Bank Account',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: ColorConstant.black,
          ),
        ),
      ),
      body: RefreshIndicator(
        color: ColorConstant.brandColor,
        onRefresh: controller.refreshBankAccount,
        child: Obx(() {
          if (controller.isLoading.value && controller.bankAccountData.value == null) {
            return Center(
              child: CircularProgressIndicator(
                color: ColorConstant.brandColor,
              ),
            );
          }

          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.all(20.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildBankAccountCard(),
                SizedBox(height: 20.h),
                _buildChangeBankButton(),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildBankAccountCard() {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: ColorConstant.borderColor, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Bank header with logo and verified badge
          Row(
            children: [
              // Bank icon/logo
              Container(
                width: 48.w,
                height: 48.w,
                decoration: BoxDecoration(
                  color: ColorConstant.brandColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Center(
                  child: Text(
                    '🏦',
                    style: TextStyle(fontSize: 24.sp),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Obx(() => Text(
                      controller.bankName.value,
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w700,
                        color: ColorConstant.black,
                      ),
                    )),
                    SizedBox(height: 4.h),
                    Obx(() {
                      if (controller.isVerified.value) {
                        return Row(
                          children: [
                            Icon(
                              Icons.verified,
                              size: 14.sp,
                              color: ColorConstant.green,
                            ),
                            SizedBox(width: 4.w),
                            Text(
                              'Verified',
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w600,
                                color: ColorConstant.green,
                              ),
                            ),
                          ],
                        );
                      }
                      return const SizedBox.shrink();
                    }),
                  ],
                ),
              ),
            ],
          ),
          
          SizedBox(height: 24.h),
          
          // Account Name
          Text(
            'ACCOUNT NAME',
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w600,
              color: ColorConstant.grey,
              letterSpacing: 0.5,
            ),
          ),
          SizedBox(height: 8.h),
          Obx(() => Text(
            controller.accountName.value,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: ColorConstant.black,
            ),
          )),
          
          SizedBox(height: 20.h),
          
          // Account Number
          Text(
            'ACCOUNT NUMBER',
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w600,
              color: ColorConstant.grey,
              letterSpacing: 0.5,
            ),
          ),
          SizedBox(height: 8.h),
          Obx(() => Row(
            children: [
              Text(
                controller.maskedAccountNumber,
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w700,
                  color: ColorConstant.black,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          )),
        ],
      ),
    );
  }

  Widget _buildChangeBankButton() {
    return GestureDetector(
      onTap: controller.changeBankDetails,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 16.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: ColorConstant.brandColor, width: 1.5),
        ),
        child: Center(
          child: Text(
            'Change Bank Details',
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w600,
              color: ColorConstant.brandColor,
            ),
          ),
        ),
      ),
    );
  }
}
