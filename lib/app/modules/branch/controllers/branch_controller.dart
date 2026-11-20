import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../constants/color_constant.dart';
import '../../../models/vendor_user.dart';
import '../../../routes/app_pages.dart';
import '../../../services/api_service.dart';
import '../../../store/outlets_store.dart';

class BranchController extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();
  final OutletsStore _outletsStore = Get.find<OutletsStore>();

  final isLoading = false.obs;
  final branches = <Map<String, dynamic>>[].obs;

  String get businessId => VendorUser.businessId.value;

  @override
  void onInit() {
    super.onInit();
    loadBranches();
  }

  Future<void> loadBranches() async {
    try {
      isLoading.value = true;

      final response = await _apiService.get(
        '/business/$businessId/outlets',
      );

      if (response.statusCode == 200 && response.data != null) {
        final responseData = response.data;

        if (responseData['status'] == 'success' && responseData['data'] != null) {
          final List<dynamic> data = responseData['data'];
          branches.value = data.map((branch) {
            return {
              'id': branch['_id'],
              'name': branch['name'],
              'address': branch['address'] ?? '',
              'phone': branch['phone'] ?? '',
              'isOpen': branch['isOpen'] ?? false,
              'isPaused': branch['isPaused'] ?? false,
              'activeOrders': branch['activeOrders'] ?? 0,
              'todayRevenue': branch['todayRevenue'] ?? 0.0,
              'avgPrepTime': branch['avgPrepTime'] ?? 0,
              'staffCount': branch['staffCount'] ?? 0,
            };
          }).toList();
        }
      }
    } catch (e) {
      print('Error loading branches: $e');
      Get.snackbar(
        'Error',
        'Failed to load branches',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void addBranch() {
    Get.toNamed(Routes.ADD_BRANCH);
  }

  void manageBranch(Map<String, dynamic> branch) {
    Get.toNamed('/branch/manage', arguments: branch);
  }

  Future<void> toggleBranchStatus(Map<String, dynamic> branch) async {
    try {
      final branchId = branch['id'];
      final isPaused = branch['isPaused'] ?? false;

      final response = await _apiService.patch(
        '/business/$businessId/outlets/$branchId/status',
        data: {
          'isPaused': !isPaused,
        },
      );

      if (response.statusCode == 200) {
        await loadBranches();
        Get.snackbar(
          'Success',
          isPaused ? 'Branch opened' : 'Branch paused',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: ColorConstant.gradientStart,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      print('Error toggling branch status: $e');
      Get.snackbar(
        'Error',
        'Failed to update branch status',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }
}
