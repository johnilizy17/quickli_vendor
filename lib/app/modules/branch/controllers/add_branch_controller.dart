import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../constants/color_constant.dart';
import '../../../models/vendor_user.dart';
import '../../../routes/app_pages.dart';
import '../../../services/api_service.dart';
import '../../../store/outlets_store.dart';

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
  final city = ''.obs;
  final locationError = ''.obs;

  String get businessId => VendorUser.businessId.value;

  @override
  void onClose() {
    branchNameController.dispose();
    addressController.dispose();
    phoneController.dispose();
    emailController.dispose();
    super.onClose();
  }

  Future<void> selectLocation() async {
    final result = await Get.toNamed(Routes.SELECT_LOCATION, arguments: {
      if (latitude.value != null) 'lat': latitude.value,
      if (longitude.value != null) 'lng': longitude.value,
      if (addressController.text.trim().isNotEmpty)
        'address': addressController.text.trim(),
      if (city.value.isNotEmpty) 'city': city.value,
    });

    if (result is! Map) return;

    final lat = (result['lat'] as num?)?.toDouble();
    final lng = (result['lng'] as num?)?.toDouble();
    if (lat == null || lng == null) return;

    selectedLocation.value = LatLng(lat, lng);
    latitude.value = lat;
    longitude.value = lng;
    locationError.value = '';

    final resolvedAddress = result['address']?.toString().trim();
    if (resolvedAddress != null &&
        resolvedAddress.isNotEmpty &&
        addressController.text.trim().isEmpty) {
      addressController.text = resolvedAddress;
    }

    final resolvedCity = result['city']?.toString().trim();
    if (resolvedCity != null && resolvedCity.isNotEmpty) {
      city.value = resolvedCity;
    }
  }

  Future<void> saveBranch() async {
    if (!formKey.currentState!.validate()) {
      return;
    }

    if (latitude.value == null || longitude.value == null) {
      locationError.value = 'Please select a location for the branch';
      Get.snackbar(
        'Location Required',
        locationError.value,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return;
    }

    try {
      isLoading.value = true;

      final address = addressController.text.trim();
      final response = await _apiService.post(
        '/business/$businessId/outlets',
        data: {
          'name': branchNameController.text.trim(),
          'address': address,
          'phone': phoneController.text.trim(),
          if (emailController.text.trim().isNotEmpty)
            'email': emailController.text.trim(),
          'location': {
            'lat': latitude.value,
            'lng': longitude.value,
            'address': address,
            'city': city.value.isNotEmpty ? city.value : 'Lagos',
            'country': 'Nigeria',
          },
        },
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        await OutletsStore.to.refreshOutlets();
        Get.snackbar(
          'Success',
          'Branch added successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: ColorConstant.gradientStart,
          colorText: Colors.white,
        );
        Get.back(result: true);
      } else {
        throw Exception(_responseMessage(response.data));
      }
    } on DioException catch (e) {
      Get.snackbar(
        'Error',
        _responseMessage(e.response?.data),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } catch (e) {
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

  String _responseMessage(dynamic data) {
    if (data is Map) {
      final message = data['message'] ?? data['error'];
      if (message is String && message.isNotEmpty) return message;
    }
    return 'Failed to add branch. Please try again.';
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
