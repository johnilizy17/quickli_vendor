import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../constants/color_constant.dart';
import '../controllers/business_info_controller.dart';

class BusinessAddressStepView extends GetView<BusinessInfoController> {
  const BusinessAddressStepView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstant.white,
      body: Column(
        children: [
          // Header with SafeArea
          SafeArea(
            child: Padding(
              padding: EdgeInsets.only(left: 20.w, right: 20.w, top: 20.h, bottom: 8.h),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Get.back(),
                    child: Icon(
                      Icons.arrow_back_ios,
                      size: 20.sp,
                      color: ColorConstant.samantic,
                    ),
                  ),
                  SizedBox(width: 16.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Business information',
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w700,
                            color: ColorConstant.samantic,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          'Tell customers about your business',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: ColorConstant.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 8.h),
                  
                  // Title
                  Text(
                    'Where is your main business located?',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: ColorConstant.samantic,
                    ),
                  ),
                  SizedBox(height: 24.h),

                  // Address Search Field
                  GestureDetector(
                    onTap: () => controller.openAddressSearch(),
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                      decoration: BoxDecoration(
                        color: ColorConstant.greyCard,
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(
                          color: Colors.grey.shade300,
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.search,
                            size: 20.sp,
                            color: ColorConstant.darkGrey,
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Text(
                              'Search for your address...',
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: ColorConstant.darkGrey,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 16.h),

                  // Or divider
                  Row(
                    children: [
                      Expanded(
                        child: Divider(
                          color: Colors.grey.shade300,
                          thickness: 1,
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12.w),
                        child: Text(
                          'or enter manually',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: ColorConstant.darkGrey,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Divider(
                          color: Colors.grey.shade300,
                          thickness: 1,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20.h),

                  // Street address
                  Text(
                    'Street address *',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: ColorConstant.samantic,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  TextField(
                    controller: controller.streetAddressController,
                    decoration: InputDecoration(
                      hintText: '14 Marina Road',
                      hintStyle: TextStyle(
                        fontSize: 14.sp,
                        color: ColorConstant.darkGrey.withOpacity(0.5),
                      ),
                      filled: true,
                      fillColor: ColorConstant.greyCard,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 14.h,
                      ),
                    ),
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: ColorConstant.samantic,
                    ),
                  ),
                  SizedBox(height: 20.h),

                  // Apartment / Floor
                  Text(
                    'Apartment / Floor (optional)',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: ColorConstant.samantic,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  TextField(
                    controller: controller.apartmentController,
                    decoration: InputDecoration(
                      hintText: 'Floor 2, Suite 201',
                      hintStyle: TextStyle(
                        fontSize: 14.sp,
                        color: ColorConstant.darkGrey.withOpacity(0.5),
                      ),
                      filled: true,
                      fillColor: ColorConstant.greyCard,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 14.h,
                      ),
                    ),
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: ColorConstant.samantic,
                    ),
                  ),
                  SizedBox(height: 20.h),

                  // City and State Row
                  Row(
                    children: [
                      // City
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'City *',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                                color: ColorConstant.samantic,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            TextField(
                              controller: controller.cityController,
                              decoration: InputDecoration(
                                hintText: 'Lagos',
                                hintStyle: TextStyle(
                                  fontSize: 14.sp,
                                  color: ColorConstant.darkGrey.withOpacity(0.5),
                                ),
                                filled: true,
                                fillColor: ColorConstant.greyCard,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                  borderSide: BorderSide.none,
                                ),
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 16.w,
                                  vertical: 14.h,
                                ),
                              ),
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: ColorConstant.samantic,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 16.w),
                      // State
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'State *',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                                color: ColorConstant.samantic,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            TextField(
                              controller: controller.stateController,
                              decoration: InputDecoration(
                                hintText: 'Lagos State',
                                hintStyle: TextStyle(
                                  fontSize: 14.sp,
                                  color: ColorConstant.darkGrey.withOpacity(0.5),
                                ),
                                filled: true,
                                fillColor: ColorConstant.greyCard,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                  borderSide: BorderSide.none,
                                ),
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 16.w,
                                  vertical: 14.h,
                                ),
                              ),
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: ColorConstant.samantic,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20.h),

                  // Country
                  Text(
                    'Country',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: ColorConstant.samantic,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                    decoration: BoxDecoration(
                      color: ColorConstant.greyCard,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Nigeria',
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w500,
                            color: ColorConstant.samantic,
                          ),
                        ),
                        Icon(
                          Icons.check_circle,
                          size: 18.sp,
                          color: Colors.green,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 12.h),
                  
                  // Info text
                  Text(
                    'We currently operate in Nigeria',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: ColorConstant.darkGrey,
                    ),
                  ),
                  SizedBox(height: 24.h),

                  // Info banner with pin icon
                  Container(
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: ColorConstant.fadedPurpleAccent,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.location_on,
                          size: 18.sp,
                          color: Colors.red.shade400,
                        ),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: RichText(
                            text: TextSpan(
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: ColorConstant.samantic,
                                height: 1.4,
                              ),
                              children: [
                                TextSpan(
                                  text: 'After entering your address, you\'ll confirm the exact pin on a map.',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 80.h), // Space for button
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: EdgeInsets.all(20.w),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: Offset(0, -2),
              ),
            ],
          ),
          child: Obx(() {
            final isDisabled = controller.streetAddressController.text.trim().isEmpty ||
                              controller.cityController.text.trim().isEmpty ||
                              controller.stateController.text.trim().isEmpty ||
                              controller.isLoading.value;
            
            return GestureDetector(
              onTap: isDisabled ? null : () => controller.saveAddressAndMoveToMap(),
              child: Container(
                width: double.infinity,
                height: 56.h,
                decoration: BoxDecoration(
                  color: isDisabled
                      ? const Color(0xFF9FA0B0)
                      : ColorConstant.brandColor,
                  borderRadius: BorderRadius.circular(16.r),
                ),
                alignment: Alignment.center,
                child: controller.isLoading.value
                    ? SizedBox(
                        width: 24.w,
                        height: 24.w,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Text(
                        'Confirm on Map',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
