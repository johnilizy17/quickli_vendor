import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../constants/color_constant.dart';

class ProductDetailsController extends GetxController {
  final isLoading = false.obs;
  final isAvailable = true.obs;
  
  late Map<String, dynamic> product;
  
  @override
  void onInit() {
    super.onInit();
    // Get product from arguments
    if (Get.arguments != null) {
      product = Get.arguments as Map<String, dynamic>;
      isAvailable.value = product['isAvailable'] ?? true;
    } else {
      // Mock data for testing
      product = {
        'id': '1',
        'name': 'Jollof Rice & Chicken',
        'description': 'Classic smoky party Jollof rice with a whole quarter chicken, served with fried plantain and coleslaw.',
        'category': 'Rice Dishes',
        'image': '',
        'status': 'Active',
        'isAvailable': true,
        'orders': 142,
        'revenue': 639000,
        'prepTime': 18,
        'variants': [
          {
            'name': 'Regular',
            'price': 4500,
            'stock': 30,
          },
          {
            'name': 'Large',
            'price': 6500,
            'stock': 15,
          },
        ],
        'branches': [
          {
            'id': '1',
            'name': 'Harbour Town Main',
            'stock': 30,
            'status': 'Available',
          },
          {
            'id': '2',
            'name': 'Victoria Island',
            'stock': 15,
            'status': 'Available',
          },
          {
            'id': '3',
            'name': 'Lekki Phase 1',
            'stock': 0,
            'status': 'Unavailable',
          },
        ],
      };
    }
  }
  
  void toggleAvailability() {
    isAvailable.value = !isAvailable.value;
    // TODO: Call API to update product availability
    Get.snackbar(
      'Success',
      'Product availability updated',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: ColorConstant.green.withValues(alpha: 0.1),
    );
  }
  
  void editProduct() {
    // Navigate to edit product page
    Get.toNamed('/products/edit', arguments: product);
  }
  
  void manageAddOns() {
    Get.snackbar(
      'Manage Add-ons',
      'Feature coming soon',
      snackPosition: SnackPosition.BOTTOM,
    );
  }
  
  void editProductDetails() {
    // Navigate to edit product page
    Get.toNamed('/products/edit', arguments: product);
  }
  
  void deleteProduct() {
    Get.defaultDialog(
      title: 'Delete Product',
      middleText: 'Are you sure you want to delete this product?',
      textConfirm: 'Delete',
      textCancel: 'Cancel',
      confirmTextColor: Colors.white,
      buttonColor: ColorConstant.red,
      cancelTextColor: ColorConstant.black,
      onConfirm: () {
        Get.back(); // Close dialog
        isLoading.value = true;
        
        // TODO: Call API to delete product
        Future.delayed(const Duration(seconds: 1), () {
          isLoading.value = false;
          Get.back(); // Go back to products list
          Get.snackbar(
            'Success',
            'Product deleted successfully',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: ColorConstant.green.withValues(alpha: 0.1),
          );
        });
      },
    );
  }
}
