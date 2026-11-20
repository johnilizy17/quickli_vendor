import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../constants/color_constant.dart';
import '../controllers/branch_controller.dart';

class BranchView extends GetView<BranchController> {
  const BranchView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: RefreshIndicator(
                onRefresh: controller.loadBranches,
                color: ColorConstant.brandColor,
                child: Obx(() {
                  if (controller.isLoading.value && controller.branches.isEmpty) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (controller.branches.isEmpty) {
                    return _buildEmptyState();
                  }

                  return ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.all(20.w),
                    itemCount: controller.branches.length,
                    separatorBuilder: (context, index) => SizedBox(height: 16.h),
                    itemBuilder: (context, index) {
                      final branch = controller.branches[index];
                      return _buildBranchCard(branch);
                    },
                  );
                }),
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
          Text(
            'Branches',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: ColorConstant.samantic,
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: controller.addBranch,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
              decoration: BoxDecoration(
                color: ColorConstant.brandColor,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Row(
                children: [
                  Icon(Icons.add, color: Colors.white, size: 20.sp),
                  SizedBox(width: 6.w),
                  Text(
                    'Add Branch',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Container(
        height: Get.height * 0.7,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 120.w,
                height: 120.w,
                decoration: BoxDecoration(
                  color: ColorConstant.brandColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.store_outlined,
                  size: 60.sp,
                  color: ColorConstant.brandColor,
                ),
              ),
              SizedBox(height: 24.h),
              Text(
                'No branches yet',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: ColorConstant.black,
                ),
              ),
              SizedBox(height: 8.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 40.w),
                child: Text(
                  'Add your first branch to start managing multiple locations',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: ColorConstant.grey,
                    height: 1.5,
                  ),
                ),
              ),
              SizedBox(height: 32.h),
              GestureDetector(
                onTap: controller.addBranch,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 14.h),
                  decoration: BoxDecoration(
                    color: ColorConstant.brandColor,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add, color: Colors.white, size: 20.sp),
                      SizedBox(width: 8.w),
                      Text(
                        'Add Branch',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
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

  Widget _buildBranchCard(Map<String, dynamic> branch) {
    final isOpen = branch['isOpen'] ?? false;
    final isPaused = branch['isPaused'] ?? false;
    final status = isPaused ? 'Paused' : (isOpen ? 'Open' : 'Closed');
    final statusColor = isPaused
        ? ColorConstant.orange
        : (isOpen ? ColorConstant.green : ColorConstant.red);

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: ColorConstant.borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Branch name and status
          Row(
            children: [
              Expanded(
                child: Text(
                  branch['name'] ?? 'Branch',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: ColorConstant.black,
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6.w,
                      height: 6.w,
                      decoration: BoxDecoration(
                        color: statusColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 6.w),
                    Text(
                      status,
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          SizedBox(height: 8.h),
          
          // Address
          Text(
            branch['address'] ?? 'No address',
            style: TextStyle(
              fontSize: 13.sp,
              color: ColorConstant.grey,
            ),
          ),
          
          SizedBox(height: 16.h),
          
          // Stats
          Row(
            children: [
              _buildStatItem(
                '${branch['activeOrders'] ?? 0}',
                'Active Orders',
              ),
              SizedBox(width: 24.w),
              _buildStatItem(
                '₦${_formatAmount(branch['todayRevenue'] ?? 0)}',
                'Today\'s Rev',
              ),
              SizedBox(width: 24.w),
              _buildStatItem(
                '${branch['avgPrepTime'] ?? 0} min',
                'Avg Prep',
              ),
            ],
          ),
          
          SizedBox(height: 16.h),
          
          // Staff and actions
          Row(
            children: [
              Icon(
                Icons.people_outline,
                size: 16.sp,
                color: ColorConstant.grey,
              ),
              SizedBox(width: 6.w),
              Text(
                '${branch['staffCount'] ?? 0} staff',
                style: TextStyle(
                  fontSize: 13.sp,
                  color: ColorConstant.grey,
                ),
              ),
              const Spacer(),
              
              // Open/Pause button
              if (isPaused)
                GestureDetector(
                  onTap: () => controller.toggleBranchStatus(branch),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
                    decoration: BoxDecoration(
                      color: ColorConstant.green,
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Text(
                      'Open',
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              
              SizedBox(width: 8.w),
              
              // Manage button
              GestureDetector(
                onTap: () => controller.manageBranch(branch),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(color: ColorConstant.brandColor),
                  ),
                  child: Text(
                    'Manage',
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                      color: ColorConstant.brandColor,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String value, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w700,
            color: ColorConstant.black,
          ),
        ),
        SizedBox(height: 2.h),
        Text(
          label,
          style: TextStyle(
            fontSize: 11.sp,
            color: ColorConstant.grey,
          ),
        ),
      ],
    );
  }

  String _formatAmount(num amount) {
    if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(1)}k';
    }
    return amount.toStringAsFixed(0);
  }
}
