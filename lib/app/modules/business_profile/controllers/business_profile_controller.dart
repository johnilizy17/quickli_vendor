import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../../services/registration_api_service.dart';

class BusinessProfileController extends GetxController {
  final _apiService = RegistrationApiService();
  final _imagePicker = ImagePicker();

  final businessNameController = TextEditingController();
  final descriptionController = TextEditingController();
  final contactPhoneController = TextEditingController();
  final supportEmailController = TextEditingController();

  final isLoading = false.obs;
  final isUploadingLogo = false.obs;
  final isUploadingCover = false.obs;
  final businessId = ''.obs;
  final businessName = ''.obs;
  final description = ''.obs;
  final contactPhone = ''.obs;
  final supportEmail = ''.obs;
  final businessCategory = ''.obs;
  final logoUrl = ''.obs;
  final coverImageUrl = ''.obs;
  final location = 'Lagos, Nigeria'.obs;

  @override
  void onInit() {
    super.onInit();
    loadBusinessProfile();
  }

  @override
  void onClose() {
    businessNameController.dispose();
    descriptionController.dispose();
    contactPhoneController.dispose();
    supportEmailController.dispose();
    super.onClose();
  }

  Future<void> loadBusinessProfile() async {
    try {
      isLoading.value = true;
      final response = await _apiService.getVendorBusiness();
      
      if (response != null) {
        final business = response['data'] ?? response;
        businessId.value = business['_id'] ?? '';
        businessName.value = business['name'] ?? '';
        description.value = business['description'] ?? '';
        contactPhone.value = business['phone'] ?? '';
        supportEmail.value = business['email'] ?? '';
        businessCategory.value = business['category'] ?? 'Restaurant';
        logoUrl.value = business['logo'] ?? '';
        coverImageUrl.value = business['coverImage'] ?? '';

        // Set text controllers
        businessNameController.text = businessName.value;
        descriptionController.text = description.value;
        contactPhoneController.text = contactPhone.value;
        supportEmailController.text = supportEmail.value;
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load business profile',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade50,
        colorText: Colors.red.shade900,
        icon: Icon(Icons.error_outline, color: Colors.red.shade900),
        margin: EdgeInsets.all(16),
        borderRadius: 12,
      );
      print('Error loading business profile: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> saveChanges() async {
    try {
      isLoading.value = true;

      if (businessId.value.isEmpty) {
        Get.snackbar(
          'Error',
          'Business ID not found',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade50,
          colorText: Colors.red.shade900,
          icon: Icon(Icons.error_outline, color: Colors.red.shade900),
          margin: EdgeInsets.all(16),
          borderRadius: 12,
        );
        return;
      }

      final response = await _apiService.updateBusinessDetails(
        businessId.value,
        {
          'name': businessNameController.text,
          'description': descriptionController.text,
          'phone': contactPhoneController.text,
          'email': supportEmailController.text,
        },
        showErrorSnackbar: false, // We handle our own errors
      );

      print('[BusinessProfile] Save response: $response');

      if (response != null && (response['status'] == true || response['data'] != null)) {
        // Update local values
        businessName.value = businessNameController.text;
        description.value = descriptionController.text;
        contactPhone.value = contactPhoneController.text;
        supportEmail.value = supportEmailController.text;

        Get.snackbar(
          'Success',
          'Business profile updated successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade50,
          colorText: Colors.green.shade900,
          icon: Icon(Icons.check_circle_outline, color: Colors.green.shade900),
          margin: EdgeInsets.all(16),
          borderRadius: 12,
          duration: Duration(seconds: 3),
        );
        
        // Wait a bit for user to see the notification
        await Future.delayed(Duration(milliseconds: 500));
        
        Get.back();
        await loadBusinessProfile();
      } else {
        // API returned but with error status
        final message = response?['message'] ?? 'Failed to update business profile';
        Get.snackbar(
          'Error',
          message,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade50,
          colorText: Colors.red.shade900,
          icon: Icon(Icons.error_outline, color: Colors.red.shade900),
          margin: EdgeInsets.all(16),
          borderRadius: 12,
        );
      }
    } catch (e) {
      print('[BusinessProfile] Error updating: $e');
      Get.snackbar(
        'Error',
        'Failed to update business profile. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade50,
        colorText: Colors.red.shade900,
        icon: Icon(Icons.error_outline, color: Colors.red.shade900),
        margin: EdgeInsets.all(16),
        borderRadius: 12,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void goToEditProfile() {
    Get.toNamed('/business-profile/edit');
  }

  void goToBadgeDetails() {
    Get.snackbar('Badge Details', 'Coming soon',
        snackPosition: SnackPosition.BOTTOM);
  }

  void goToOperatingHours() {
    Get.toNamed('/business-profile/operating-hours');
  }

  void goToDeliveryPickup() {
    Get.toNamed('/business-profile/delivery-pickup');
  }

  void goToBusinessLogo() {
    Get.toNamed('/business-profile/logo');
  }

  void goToCoverImage() {
    Get.toNamed('/business-profile/cover');
  }

  Future<void> uploadLogo() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image == null) return;

      isUploadingLogo.value = true;

      // Upload image to server
      final uploadedUrl = await _apiService.uploadFile(
        File(image.path),
        folder: 'business/logos',
      );

      if (uploadedUrl != null && businessId.value.isNotEmpty) {
        // Update business with new logo
        final response = await _apiService.updateBusinessDetails(
          businessId.value,
          {'logo': uploadedUrl},
          showErrorSnackbar: false,
        );

        if (response != null && (response['status'] == true || response['data'] != null)) {
          logoUrl.value = uploadedUrl;
          Get.snackbar(
            'Success',
            'Logo updated successfully',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green.shade50,
            colorText: Colors.green.shade900,
            icon: Icon(Icons.check_circle_outline, color: Colors.green.shade900),
            margin: EdgeInsets.all(16),
            borderRadius: 12,
            duration: Duration(seconds: 2),
          );
        } else {
          throw Exception('Failed to update logo');
        }
      } else {
        throw Exception('Failed to upload logo');
      }
    } catch (e) {
      print('[BusinessProfile] Logo upload error: $e');
      Get.snackbar(
        'Error',
        'Failed to upload logo. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade50,
        colorText: Colors.red.shade900,
        icon: Icon(Icons.error_outline, color: Colors.red.shade900),
        margin: EdgeInsets.all(16),
        borderRadius: 12,
      );
    } finally {
      isUploadingLogo.value = false;
    }
  }

  Future<void> removeLogo() async {
    try {
      if (businessId.value.isEmpty) return;

      isUploadingLogo.value = true;

      final response = await _apiService.updateBusinessDetails(
        businessId.value,
        {'logo': ''},
        showErrorSnackbar: false,
      );

      if (response != null && (response['status'] == true || response['data'] != null)) {
        logoUrl.value = '';
        Get.snackbar(
          'Success',
          'Logo removed successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade50,
          colorText: Colors.green.shade900,
          icon: Icon(Icons.check_circle_outline, color: Colors.green.shade900),
          margin: EdgeInsets.all(16),
          borderRadius: 12,
          duration: Duration(seconds: 2),
        );
      } else {
        throw Exception('Failed to remove logo');
      }
    } catch (e) {
      print('[BusinessProfile] Logo removal error: $e');
      Get.snackbar(
        'Error',
        'Failed to remove logo. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade50,
        colorText: Colors.red.shade900,
        icon: Icon(Icons.error_outline, color: Colors.red.shade900),
        margin: EdgeInsets.all(16),
        borderRadius: 12,
      );
    } finally {
      isUploadingLogo.value = false;
    }
  }

  Future<void> uploadCover() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image == null) return;

      isUploadingCover.value = true;

      // Upload image to server
      final uploadedUrl = await _apiService.uploadFile(
        File(image.path),
        folder: 'business/covers',
      );

      if (uploadedUrl != null && businessId.value.isNotEmpty) {
        // Update business with new cover image
        final response = await _apiService.updateBusinessDetails(
          businessId.value,
          {'coverImage': uploadedUrl},
          showErrorSnackbar: false,
        );

        if (response != null && (response['status'] == true || response['data'] != null)) {
          coverImageUrl.value = uploadedUrl;
          Get.snackbar(
            'Success',
            'Cover image updated successfully',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green.shade50,
            colorText: Colors.green.shade900,
            icon: Icon(Icons.check_circle_outline, color: Colors.green.shade900),
            margin: EdgeInsets.all(16),
            borderRadius: 12,
            duration: Duration(seconds: 2),
          );
        } else {
          throw Exception('Failed to update cover image');
        }
      } else {
        throw Exception('Failed to upload cover image');
      }
    } catch (e) {
      print('[BusinessProfile] Cover upload error: $e');
      Get.snackbar(
        'Error',
        'Failed to upload cover image. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade50,
        colorText: Colors.red.shade900,
        icon: Icon(Icons.error_outline, color: Colors.red.shade900),
        margin: EdgeInsets.all(16),
        borderRadius: 12,
      );
    } finally {
      isUploadingCover.value = false;
    }
  }

  Future<void> removeCover() async {
    try {
      if (businessId.value.isEmpty) return;

      isUploadingCover.value = true;

      final response = await _apiService.updateBusinessDetails(
        businessId.value,
        {'coverImage': ''},
        showErrorSnackbar: false,
      );

      if (response != null && (response['status'] == true || response['data'] != null)) {
        coverImageUrl.value = '';
        Get.snackbar(
          'Success',
          'Cover image removed successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade50,
          colorText: Colors.green.shade900,
          icon: Icon(Icons.check_circle_outline, color: Colors.green.shade900),
          margin: EdgeInsets.all(16),
          borderRadius: 12,
          duration: Duration(seconds: 2),
        );
      } else {
        throw Exception('Failed to remove cover image');
      }
    } catch (e) {
      print('[BusinessProfile] Cover removal error: $e');
      Get.snackbar(
        'Error',
        'Failed to remove cover image. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade50,
        colorText: Colors.red.shade900,
        icon: Icon(Icons.error_outline, color: Colors.red.shade900),
        margin: EdgeInsets.all(16),
        borderRadius: 12,
      );
    } finally {
      isUploadingCover.value = false;
    }
  }
}
