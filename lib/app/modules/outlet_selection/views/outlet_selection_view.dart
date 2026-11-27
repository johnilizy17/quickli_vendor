import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../constants/color_constant.dart';
import '../../../routes/app_pages.dart';
import '../controllers/outlet_selection_controller.dart';

class OutletSelectionView extends GetView<OutletSelectionController> {
  const OutletSelectionView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: ColorConstant.samantic),
          onPressed: () => Get.offAllNamed(Routes.LOGIN),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select outlet',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: ColorConstant.samantic,
              ),
            ),
            Text(
              'Choose the outlet you want to manage',
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w400,
                color: ColorConstant.darkGrey,
              ),
            ),
          ],
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(ColorConstant.brandColor),
            ),
          );
        }

        if (controller.outlets.isEmpty) {
          return _EmptyOutletsState(onRegister: controller.registerNewOutlet);
        }

        return Column(
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.all(16.w),
                children: [
                  // Outlet list
                  ...controller.outlets.asMap().entries.map((entry) {
                    final index = entry.key;
                    final outlet = entry.value;

                    return Obx(() {
                      final isSelected = controller.selectedOutletId.value == outlet['_id'];
                      return _OutletCard(
                        outlet: outlet,
                        isSelected: isSelected,
                        onTap: () => controller.selectOutlet(outlet),
                        onEdit: () => controller.editOutlet(outlet),
                        avatarColor: controller.getAvatarColor(index),
                        initials: controller.getOutletInitials(outlet['name']),
                      );
                    });
                  }),

                  SizedBox(height: 8.h),

                  // Register new outlet button
                  _RegisterNewOutletCard(onTap: controller.registerNewOutlet),
                ],
              ),
            ),

            // Continue button
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: SafeArea(
                child: SizedBox(
                  width: double.infinity,
                  height: 52.h,
                  child: ElevatedButton(
                    onPressed: controller.continueToHome,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ColorConstant.brandColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      'Continue',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}

// ── Outlet Card ───────────────────────────────────────────────
class _OutletCard extends StatelessWidget {
  final Map<String, dynamic> outlet;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final Color avatarColor;
  final String initials;

  const _OutletCard({
    required this.outlet,
    required this.isSelected,
    required this.onTap,
    required this.onEdit,
    required this.avatarColor,
    required this.initials,
  });

  @override
  Widget build(BuildContext context) {
    final isHq = outlet['isHq'] == true;
    final address = outlet['address'] as String? ?? '';
    final kycStatus = (outlet['kycStatus'] as String? ?? 'unverified').toLowerCase();

    // Derive badge label + colour from kycStatus
    String statusLabel;
    Color statusColor;
    switch (kycStatus) {
      case 'verified':
        statusLabel = 'Active';
        statusColor = Colors.green;
        break;
      case 'pending':
        statusLabel = 'Pending';
        statusColor = Colors.orange;
        break;
      case 'requested':
        statusLabel = 'In Review';
        statusColor = Colors.blue;
        break;
      case 'rejected':
        statusLabel = 'Rejected';
        statusColor = Colors.red;
        break;
      case 'unverified':
      default:
        statusLabel = 'Unverified';
        statusColor = Colors.grey;
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: isSelected ? ColorConstant.fadedPurpleAccent : Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: isSelected ? ColorConstant.brandColor : ColorConstant.borderColor,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            // Avatar
            Container(
              width: 52.w,
              height: 52.w,
              decoration: BoxDecoration(
                color: avatarColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: outlet['logo'] != null && outlet['logo'].toString().isNotEmpty
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12.r),
                      child: Image.network(
                        outlet['logo'],
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Center(
                          child: Text(
                            initials,
                            style: TextStyle(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w700,
                              color: avatarColor,
                            ),
                          ),
                        ),
                      ),
                    )
                  : Center(
                      child: Text(
                        initials,
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w700,
                          color: avatarColor,
                        ),
                      ),
                    ),
            ),
            SizedBox(width: 12.w),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          outlet['name'],
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w600,
                            color: ColorConstant.samantic,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isHq) ...[
                        SizedBox(width: 6.w),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                          decoration: BoxDecoration(
                            color: ColorConstant.brandColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6.r),
                          ),
                          child: Text(
                            'HQ',
                            style: TextStyle(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w700,
                              color: ColorConstant.brandColor,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (address.isNotEmpty) ...[
                    SizedBox(height: 4.h),
                    Text(
                      address,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: ColorConstant.darkGrey,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(width: 10.w),

            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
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
                      SizedBox(width: 4.w),
                      Text(
                        statusLabel,
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w600,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 6.h),
                GestureDetector(
                  onTap: onEdit,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                    decoration: BoxDecoration(
                      border: Border.all(color: ColorConstant.borderColor),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.edit_outlined,
                          size: 13.sp,
                          color: ColorConstant.brandColor,
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          'Edit',
                          style: TextStyle(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w600,
                            color: ColorConstant.brandColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Register New Outlet Card ──────────────────────────────────
class _RegisterNewOutletCard extends StatelessWidget {
  final VoidCallback onTap;
  const _RegisterNewOutletCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: ColorConstant.greyCard,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: ColorConstant.borderColor),
        ),
        child: Row(
          children: [
            Container(
              width: 52.w,
              height: 52.w,
              decoration: BoxDecoration(
                color: ColorConstant.borderColor,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(Icons.add, color: ColorConstant.greyIcon, size: 26.sp),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Register new outlet',
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                      color: ColorConstant.samantic,
                    ),
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    'Add a new branch location',
                    style: TextStyle(fontSize: 12.sp, color: ColorConstant.darkGrey),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Empty state ───────────────────────────────────────────────
class _EmptyOutletsState extends StatelessWidget {
  final VoidCallback onRegister;
  const _EmptyOutletsState({required this.onRegister});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.store_outlined, size: 64.sp, color: ColorConstant.lightGrey),
            SizedBox(height: 20.h),
            Text(
              'No outlets found',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: ColorConstant.samantic,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'Register your first outlet to get started',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14.sp, color: ColorConstant.darkGrey),
            ),
            SizedBox(height: 32.h),
            SizedBox(
              width: double.infinity,
              height: 52.h,
              child: ElevatedButton(
                onPressed: onRegister,
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorConstant.brandColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'Register Outlet',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
