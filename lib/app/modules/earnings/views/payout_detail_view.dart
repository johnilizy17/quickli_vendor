import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../constants/color_constant.dart';
import '../controllers/payout_detail_controller.dart';

class PayoutDetailView extends GetView<PayoutDetailController> {
  const PayoutDetailView({super.key});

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
          'Payout Detail',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: ColorConstant.black,
          ),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return Center(
            child: CircularProgressIndicator(
              color: ColorConstant.brandColor,
            ),
          );
        }

        return SingleChildScrollView(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCommissionBreakdown(),
              SizedBox(height: 24.h),
              _buildRefundDeduction(),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildCommissionBreakdown() {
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
          Text(
            'Commission Breakdown',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
              color: ColorConstant.black,
            ),
          ),
          SizedBox(height: 16.h),
          
          // Date Range
          Obx(() => Text(
            controller.dateRange.value,
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w500,
              color: ColorConstant.grey,
              letterSpacing: 0.5,
            ),
          )),
          SizedBox(height: 12.h),
          
          // Gross Revenue
          Obx(() => _buildAmountRow(
            'Gross Revenue',
            controller.grossRevenue.value,
            isPositive: true,
            isBold: true,
          )),
          
          SizedBox(height: 20.h),
          
          // Deductions Header
          Text(
            'Deductions',
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w700,
              color: ColorConstant.black,
            ),
          ),
          SizedBox(height: 12.h),
          
          // Platform Fee
          Obx(() => _buildDeductionItem(
            'Quickli Platform Fee',
            '${controller.platformFeePercentage.value}% of gross',
            controller.platformFee.value,
            description: 'Covers platform maintenance, customer support, marketing, and order management.',
          )),
          
          SizedBox(height: 12.h),
          
          // Payment Processing
          Obx(() => _buildDeductionItem(
            'Payment Processing',
            '${controller.paymentProcessingPercentage.value}% of gross',
            controller.paymentProcessingFee.value,
          )),
          
          SizedBox(height: 12.h),
          
          // Logistics Coordination
          Obx(() => _buildDeductionItem(
            'Logistics Coordination',
            '${controller.logisticsCoordinationPercentage.value}% of gross',
            controller.logisticsCoordination.value,
          )),
          
          SizedBox(height: 16.h),
          Divider(color: ColorConstant.borderColor, height: 1),
          SizedBox(height: 16.h),
          
          // Total Deductions
          Obx(() => _buildAmountRow(
            'Total Deductions',
            controller.totalDeductions.value,
            isPositive: false,
            isBold: true,
          )),
          
          SizedBox(height: 20.h),
          
          // Net to Vendor
          Obx(() => Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: ColorConstant.brandColor.withOpacity(0.05),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Net to Vendor',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    color: ColorConstant.black,
                  ),
                ),
                Text(
                  '₦${controller.formatAmount(controller.netToVendor.value)}',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    color: ColorConstant.brandColor,
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildRefundDeduction() {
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
          Text(
            'Refund Deduction',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
              color: ColorConstant.black,
            ),
          ),
          SizedBox(height: 16.h),
          
          // Refund Summary
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total Refunds Deducted',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: ColorConstant.grey,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Obx(() => Text(
                    '-₦${controller.formatAmount(controller.totalRefundsDeducted.value)}',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w700,
                      color: ColorConstant.red,
                    ),
                  )),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Refund Count',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: ColorConstant.grey,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Obx(() => Text(
                    '${controller.refundCount.value}',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w700,
                      color: ColorConstant.black,
                    ),
                  )),
                ],
              ),
            ],
          ),
          
          SizedBox(height: 20.h),
          
          // Refund Line Items Header
          Text(
            'Refund Line Items',
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w700,
              color: ColorConstant.black,
            ),
          ),
          SizedBox(height: 12.h),
          
          // Refund Items
          Obx(() => ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: controller.refundLineItems.length,
            separatorBuilder: (context, index) => SizedBox(height: 12.h),
            itemBuilder: (context, index) {
              final refund = controller.refundLineItems[index];
              return _buildRefundItem(refund);
            },
          )),
          
          SizedBox(height: 16.h),
          
          // Refund Policy Notice
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: ColorConstant.orange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Refund Policy',
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w700,
                          color: ColorConstant.orange,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        'Verified customer refunds are deducted from your next payout cycle. Disputes can be raised within 7 days via Finance Support.',
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: ColorConstant.orange.withOpacity(0.9),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAmountRow(String label, double amount, {bool isPositive = false, bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
            color: ColorConstant.black,
          ),
        ),
        Text(
          '₦${controller.formatAmount(amount)}',
          style: TextStyle(
            fontSize: isBold ? 16.sp : 14.sp,
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w600,
            color: isPositive ? ColorConstant.black : ColorConstant.black,
          ),
        ),
      ],
    );
  }

  Widget _buildDeductionItem(String title, String subtitle, double amount, {String? description}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                      color: ColorConstant.black,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: ColorConstant.grey,
                    ),
                  ),
                ],
              ),
            ),
            Row(
              children: [
                Text(
                  '-₦${controller.formatAmount(amount)}',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: ColorConstant.red,
                  ),
                ),
                if (description != null) ...[
                  SizedBox(width: 4.w),
                  Icon(
                    Icons.keyboard_arrow_down,
                    size: 16.sp,
                    color: ColorConstant.red,
                  ),
                ],
              ],
            ),
          ],
        ),
        if (description != null) ...[
          SizedBox(height: 8.h),
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: ColorConstant.grey.withOpacity(0.05),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Text(
              description,
              style: TextStyle(
                fontSize: 11.sp,
                color: ColorConstant.grey,
                height: 1.4,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildRefundItem(Map<String, dynamic> refund) {
    return GestureDetector(
      onTap: () => controller.viewRefundDetail(refund),
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: ColorConstant.borderColor),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    refund['orderId'] ?? '',
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w700,
                      color: ColorConstant.black,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    '${refund['reason']} · ${refund['date']}',
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: ColorConstant.grey,
                    ),
                  ),
                ],
              ),
            ),
            Row(
              children: [
                Text(
                  '-₦${controller.formatAmount((refund['amount'] ?? 0).toDouble())}',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: ColorConstant.red,
                  ),
                ),
                SizedBox(width: 4.w),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 12.sp,
                  color: ColorConstant.red,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
