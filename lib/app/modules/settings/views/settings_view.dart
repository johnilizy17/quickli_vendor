import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../constants/color_constant.dart';
import '../controllers/settings_controller.dart';

class SettingsView extends GetView<SettingsController> {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            size: 20.sp,
            color: ColorConstant.samantic,
          ),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Settings',
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
            color: ColorConstant.samantic,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
              child: Column(
                children: [
                  // Settings card with all items
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: Color(0xFFE0E0E0), width: 1),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Column(
                      children: [
                        // Change password
                        _SettingsItem(
                          icon: "🔑",
                          iconColor: Color(0xFFFFA726), // Orange
                          iconBgColor: Color(0xFFFFF3E0),
                          title: 'Change password',
                          subtitle: 'Last changed 2 months ago',
                          onTap: () => controller.navigateToChangePassword(),
                          showBorder: true,
                        ),

                        // Activity Log
                        _SettingsItem(
                          icon: "📋",
                          iconColor: Color(0xFF9E9E9E), // Grey
                          iconBgColor: Color(0xFFF5F5F5),
                          title: 'Activity Log',
                          onTap: () => controller.navigateToActivityLog(),
                          showBorder: true,
                        ),

                        // Legal & Policies
                        _SettingsItem(
                          icon: "⚖️",
                          iconColor: Color(0xFF9E9E9E), // Grey
                          iconBgColor: Color(0xFFF5F5F5),
                          title: 'Legal & Policies',
                          onTap: () => controller.navigateToLegalPolicies(),
                          showBorder: false,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Delete account button at bottom
          SafeArea(
            child: Padding(
              padding: EdgeInsets.all(20.w),
              child: SizedBox(
                width: double.infinity,
                height: 50.h,
                child: OutlinedButton(
                  onPressed: () => controller.showDeleteAccountDialog(),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Colors.red, width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    backgroundColor: Colors.white,
                  ),
                  child: Text(
                    'Delete your business account',
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.red,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsItem extends StatelessWidget {
  final String icon;
  final Color iconColor;
  final Color iconBgColor;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final bool showBorder;

  const _SettingsItem({
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    required this.title,
    this.subtitle,
    required this.onTap,
    this.showBorder = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        decoration: BoxDecoration(
          border: showBorder
              ? Border(bottom: BorderSide(color: Color(0xFFE0E0E0), width: 1))
              : null,
        ),
        child: Row(
          children: [
            // Icon with background
            Container(
              padding: EdgeInsets.all(10.h),
              child: Text(
                icon,
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w600,
                  color: ColorConstant.samantic,
                ),
              ),
            ),

            SizedBox(width: 12.w),

            // Title and subtitle
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: ColorConstant.blackBold,
                    ),
                  ),
                  if (subtitle != null) ...[
                    SizedBox(height: 2.h),
                    Text(
                      subtitle!,
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w400,
                        color: ColorConstant.lighengrey,
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Arrow icon
            Icon(
              Icons.arrow_forward_ios,
              size: 10.sp,
              color: ColorConstant.greyIconLight,
            ),
          ],
        ),
      ),
    );
  }
}
