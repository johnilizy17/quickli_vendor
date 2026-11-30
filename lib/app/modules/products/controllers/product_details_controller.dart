import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../constants/api_route.dart';
import '../../../constants/color_constant.dart';
import '../../../services/api_service.dart';
import '../../../store/products_store.dart';
import '../../../utils/app_logger.dart';

class ProductDetailsController extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();
  final ProductsStore _productsStore = Get.find<ProductsStore>();
  
  final isLoading = false.obs;
  final isAvailable = true.obs;
  final isTogglingAvailability = false.obs;
  
  late Map<String, dynamic> product;
  
  @override
  void onInit() {
    super.onInit();
    // Get product from arguments
    if (Get.arguments != null) {
      product = Get.arguments as Map<String, dynamic>;
      // Check the 'live' field for product availability
      isAvailable.value = product['live'] ?? true;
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
        'live': true,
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
  
  Future<void> toggleAvailability() async {
    if (isTogglingAvailability.value) return;
    
    try {
      isTogglingAvailability.value = true;
      
      final productId = product['_id'] ?? product['id'];
      if (productId == null) {
        throw Exception('Product ID not found');
      }
      
      // Toggle the value optimistically
      final newValue = !isAvailable.value;
      
      // Call API to update product availability (live field)
      final response = await _apiService.patch(
        ApiRoute.updateProduct(productId),
        data: {
          'live': newValue,
        },
      );
      
      if (response.statusCode == 200) {
        // Update local state
        isAvailable.value = newValue;
        product['live'] = newValue;
        
        // Update product in store
        _productsStore.updateProduct(productId, {
          ...product,
          'live': newValue,
        });
        
        Get.snackbar(
          'Success',
          newValue 
            ? 'Product is now available for ordering'
            : 'Product is now paused from ordering',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: ColorConstant.green.withValues(alpha: 0.1),
          colorText: ColorConstant.black,
          duration: const Duration(seconds: 2),
        );
        
        appLog('[ProductDetails] Product availability toggled to: $newValue');
      } else {
        throw Exception('Failed to update product availability');
      }
    } catch (e) {
      appLog('[ProductDetails] Error toggling availability: $e');
      Get.snackbar(
        'Error',
        'Failed to update product availability. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: ColorConstant.red.withValues(alpha: 0.1),
        colorText: ColorConstant.black,
        duration: const Duration(seconds: 3),
      );
    } finally {
      isTogglingAvailability.value = false;
    }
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
