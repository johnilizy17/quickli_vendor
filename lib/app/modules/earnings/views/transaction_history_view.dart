import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../constants/color_constant.dart';
import '../controllers/transaction_history_controller.dart';

class TransactionHistoryView extends GetView<TransactionHistoryController> {
  const TransactionHistoryView({super.key});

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
          'Transaction History',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: ColorConstant.black,
          ),
        ),
      ),
      body: RefreshIndicator(
        color: ColorConstant.brandColor,
        onRefresh: controller.refreshTransactions,
        child: Obx(() {
          if (controller.isLoading.value && controller.transactions.isEmpty) {
            return Center(
              child: CircularProgressIndicator(
                color: ColorConstant.brandColor,
              ),
            );
          }

          if (controller.transactions.isEmpty) {
            return _buildEmptyState();
          }

          return _buildTransactionList();
        }),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '💰',
            style: TextStyle(fontSize: 64.sp),
          ),
          SizedBox(height: 16.h),
          Text(
            'No transactions yet',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: ColorConstant.black,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Your transaction history will appear here',
            style: TextStyle(
              fontSize: 14.sp,
              color: ColorConstant.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionList() {
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.all(16.w),
            itemCount: controller.transactions.length + (controller.hasMore.value ? 1 : 0),
            itemBuilder: (context, index) {
              // Load more indicator
              if (index == controller.transactions.length) {
                return Obx(() {
                  if (controller.isLoadingMore.value) {
                    return Padding(
                      padding: EdgeInsets.symmetric(vertical: 16.h),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: ColorConstant.brandColor,
                        ),
                      ),
                    );
                  }
                  
                  return Padding(
                    padding: EdgeInsets.symmetric(vertical: 16.h),
                    child: Center(
                      child: TextButton(
                        onPressed: controller.loadMoreTransactions,
                        child: Text(
                          'Load More',
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: ColorConstant.brandColor,
                          ),
                        ),
                      ),
                    ),
                  );
                });
              }

              // Transaction card wrapper
              return Padding(
                padding: EdgeInsets.only(bottom: 16.h),
                child: _buildTransactionCard(index),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionCard(int startIndex) {
    // Group transactions by date or show single card with multiple items
    // For now, we'll show a card with a single transaction
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: ColorConstant.borderColor),
      ),
      child: _buildTransactionItem(controller.transactions[startIndex], showBorder: false),
    );
  }

  Widget _buildTransactionItem(Map<String, dynamic> transaction, {bool showBorder = true}) {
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
    String formattedTime = '';
    try {
      final dateTime = DateTime.parse(date);
      formattedDate = DateFormat('MMM d, yyyy').format(dateTime);
      formattedTime = DateFormat('h:mm a').format(dateTime);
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

    return GestureDetector(
      onTap: () => controller.viewTransactionDetail(transaction),
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          border: showBorder 
              ? Border(bottom: BorderSide(color: ColorConstant.borderColor, width: 1))
              : null,
        ),
        child: Row(
          children: [
            // Icon
            Container(
              width: 48.w,
              height: 48.w,
              decoration: BoxDecoration(
                color: ColorConstant.brandColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(
                _getTransactionIcon(userTransactionType),
                color: ColorConstant.brandColor,
                size: 24.sp,
              ),
            ),
            SizedBox(width: 12.w),
            
            // Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          transactionTitle,
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: ColorConstant.black,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                        child: Text(
                          statusText,
                          style: TextStyle(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w600,
                            color: statusColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    '₦${controller.formatAmount(amount)}',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w700,
                      color: ColorConstant.black,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Row(
                    children: [
                      Text(
                        formattedDate,
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: ColorConstant.grey,
                        ),
                      ),
                      if (formattedTime.isNotEmpty) ...[
                        Text(
                          ' • ',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: ColorConstant.grey,
                          ),
                        ),
                        Text(
                          formattedTime,
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: ColorConstant.grey,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(width: 8.w),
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

  IconData _getTransactionIcon(String transactionType) {
    final type = transactionType.toLowerCase();
    
    if (type.contains('order') || type.contains('payment')) {
      return Icons.shopping_bag_outlined;
    } else if (type.contains('withdrawal') || type.contains('payout')) {
      return Icons.account_balance_wallet_outlined;
    } else if (type.contains('refund')) {
      return Icons.refresh;
    } else if (type.contains('referral') || type.contains('bonus')) {
      return Icons.card_giftcard;
    } else {
      return Icons.receipt_long;
    }
  }
}
