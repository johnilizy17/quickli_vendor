import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../constants/color_constant.dart';
import '../../../models/vendor_user.dart';
import '../../../services/api_service.dart';
import '../../../routes/app_pages.dart';

class AddBranchController extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();

  final formKey = GlobalKey<FormState>();
  final isLoading = false.obs;

  // Form fields
  final branchNameController = TextEditingController();
  final addressController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  
  // Location
  final selectedLocation = Rxn<LatLng>();
  final latitude = RxnDouble();
  final longitude = RxnDouble();

  String get businessId => VendorUser.businessId.value;

  @override
  void onClose() {
    branchNameController.dispose();
    addressController.dispose();
    phoneController.dispose();
    emailController.dispose();
    super.onClose();
  }

  void selectLocation() {
    // Navigate to map picker or location selection
    Get.toNamed('/select-location')?.then((result) {
      if (result != null && result is Map) {
        selectedLocation.value = LatLng(result['lat'], result['lng']);
        latitude.value = result['lat'];
        longitude.value = result['lng'];
        addressController.text = result['address'] ?? '';
      }
    });
  }

  Future<void> saveBranch() async {
    if (!formKey.currentState!.validate()) {
      return;
    }

    if (latitude.value == null || longitude.value == null) {
      Get.snackbar(
        'Location Required',
        'Please select a location for the branch',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return;
    }

    try {
      isLoading.value = true;

      final response = await _apiService.post(
        '/business/$businessId/outlets',
        data: {
          'name': branchNameController.text.trim(),
          'address': addressController.text.trim(),
          'phone': phoneController.text.trim(),
          'email': emailController.text.trim(),
          'location': {
            'type': 'Point',
            'coordinates': [longitude.value, latitude.value],
          },
        },
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        Get.snackbar(
          'Success',
          'Branch added successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: ColorConstant.gradientStart,
          colorText: Colors.white,
        );
        
        // Go back to branch list or outlet selection
        Get.back(result: true);
      } else {
        throw Exception('Failed to add branch');
      }
    } catch (e) {
      print('Error adding branch: $e');
      Get.snackbar(
        'Error',
        'Failed to add branch. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  String? validateBranchName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Branch name is required';
    }
    if (value.trim().length < 3) {
      return 'Branch name must be at least 3 characters';
    }
    return null;
  }

  String? validateAddress(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Address is required';
    }
    return null;
  }

  String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Phone number is required';
    }
    if (value.trim().length < 10) {
      return 'Please enter a valid phone number';
    }
    return null;
  }

  String? validateEmail(String? value) {
    if (value != null && value.trim().isNotEmpty) {
      final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
      if (!emailRegex.hasMatch(value.trim())) {
        return 'Please enter a valid email';
      }
    }
    return null;
  }
}
