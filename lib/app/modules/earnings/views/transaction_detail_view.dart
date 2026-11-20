import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../constants/color_constant.dart';
import '../controllers/transaction_detail_controller.dart';

class TransactionDetailView extends GetView<TransactionDetailController> {
  const TransactionDetailView({super.key});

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
        title: Obx(() => Text(
          _getTitle(),
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: ColorConstant.black,
          ),
        )),
      ),
      body: RefreshIndicator(
        color: ColorConstant.brandColor,
        onRefresh: controller.refreshTransaction,
        child: Obx(() {
          if (controller.isLoading.value && controller.transactionData.value == null) {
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
                _buildStatusBanner(),
                SizedBox(height: 24.h),
                _buildAmountSection(),
                SizedBox(height: 24.h),
                _buildAdditionalInfo(),
                SizedBox(height: 24.h),
                _buildBreakdownSection(),
                SizedBox(height: 24.h),
                _buildBankInfo(),
                SizedBox(height: 24.h),
                _buildActionButtons(),
              ],
            ),
          );
        }),
      ),
    );
  }

  String _getTitle() {
    final status = controller.status.value.toLowerCase();
    if (status == 'processing') return 'Processing Payout';
    if (status == 'paid' || status == 'success') return 'Paid Payout';
    if (status == 'failed') return 'Failed Payout';
    if (status == 'on_hold') return 'Payout on Hold';
    return 'Pending Payout';
  }

  Widget _buildStatusBanner() {
    return Obx(() {
      final status = controller.status.value.toLowerCase();
      Color bgColor;
      Color textColor;
      IconData icon;

      if (status == 'processing') {
        bgColor = ColorConstant.brandColor.withOpacity(0.1);
        textColor = ColorConstant.brandColor;
        icon = Icons.refresh;
      } else if (status == 'paid' || status == 'success') {
        bgColor = ColorConstant.green.withOpacity(0.1);
        textColor = ColorConstant.green;
        icon = Icons.check_circle;
      } else if (status == 'failed') {
        bgColor = ColorConstant.red.withOpacity(0.1);
        textColor = ColorConstant.red;
        icon = Icons.error;
      } else if (status == 'on_hold') {
        bgColor = ColorConstant.orange.withOpacity(0.1);
        textColor = ColorConstant.orange;
        icon = Icons.pause_circle;
      } else {
        bgColor = ColorConstant.orange.withOpacity(0.1);
        textColor = ColorConstant.orange;
        icon = Icons.schedule;
      }

      return Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          children: [
            Icon(icon, color: textColor, size: 24.sp),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    controller.statusTitle.value,
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                      color: textColor,
                    ),
                  ),
                  if (controller.statusMessage.value.isNotEmpty) ...[
                    SizedBox(height: 4.h),
                    Text(
                      controller.statusMessage.value,
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: textColor.withOpacity(0.8),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildAmountSection() {
    return Obx(() {
      final status = controller.status.value.toLowerCase();
      String amountLabel = 'Payout Amount';
      
      if (status == 'paid' || status == 'success') {
        amountLabel = 'Amount Paid';
      } else if (status == 'failed') {
        amountLabel = 'Attempted Amount';
      } else if (status == 'on_hold') {
        amountLabel = 'Amount on Hold';
      }

      return Column(
        children: [
          Text(
            amountLabel,
            style: TextStyle(
              fontSize: 13.sp,
              color: ColorConstant.grey,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            '₦${controller.formatAmount(controller.payoutAmount.value)}',
            style: TextStyle(
              fontSize: 40.sp,
              fontWeight: FontWeight.w700,
              color: ColorConstant.black,
              letterSpacing: -1,
            ),
          ),
          if (controller.period.value.isNotEmpty || controller.bankAccountNumber.value.isNotEmpty) ...[
            SizedBox(height: 8.h),
            Text(
              controller.period.value.isNotEmpty 
                  ? controller.period.value
                  : '${controller.bankName.value} ${controller.bankAccountNumber.value}',
              style: TextStyle(
                fontSize: 13.sp,
                color: ColorConstant.grey,
              ),
            ),
          ],
          if (controller.estimatedRelease.value.isNotEmpty) ...[
            SizedBox(height: 4.h),
            Text(
              controller.estimatedRelease.value,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: ColorConstant.orange,
              ),
            ),
          ],
        ],
      );
    });
  }

  Widget _buildAdditionalInfo() {
    return Obx(() {
      final status = controller.status.value.toLowerCase();
      
      if (status == 'processing') {
        return _buildInfoRow('Transfer Initiated', controller.transferInitiatedDate.value);
      } else if (status == 'paid' || status == 'success') {
        return _buildInfoRow('Transaction Reference', controller.transactionReference.value);
      } else if (status == 'failed') {
        return _buildResolutionSteps();
      } else if (status == 'on_hold') {
        return _buildDocumentChecklist();
      }
      
      return const SizedBox.shrink();
    });
  }

  Widget _buildInfoRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12.sp,
            color: ColorConstant.grey,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          value,
          style: TextStyle(
            fontSize: 15.sp,
            fontWeight: FontWeight.w700,
            color: ColorConstant.black,
          ),
        ),
      ],
    );
  }

  Widget _buildResolutionSteps() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: ColorConstant.grey.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Steps to Resolve',
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w700,
              color: ColorConstant.black,
            ),
          ),
          SizedBox(height: 12.h),
          ...controller.resolutionSteps.asMap().entries.map((entry) {
            return Padding(
              padding: EdgeInsets.only(bottom: 12.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 24.w,
                    height: 24.w,
                    decoration: BoxDecoration(
                      color: ColorConstant.brandColor,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '${entry.key + 1}',
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      entry.value,
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: ColorConstant.black,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildDocumentChecklist() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: ColorConstant.grey.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Document Checklist',
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w700,
              color: ColorConstant.black,
            ),
          ),
          SizedBox(height: 12.h),
          ...controller.documentChecklist.map((doc) {
            final isCompleted = doc['status'] == 'completed';
            final isRequired = doc['status'] == 'required';
            
            return Padding(
              padding: EdgeInsets.only(bottom: 12.h),
              child: Row(
                children: [
                  Icon(
                    isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
                    color: isCompleted ? ColorConstant.green : ColorConstant.grey,
                    size: 20.sp,
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      doc['title'],
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: ColorConstant.black,
                      ),
                    ),
                  ),
                  if (isRequired)
                    Text(
                      'Required',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: ColorConstant.red,
                      ),
                    ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildBreakdownSection() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: ColorConstant.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Breakdown',
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w700,
              color: ColorConstant.black,
            ),
          ),
          SizedBox(height: 16.h),
          _buildBreakdownRow('Gross Sales', controller.grossSales.value),
          SizedBox(height: 12.h),
          _buildBreakdownRow('Platform Fee', controller.platformFee.value, isNegative: true),
          SizedBox(height: 12.h),
          _buildBreakdownRow('Refund Deductions', controller.refundDeductions.value, isNegative: true),
          SizedBox(height: 16.h),
          Divider(color: ColorConstant.borderColor, height: 1),
          SizedBox(height: 16.h),
          _buildBreakdownRow('Net Payout', controller.netPayout.value, isHighlight: true),
        ],
      ),
    );
  }

  Widget _buildBreakdownRow(String label, double amount, {bool isNegative = false, bool isHighlight = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: isHighlight ? FontWeight.w600 : FontWeight.w400,
            color: ColorConstant.black,
          ),
        ),
        Text(
          '${isNegative ? '-' : ''}₦${controller.formatAmount(amount)}',
          style: TextStyle(
            fontSize: isHighlight ? 16.sp : 14.sp,
            fontWeight: isHighlight ? FontWeight.w700 : FontWeight.w600,
            color: isHighlight 
                ? ColorConstant.brandColor 
                : isNegative 
                    ? ColorConstant.red 
                    : ColorConstant.black,
          ),
        ),
      ],
    );
  }

  Widget _buildBankInfo() {
    return Obx(() {
      if (controller.bankName.value.isEmpty) return const SizedBox.shrink();
      
      return Row(
        children: [
          Container(
            width: 40.w,
            height: 40.w,
            decoration: BoxDecoration(
              color: ColorConstant.brandColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Center(
              child: Text('🏦', style: TextStyle(fontSize: 20.sp)),
            ),
          ),
          SizedBox(width: 12.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Bank Account',
                style: TextStyle(
                  fontSize: 11.sp,
                  color: ColorConstant.grey,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                '${controller.bankName.value} ${controller.bankAccountNumber.value}',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: ColorConstant.black,
                ),
              ),
            ],
          ),
        ],
      );
    });
  }

  Widget _buildActionButtons() {
    return Obx(() {
      final status = controller.status.value.toLowerCase();
      
      if (status == 'paid' || status == 'success') {
        return _buildPrimaryButton(
          'Download Receipt',
          controller.downloadReceipt,
        );
      } else if (status == 'failed') {
        return Column(
          children: [
            _buildPrimaryButton('Update Bank Account', controller.updateBankAccount),
            SizedBox(height: 12.h),
            _buildSecondaryButton('Contact Support', controller.contactSupport),
          ],
        );
      } else if (status == 'on_hold') {
        return Column(
          children: [
            _buildPrimaryButton('View Compliance Status', controller.viewComplianceStatus),
            SizedBox(height: 12.h),
            _buildSecondaryButton('Contact Support', controller.contactSupport),
          ],
        );
      }
      
      return const SizedBox.shrink();
    });
  }

  Widget _buildPrimaryButton(String text, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 16.h),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              ColorConstant.brandColor,
              ColorConstant.brandColor.withOpacity(0.9),
            ],
          ),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSecondaryButton(String text, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 16.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: ColorConstant.black, width: 1.5),
        ),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w600,
              color: ColorConstant.black,
            ),
          ),
        ),
      ),
    );
  }
}
