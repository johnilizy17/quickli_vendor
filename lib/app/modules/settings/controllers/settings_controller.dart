import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:quickli_vendor/app/constants/color_constant.dart';

class SettingsController extends GetxController {
  final storeName = TextEditingController();
  final storePhone = TextEditingController();
  final storeEmail = TextEditingController();
  final storeAddress = TextEditingController();
  final isLoading = false.obs;
  final notificationsOn = true.obs;

  // TODO: fetch outlet info, updateOutlet, updateOpeningHours

  void navigateToChangePassword() {
    Get.toNamed('/change-password');
  }

  void navigateToActivityLog() {
    Get.toNamed('/activity-log');
  }

  void navigateToLegalPolicies() {
    Get.toNamed('/policy');
  }

  void showDeleteAccountDialog() {
    Get.dialog(
      Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              Text(
                'Delete account',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: ColorConstant.samantic,
                ),
              ),
              SizedBox(height: 16),

              // Message
              Text(
                'Are you sure you want to delete your account?\nThis action is not reversible.',
                style: TextStyle(
                  fontSize: 14,
                  color: ColorConstant.deepGrey,
                  height: 1.5,
                ),
              ),
              SizedBox(height: 24),

              // Buttons
              Row(
                children: [
                  // Cancel button
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        side: BorderSide(
                          color: ColorConstant.whiteCard,
                          width: 1,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        backgroundColor: Colors.white,
                      ),
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: ColorConstant.samantic,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12),

                  // Delete button
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Get.back();
                        _deleteAccount();
                      },
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        backgroundColor: ColorConstant.gradientStart, // Red-500
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        'Delete',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: true,
    );
  }

  Future<void> _deleteAccount() async {
    // TODO: Implement account deletion
    Get.snackbar(
      'Account Deletion',
      'Account deletion is currently unavailable. Please contact support.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red.shade50,
      colorText: Colors.red.shade900,
      icon: Icon(Icons.error_outline, color: Colors.red.shade900),
      margin: EdgeInsets.all(16),
      borderRadius: 12,
    );
  }

  @override
  void onClose() {
    storeName.dispose();
    storePhone.dispose();
    storeEmail.dispose();
    storeAddress.dispose();
    super.onClose();
  }
}
