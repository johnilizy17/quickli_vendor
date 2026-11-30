import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../constants/color_constant.dart';
import '../controllers/owner_verification_controller.dart';
import 'id_type_selection_view.dart';

/// First step of owner verification - collects personal information
class OwnerVerificationView extends GetView<OwnerVerificationController> {
  const OwnerVerificationView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, size: 20.sp, color: ColorConstant.samantic),
          onPressed: () => Get.back(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Owner information',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: ColorConstant.samantic,
              ),
            ),
            Text(
              'Your personal details as the business owner',
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w400,
                color: ColorConstant.grey,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 24.h),

                  // Section Title
                  Text(
                    'Tell us about your business?',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w700,
                      color: ColorConstant.samantic,
                    ),
                  ),
                  SizedBox(height: 16.h),

                  // Info Banner
                  Container(
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: ColorConstant.yellowCard,
                      borderRadius: BorderRadius.circular(8.r),
                      border:Border.all(
          color: ColorConstant.lightAmber, width: 1),
                    ),
                    child: Text(
                      'Your personal information is encrypted and only used for identity verification. It is never shared with customers.',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: ColorConstant.amber,
                        height: 1.4,
                      ),
                    ),
                  ),
                  SizedBox(height: 24.h),

                  // Full Legal Name
                  _buildLabel('Full legal name', isRequired: true),
                  SizedBox(height: 8.h),
                  _buildTextField(
                    controller: controller.fullNameController,
                    hint: 'Lena Okonkwo',
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    'Must match your government-issued ID exactly',
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: ColorConstant.grey,
                    ),
                  ),
                  SizedBox(height: 20.h),

                  // Date of Birth
                  _buildLabel('Date of birth', isRequired: true),
                  SizedBox(height: 8.h),
                  GestureDetector(
                    onTap: () => _selectDateOfBirth(context),
                    child: AbsorbPointer(
                      child: _buildTextField(
                        controller: controller.dobController,
                        hint: 'DD/MM/YYYY',
                        readOnly: true,
                        suffixIcon: Icons.calendar_today,
                      ),
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    'Must be 18 years or older',
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: ColorConstant.grey,
                    ),
                  ),
                  SizedBox(height: 20.h),

                  // Gender
                  _buildLabel('Gender', isRequired: true),
                  SizedBox(height: 8.h),
                  Obx(() => Row(
                    children: [
                      Expanded(
                        child: _GenderButton(
                          label: 'Male',
                          isSelected: controller.gender.value == 'Male',
                          onTap: () => controller.gender.value = 'Male',
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: _GenderButton(
                          label: 'Female',
                          isSelected: controller.gender.value == 'Female',
                          onTap: () => controller.gender.value = 'Female',
                        ),
                      ),
                    ],
                  )),
                  SizedBox(height: 20.h),

                  // Nationality
                  _buildLabel('Nationality', isRequired: true),
                  SizedBox(height: 8.h),
                  _buildTextField(
                    controller: controller.nationalityController,
                    hint: 'Nigerian',
                  ),
                  SizedBox(height: 20.h),

                  // Home Address
                  _buildLabel('Home address'),
                  SizedBox(height: 8.h),
                  _buildTextField(
                    controller: controller.homeAddressController,
                    hint: 'Your personal home address',
                    maxLines: 2,
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    'Different from your business address',
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: ColorConstant.grey,
                    ),
                  ),
                  SizedBox(height: 40.h),
                ],
              ),
            ),
          ),

          // Continue Button
          SafeArea(
            child: Padding(
              padding: EdgeInsets.all(20.w),
              child: SizedBox(
                width: double.infinity,
                height: 50.h,
                child: Obx(() => ElevatedButton(
                  onPressed: controller.isLoading.value ? null : _handleContinue,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColorConstant.brandColor,
                    disabledBackgroundColor: ColorConstant.brandColor.withOpacity(0.6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    elevation: 0,
                  ),
                  child: controller.isLoading.value
                      ? SizedBox(
                          width: 20.w,
                          height: 20.w,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          'Continue',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                )),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text, {bool isRequired = false}) {
    return RichText(
      text: TextSpan(
        style: TextStyle(
          fontSize: 12.sp,
          fontWeight: FontWeight.w600,
          color: ColorConstant.darkColor,
        ),
        children: [
          TextSpan(text: text),
          if (isRequired)
            TextSpan(
              text: ' *',
              style: TextStyle(color: Colors.red),
            ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    bool readOnly = false,
    IconData? suffixIcon,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      readOnly: readOnly,
      maxLines: maxLines,
      style: TextStyle(
        fontSize: 14.sp,
        color: ColorConstant.samantic,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          fontSize: 14.sp,
          color: ColorConstant.grey.withOpacity(0.5),
          fontWeight: FontWeight.w400,
        ),
        suffixIcon: suffixIcon != null
            ? Icon(suffixIcon, color: ColorConstant.grey, size: 20.sp)
            : null,
        filled: true,
        fillColor: Colors.white,
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: ColorConstant.borderColor, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: ColorConstant.borderColor, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: ColorConstant.brandColor, width: 1.5),
        ),
      ),
    );
  }

  Future<void> _selectDateOfBirth(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1940),
      lastDate: DateTime.now().subtract(Duration(days: 365 * 18)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: ColorConstant.brandColor,
              onPrimary: Colors.white,
              onSurface: ColorConstant.samantic,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      controller.selectedDob = picked;
      controller.dobController.text = DateFormat('dd/MM/yyyy').format(picked);
    }
  }

  void _handleContinue() {
    // Validate required fields
    if (controller.fullNameController.text.trim().isEmpty) {
      Get.snackbar(
        'Required Field',
        'Please enter your full legal name',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade50,
        colorText: Colors.red.shade900,
        icon: Icon(Icons.error_outline, color: Colors.red.shade900),
        margin: EdgeInsets.all(16),
        borderRadius: 12,
      );
      return;
    }

    if (controller.dobController.text.trim().isEmpty) {
      Get.snackbar(
        'Required Field',
        'Please select your date of birth',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade50,
        colorText: Colors.red.shade900,
        icon: Icon(Icons.error_outline, color: Colors.red.shade900),
        margin: EdgeInsets.all(16),
        borderRadius: 12,
      );
      return;
    }

    if (controller.gender.value.isEmpty) {
      Get.snackbar(
        'Required Field',
        'Please select your gender',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade50,
        colorText: Colors.red.shade900,
        icon: Icon(Icons.error_outline, color: Colors.red.shade900),
        margin: EdgeInsets.all(16),
        borderRadius: 12,
      );
      return;
    }

    if (controller.nationalityController.text.trim().isEmpty) {
      Get.snackbar(
        'Required Field',
        'Please enter your nationality',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade50,
        colorText: Colors.red.shade900,
        icon: Icon(Icons.error_outline, color: Colors.red.shade900),
        margin: EdgeInsets.all(16),
        borderRadius: 12,
      );
      return;
    }

    // Navigate to ID type selection
    Get.to(() => const IdTypeSelectionView());
  }
}

class _GenderButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _GenderButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 14.h),
        decoration: BoxDecoration(
          color:  Colors.white,
          border: Border.all(
            color: isSelected ? ColorConstant.gradientStart : ColorConstant.borderColor,
            width: 1,
          ),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: isSelected ? ColorConstant.brandColor : ColorConstant.samantic,
            ),
          ),
        ),
      ),
    );
  }
}
