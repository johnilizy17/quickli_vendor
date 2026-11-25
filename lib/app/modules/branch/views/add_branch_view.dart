import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../constants/color_constant.dart';
import '../controllers/add_branch_controller.dart';

class AddBranchView extends GetView<AddBranchController> {
  const AddBranchView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: ColorConstant.samantic),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Add New Outlet',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: ColorConstant.samantic,
          ),
        ),
      ),
      body: Form(
        key: controller.formKey,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Text(
                'Outlet Information',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: ColorConstant.samantic,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'Add a new branch location for your business',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: ColorConstant.grey,
                ),
              ),
              SizedBox(height: 24.h),

              // Branch Name
              Text(
                'Branch Name',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: ColorConstant.black,
                ),
              ),
              SizedBox(height: 8.h),
              TextFormField(
                controller: controller.branchNameController,
                validator: controller.validateBranchName,
                decoration: InputDecoration(
                  hintText: 'e.g., Lekki Branch',
                  hintStyle: TextStyle(
                    color: ColorConstant.grey,
                    fontSize: 14.sp,
                  ),
                  filled: true,
                  fillColor: ColorConstant.greyCard,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 16.h,
                  ),
                ),
              ),
              SizedBox(height: 20.h),

              // Address
              Text(
                'Address',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: ColorConstant.black,
                ),
              ),
              SizedBox(height: 8.h),
              TextFormField(
                controller: controller.addressController,
                validator: controller.validateAddress,
                maxLines: 2,
                decoration: InputDecoration(
                  hintText: 'Enter branch address',
                  hintStyle: TextStyle(
                    color: ColorConstant.grey,
                    fontSize: 14.sp,
                  ),
                  filled: true,
                  fillColor: ColorConstant.greyCard,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 16.h,
                  ),
                ),
              ),
              SizedBox(height: 16.h),

              // Location Picker
              Obx(() => GestureDetector(
                onTap: controller.selectLocation,
                child: Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: ColorConstant.greyCard,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: controller.selectedLocation.value != null
                          ? ColorConstant.brandColor
                          : ColorConstant.borderColor,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.location_on,
                        color: controller.selectedLocation.value != null
                            ? ColorConstant.brandColor
                            : ColorConstant.grey,
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Text(
                          controller.selectedLocation.value != null
                              ? (controller.addressController.text.trim().isNotEmpty
                                  ? controller.addressController.text.trim()
                                  : 'Lat: ${controller.latitude.value!.toStringAsFixed(4)}, Lng: ${controller.longitude.value!.toStringAsFixed(4)}')
                              : 'Select location on map',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: controller.selectedLocation.value != null
                                ? ColorConstant.black
                                : ColorConstant.grey,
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
              )),
              Obx(() => controller.locationError.value.isNotEmpty
                  ? Padding(
                      padding: EdgeInsets.only(top: 8.h),
                      child: Text(
                        controller.locationError.value,
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: Colors.red,
                        ),
                      ),
                    )
                  : const SizedBox.shrink()),
              SizedBox(height: 20.h),

              // Phone Number
              Text(
                'Phone Number',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: ColorConstant.black,
                ),
              ),
              SizedBox(height: 8.h),
              TextFormField(
                controller: controller.phoneController,
                validator: controller.validatePhone,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  hintText: 'e.g., 08012345678',
                  hintStyle: TextStyle(
                    color: ColorConstant.grey,
                    fontSize: 14.sp,
                  ),
                  filled: true,
                  fillColor: ColorConstant.greyCard,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 16.h,
                  ),
                ),
              ),
              SizedBox(height: 20.h),

              // Email (Optional)
              Text(
                'Email (Optional)',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: ColorConstant.black,
                ),
              ),
              SizedBox(height: 8.h),
              TextFormField(
                controller: controller.emailController,
                validator: controller.validateEmail,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  hintText: 'e.g., lekki@business.com',
                  hintStyle: TextStyle(
                    color: ColorConstant.grey,
                    fontSize: 14.sp,
                  ),
                  filled: true,
                  fillColor: ColorConstant.greyCard,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 16.h,
                  ),
                ),
              ),
              SizedBox(height: 32.h),

              // Save Button
              Obx(() => SizedBox(
                width: double.infinity,
                height: 52.h,
                child: ElevatedButton(
                  onPressed: controller.isLoading.value ? null : controller.saveBranch,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColorConstant.brandColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    elevation: 0,
                    disabledBackgroundColor: ColorConstant.brandColor.withOpacity(0.5),
                  ),
                  child: controller.isLoading.value
                      ? SizedBox(
                          width: 20.w,
                          height: 20.w,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Text(
                          'Add Outlet',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                ),
              )),
            ],
          ),
        ),
      ),
    );
  }
}
