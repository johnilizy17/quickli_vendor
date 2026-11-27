import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../constants/color_constant.dart';
import '../controllers/business_documents_controller.dart';

class BusinessDocumentsUploadView extends GetView<BusinessDocumentsController> {
  const BusinessDocumentsUploadView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstant.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: EdgeInsets.all(20.w),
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
                          'Business documents',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: ColorConstant.samantic,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          'Upload required compliance documents',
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

            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 8.h),

                    // Company Type Selection
                    Text(
                      'Company registration status',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: ColorConstant.samantic,
                      ),
                    ),
                    SizedBox(height: 12.h),

                    Obx(
                      () => Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () =>
                                  controller.isRegisteredCompany.value = true,
                              child: Container(
                                padding: EdgeInsets.symmetric(vertical: 14.h),
                                decoration: BoxDecoration(
                                  color: controller.isRegisteredCompany.value
                                      ? ColorConstant.brandColor.withOpacity(
                                          0.1,
                                        )
                                      : ColorConstant.greyCard,
                                  borderRadius: BorderRadius.circular(12.r),
                                  border: Border.all(
                                    color: controller.isRegisteredCompany.value
                                        ? ColorConstant.brandColor
                                        : Colors.grey.shade300,
                                    width: controller.isRegisteredCompany.value
                                        ? 2
                                        : 1,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      controller.isRegisteredCompany.value
                                          ? Icons.check_circle
                                          : Icons.radio_button_unchecked,
                                      color:
                                          controller.isRegisteredCompany.value
                                          ? ColorConstant.brandColor
                                          : Colors.grey.shade400,
                                      size: 20.sp,
                                    ),
                                    SizedBox(width: 8.w),
                                    Text(
                                      'Registered',
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w600,
                                        color:
                                            controller.isRegisteredCompany.value
                                            ? ColorConstant.brandColor
                                            : ColorConstant.samantic,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: GestureDetector(
                              onTap: () =>
                                  controller.isRegisteredCompany.value = false,
                              child: Container(
                                padding: EdgeInsets.symmetric(vertical: 14.h),
                                decoration: BoxDecoration(
                                  color: !controller.isRegisteredCompany.value
                                      ? ColorConstant.brandColor.withOpacity(
                                          0.1,
                                        )
                                      : ColorConstant.greyCard,
                                  borderRadius: BorderRadius.circular(12.r),
                                  border: Border.all(
                                    color: !controller.isRegisteredCompany.value
                                        ? ColorConstant.brandColor
                                        : Colors.grey.shade300,
                                    width: !controller.isRegisteredCompany.value
                                        ? 2
                                        : 1,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      !controller.isRegisteredCompany.value
                                          ? Icons.check_circle
                                          : Icons.radio_button_unchecked,
                                      color:
                                          !controller.isRegisteredCompany.value
                                          ? ColorConstant.brandColor
                                          : Colors.grey.shade400,
                                      size: 20.sp,
                                    ),
                                    SizedBox(width: 8.w),
                                    Text(
                                      'Not Registered',
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w600,
                                        color:
                                            !controller
                                                .isRegisteredCompany
                                                .value
                                            ? ColorConstant.brandColor
                                            : ColorConstant.samantic,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 24.h),

                    // Section Title
                    Text(
                      'Regulatory business documents',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: ColorConstant.samantic,
                      ),
                    ),
                    SizedBox(height: 12.h),

                    // Info Box
                    Container(
                      padding: EdgeInsets.all(12.w),
                      decoration: BoxDecoration(
                        color: ColorConstant.yellowCard,
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              'Regulatory business documents can be skipped if it not readily available.',
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: ColorConstant.amber,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 24.h),

                    // CAC Certificate Upload (Only for Registered Companies)
                    Obx(() {
                      if (!controller.isRegisteredCompany.value) {
                        // If not registered, skip CAC section
                        return SizedBox.shrink();
                      }

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'CAC Certificate',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                              color: ColorConstant.samantic,
                            ),
                          ),
                          SizedBox(height: 12.h),

                          Obx(() {
                            // Show success if file selected OR URL loaded
                            final hasFile =
                                controller.cacCertificateFile.value != null;
                            final hasUrl =
                                controller.cacCertificatePath.value.isNotEmpty;

                            if (hasFile || hasUrl) {
                              return Column(
                                children: [
                                  // Success card
                                  Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.all(16.w),
                                    decoration: BoxDecoration(
                                      color: Colors.green.shade50,
                                      borderRadius: BorderRadius.circular(12.r),
                                      border: Border.all(
                                        color: Colors.green,
                                        width: 2,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.check_circle,
                                          color: Colors.green,
                                          size: 24.sp,
                                        ),
                                        SizedBox(width: 12.w),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'CAC Certificate',
                                                style: TextStyle(
                                                  fontSize: 15.sp,
                                                  fontWeight: FontWeight.w600,
                                                  color: ColorConstant.samantic,
                                                ),
                                              ),
                                              Text(
                                                'Uploaded successfully',
                                                style: TextStyle(
                                                  fontSize: 13.sp,
                                                  color: Colors.green.shade700,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        IconButton(
                                          onPressed: () {
                                            controller
                                                    .cacCertificateFile
                                                    .value =
                                                null;
                                            controller
                                                    .cacCertificatePath
                                                    .value =
                                                '';
                                          },
                                          icon: Icon(
                                            Icons.close,
                                            color: ColorConstant.deepGrey,
                                            size: 20.sp,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(height: 12.h),
                                  // File preview card - Full width
                                  Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.all(16.w),
                                    decoration: BoxDecoration(
                                      color: ColorConstant.greyCard,
                                      borderRadius: BorderRadius.circular(12.r),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.insert_drive_file,
                                          color: Colors.red,
                                          size: 32.sp,
                                        ),
                                        SizedBox(width: 12.w),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                controller
                                                    .cacCertificatePath
                                                    .value
                                                    .split('/')
                                                    .last,
                                                style: TextStyle(
                                                  fontSize: 13.sp,
                                                  fontWeight: FontWeight.w600,
                                                  color: ColorConstant.samantic,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              Text(
                                                hasFile
                                                    ? '${(controller.cacCertificateFile.value!.lengthSync() / (1024 * 1024)).toStringAsFixed(2)} MB · Uploaded just now'
                                                    : 'Uploaded',
                                                style: TextStyle(
                                                  fontSize: 11.sp,
                                                  color: ColorConstant.deepGrey,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        // Preview button
                                        GestureDetector(
                                          onTap: () => controller
                                              .previewCacCertificate(),
                                          child: Container(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 12.w,
                                              vertical: 6.h,
                                            ),
                                            decoration: BoxDecoration(
                                              color: ColorConstant.brandColor
                                                  .withOpacity(0.1),
                                              borderRadius:
                                                  BorderRadius.circular(8.r),
                                            ),
                                            child: Text(
                                              'Preview',
                                              style: TextStyle(
                                                fontSize: 12.sp,
                                                fontWeight: FontWeight.w600,
                                                color: ColorConstant.brandColor,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              );
                            }
                            return Column(
                              children: [
                                Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.all(40.w),
                                  decoration: BoxDecoration(
                                    color: ColorConstant.greyCard,
                                    border: Border.all(
                                      color: ColorConstant.greyLight,
                                      width: 1,
                                    ),
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                  child: Column(
                                    children: [
                                      Container(
                                        width: 64.w,
                                        height: 64.w,
                                        decoration: BoxDecoration(
                                          color: ColorConstant.white,
                                          border: Border.all(
                                            color: ColorConstant.greyLight,
                                            width: 1,
                                            style: BorderStyle.solid,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            16.r,
                                          ),
                                        ),
                                        child: Icon(
                                          Icons.add,
                                          size: 32.sp,
                                          color: ColorConstant.brandColor,
                                        ),
                                      ),
                                      SizedBox(height: 16.h),
                                      Text(
                                        'CAC Certificate',
                                        style: TextStyle(
                                          fontSize: 15.sp,
                                          fontWeight: FontWeight.w600,
                                          color: ColorConstant.samantic,
                                        ),
                                      ),
                                      SizedBox(height: 8.h),
                                      Text(
                                        'PDF, JPG or PNG · Max 15 MB',
                                        style: TextStyle(
                                          fontSize: 12.sp,
                                          color: ColorConstant.deepGrey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(height: 20.h),
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: () => controller
                                            .takeCacCertificatePhoto(),
                                        label: Text(
                                          '📷 Take Photo',
                                          style: TextStyle(
                                            color: ColorConstant.samantic,
                                            fontSize: 13.sp,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        style: OutlinedButton.styleFrom(
                                          padding: EdgeInsets.symmetric(
                                            vertical: 14.h,
                                          ),
                                          side: BorderSide(
                                            color: Colors.grey.shade300,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              12.r,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: () => controller
                                            .pickCacCertificateFromGallery(),
                                        label: Text(
                                          '📁 Upload File',
                                          style: TextStyle(
                                            color: ColorConstant.samantic,
                                            fontSize: 13.sp,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        style: OutlinedButton.styleFrom(
                                          padding: EdgeInsets.symmetric(
                                            vertical: 14.h,
                                          ),
                                          side: BorderSide(
                                            color: Colors.grey.shade300,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              12.r,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            );
                          }),
                        ],
                      );
                    }),
                    SizedBox(height: 24.h),

                    // RC/BN Number (Only for Registered Companies)
                    Obx(() {
                      if (!controller.isRegisteredCompany.value) {
                        // If not registered, skip RC/BN section
                        return SizedBox.shrink();
                      }

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'RC/BN Number',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                              color: ColorConstant.samantic,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Obx(
                            () => Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                TextField(
                                  controller: controller.cacNumberController,
                                  inputFormatters: controller
                                      .getCacNumberFormatters(),
                                  textCapitalization:
                                      TextCapitalization.characters,
                                  decoration: InputDecoration(
                                    hintText: 'e.g., RC123456 or BN123456',
                                    hintStyle: TextStyle(
                                      fontSize: 14.sp,
                                      color: ColorConstant.lighengrey,
                                    ),
                                    filled: true,
                                    fillColor: ColorConstant.greyCard,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12.r),
                                      borderSide: BorderSide.none,
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12.r),
                                      borderSide:
                                          controller
                                              .cacNumberError
                                              .value
                                              .isNotEmpty
                                          ? BorderSide(
                                              color: Colors.red,
                                              width: 1,
                                            )
                                          : BorderSide.none,
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12.r),
                                      borderSide: BorderSide(
                                        color:
                                            controller
                                                .cacNumberError
                                                .value
                                                .isNotEmpty
                                            ? Colors.red
                                            : ColorConstant.brandColor,
                                        width: 1,
                                      ),
                                    ),
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 16.w,
                                      vertical: 16.h,
                                    ),
                                    suffixIcon:
                                        controller
                                            .cacNumberController
                                            .text
                                            .isNotEmpty
                                        ? Icon(
                                            controller
                                                    .cacNumberError
                                                    .value
                                                    .isEmpty
                                                ? Icons.check_circle
                                                : Icons.error_outline,
                                            color:
                                                controller
                                                    .cacNumberError
                                                    .value
                                                    .isEmpty
                                                ? Colors.green
                                                : Colors.red,
                                            size: 20.sp,
                                          )
                                        : null,
                                  ),
                                ),
                                if (controller
                                    .cacNumberError
                                    .value
                                    .isNotEmpty) ...[
                                  SizedBox(height: 6.h),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.error_outline,
                                        size: 14.sp,
                                        color: Colors.red,
                                      ),
                                      SizedBox(width: 4.w),
                                      Expanded(
                                        child: Text(
                                          controller.cacNumberError.value,
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            color: Colors.red,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ] else if (controller.cacNumberController.text
                                    .trim()
                                    .isEmpty) ...[
                                  SizedBox(height: 6.h),
                                  Text(
                                    'Format: RC or BN followed by 6-7 digits',
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      color: ColorConstant.deepGrey,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      );
                    }),
                    SizedBox(height: 24.h),

                    // TIN Section (For all companies)
                    Text(
                      'Tax Identification Number (TIN)',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: ColorConstant.samantic,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    TextField(
                      controller: controller.tinController,
                      decoration: InputDecoration(
                        hintText: 'Enter your TIN',
                        hintStyle: TextStyle(
                          fontSize: 14.sp,
                          color: ColorConstant.lighengrey,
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
                    SizedBox(height: 8.h),
                    Text(
                      'FIRS-issued TIN certificate or document',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: ColorConstant.deepGrey,
                      ),
                    ),

                    SizedBox(height: 80.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      // Submit Button
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: EdgeInsets.all(20.w),
          child: Obx(
            () => ElevatedButton(
              onPressed: controller.isUploading.value
                  ? null
                  : () => controller.submitBusinessDocuments(),
              style: ElevatedButton.styleFrom(
                backgroundColor: ColorConstant.brandColor,
                minimumSize: Size(double.infinity, 56.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.r),
                ),
                disabledBackgroundColor: Colors.grey.shade300,
              ),
              child: controller.isUploading.value
                  ? SizedBox(
                      width: 24.w,
                      height: 24.w,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      'Save Document',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: ColorConstant.white,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
