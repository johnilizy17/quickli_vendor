import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../constants/color_constant.dart';
import '../../../constants/image_constant.dart';
import '../controllers/earnings_controller.dart';

class EarningsView extends GetView<EarningsController> {
  const EarningsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: RefreshIndicator(
          color: ColorConstant.brandColor,
          onRefresh: controller.refreshEarnings,
          child: CustomScrollView(
            slivers: [
              _buildAppBar(),
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(20.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildWalletBalanceCard(),
                      SizedBox(height: 16.h),
                      _buildRequestPayoutButton(),
                      SizedBox(height: 24.h),
                      _buildEarningsStats(),
                      SizedBox(height: 32.h),
                      _buildPayoutDetail(),
                      SizedBox(height: 16.h),
                      _buildBankAccount(),
                      SizedBox(height: 32.h),
                      _buildTransactionHistory(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      pinned: false,
      floating: false,
      leading: IconButton(
        icon: Icon(Icons.arrow_back_ios, size: 20.sp, color: ColorConstant.black),
        onPressed: () => Get.back(),
      ),
      title: Text(
        'Earnings',
        style: TextStyle(
          fontSize: 18.sp,
          fontWeight: FontWeight.w600,
          color: ColorConstant.black,
        ),
      ),
    );
  }

  Widget _buildWalletBalanceCard() {
    return Obx(() => Container(
      width: double.infinity,
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            ColorConstant.gradientStart,
            ColorConstant.gradientEndPay,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: ColorConstant.brandColor.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Withdrawable Balance',
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w500,
              color: Colors.white.withOpacity(0.9),
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            '₦${controller.formatAmount(controller.withdrawableBalance.value)}',
            style: TextStyle(
              fontSize: 32.sp,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
    ));
  }

  Widget _buildRequestPayoutButton() {
    return GestureDetector(
      onTap: controller.requestPayout,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 16.h),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              ColorConstant.lightPurpleAccent,
              ColorConstant.lightPurpleAccent,
            ],
          ),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              ImageConstant.payoutIcon,
              width: 20.w,
              height: 20.h,
              colorFilter: ColorFilter.mode(
                ColorConstant.gradientStart,
                BlendMode.srcIn,
              ),
            ),
            SizedBox(width: 8.w),
            Text(
              'Withdraw Funds',
              style: TextStyle(
                fontSize: 15.sp,
                fontWeight: FontWeight.w600,
                color: ColorConstant.gradientStart,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEarningsStats() {
    return Obx(() => Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                label: 'Total Earnings',
                amount: controller.totalEarnings.value,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: _buildStatCard(
                label: 'Pending Payout',
                amount: controller.pendingPayout.value,
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                label: 'Referral Earnings',
                amount: controller.referralEarnings.value,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: _buildStatCard(
                label: 'Withdrawable Balance',
                amount: controller.withdrawableBalance.value,
              ),
            ),
          ],
        ),
      ],
    ));
  }

  Widget _buildStatCard({required String label, required double amount}) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: ColorConstant.white,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: ColorConstant.whiteSnow),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10.sp,
              fontWeight: FontWeight.w600,
              color: ColorConstant.deepGrey,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            '₦${controller.formatAmount(amount)}',
            style: TextStyle(
                fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: ColorConstant.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPayoutDetail() {
    return GestureDetector(
      onTap: controller.goToPayoutDetails,
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: ColorConstant.borderColor),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                'Payout Detail',
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w600,
                  color: ColorConstant.black,
                ),
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 16.sp,
              color: ColorConstant.grey,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBankAccount() {
    return GestureDetector(
      onTap: controller.goToBankAccount,
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: ColorConstant.borderColor),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                'Bank Account',
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w600,
                  color: ColorConstant.black,
                ),
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 16.sp,
              color: ColorConstant.grey,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionHistory() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: ColorConstant.borderColor),
      ),
      child: Column(
        children: [
          // Header
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Transaction History',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    color: ColorConstant.black,
                  ),
                ),
                GestureDetector(
                  onTap: controller.viewAllTransactions,
                  child: Text(
                    'View All',
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                      color: ColorConstant.brandColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Transactions List
          Obx(() {
            if (controller.isLoading.value && controller.transactions.isEmpty) {
              return Padding(
                padding: EdgeInsets.all(40.h),
                child: Center(
                  child: CircularProgressIndicator(
                    color: ColorConstant.brandColor,
                  ),
                ),
              );
            }

            if (controller.transactions.isEmpty) {
              return Padding(
                padding: EdgeInsets.all(40.h),
                child: Center(
                  child: Column(
                    children: [
                      Text(
                        '💰',
                        style: TextStyle(fontSize: 48.sp),
                      ),
                      SizedBox(height: 12.h),
                      Text(
                        'No transactions yet',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: ColorConstant.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            return ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              itemCount: controller.transactions.length > 3 
                  ? 3 
                  : controller.transactions.length,
              separatorBuilder: (context, index) => Divider(
                height: 1,
                thickness: 1,
                color: ColorConstant.borderColor,
              ),
              itemBuilder: (context, index) {
                final transaction = controller.transactions[index];
                return _buildTransactionItem(transaction);
              },
            );
          }),
        ],
      ),
    );
  }

  Widget _buildTransactionItem(Map<String, dynamic> transaction) {
    final amount = (transaction['netAmount'] ?? transaction['amount'] ?? 0).toDouble();
    final date = transaction['createdAt'] ?? transaction['date'] ?? '';
    final status = transaction['status'] ?? 'pending';
    final userTransactionType = transaction['userTransactionType'] ?? 'Transaction';

    // Format the transaction type to be readable
    String transactionTitle = userTransactionType
        .replaceAll('_', ' ')
        .split(' ')
        .map((word) => word.isEmpty ? '' : word[0].toUpperCase() + word.substring(1).toLowerCase())
        .join(' ');

    String formattedDate = '';
    try {
      final dateTime = DateTime.parse(date);
      formattedDate = DateFormat('MMM d, yyyy').format(dateTime);
    } catch (e) {
      formattedDate = date;
    }

    Color statusColor = ColorConstant.green;
    String statusText = 'Paid';
    
    if (status == 'pending') {
      statusColor = ColorConstant.orange;
      statusText = 'Pending';
    } else if (status == 'failed') {
      statusColor = ColorConstant.red;
      statusText = 'Failed';
    }

    return Container(
      padding: EdgeInsets.all(16.w),
      color: Colors.white,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transactionTitle,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: ColorConstant.black,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 4.h),
                Text(
                  '₦${controller.formatAmount(amount)}',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    color: ColorConstant.black,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  formattedDate,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: ColorConstant.grey,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6.r),
            ),
            child: Text(
              statusText,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: statusColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
