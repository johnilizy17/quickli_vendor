import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../constants/color_constant.dart';
import '../../../services/api_service.dart';
import '../../../services/registration_api_service.dart';
import '../../../services/file_upload_service.dart';
import '../../../models/vendor_user.dart';
import '../../../store/categories_store.dart';
import '../../../store/products_store.dart';

class EditProductController extends GetxController {
  final nameController = TextEditingController();
  final descriptionController = TextEditingController();
  final priceController = TextEditingController();
  final prepTimeController = TextEditingController();
  final slugController = TextEditingController();
  final quantityController = TextEditingController();
  final tagsController = TextEditingController();
  
  final isLoading = false.obs;
  final isUploading = false.obs;
  final selectedCategory = ''.obs;
  final inStock = true.obs;
  final isVisible = true.obs;
  final images = <String>[].obs;
  final productType = 'on-demand'.obs; // 'fixed' or 'on-demand'
  
  // Product-specific fields
  final hasVariants = false.obs;
  final addDiscount = false.obs;
  final selectedBranches = <String>[].obs;
  final variants = <Map<String, dynamic>>[].obs;
  final discount = Rxn<Map<String, dynamic>>();
  final tags = <String>[].obs;
  
  // Product ID being edited
  String? productId;
  
  // Stores
  ProductsStore get _productsStore => ProductsStore.to;
  
  // Available categories (loaded from CategoriesStore)
  RxList<Map<String, dynamic>> get categories {
    try {
      final store = Get.find<CategoriesStore>();
      return store.categories;
    } catch (e) {
      return <Map<String, dynamic>>[].obs;
    }
  }
  
  // Available branches (mock data - should come from API)
  final branches = <Map<String, dynamic>>[
    {'id': '1', 'name': 'Harbour Town Main', 'selected': true},
    {'id': '2', 'name': 'Victoria Island', 'selected': true},
    {'id': '3', 'name': 'Lekki Phase 1', 'selected': true},
  ].obs;

  @override
  void onInit() {
    super.onInit();
    
    // Load categories
    _loadCategories();
    
    // Load product data from arguments
    final product = Get.arguments as Map<String, dynamic>?;
    if (product != null) {
      _loadProductData(product);
    }
    
    // Auto-generate slug from name
    nameController.addListener(_generateSlug);
  }
  
  void _loadCategories() async {
    try {
      final store = Get.find<CategoriesStore>();
      await store.loadCategories();
    } catch (e) {
      print('Error loading categories: $e');
    }
  }
  
  void _loadProductData(Map<String, dynamic> product) {
    productId = product['_id'];
    nameController.text = product['name'] ?? '';
    descriptionController.text = product['description'] ?? '';
    priceController.text = product['price']?.toString() ?? '';
    slugController.text = product['slug'] ?? '';
    
    // Handle category - could be String ID or Map with ID
    if (product['category'] != null) {
      if (product['category'] is Map) {
        selectedCategory.value = product['category']['_id'] ?? '';
      } else if (product['category'] is String) {
        selectedCategory.value = product['category'];
      }
    }
    
    // Load images
    if (product['images'] != null && product['images'] is List) {
      images.value = List<String>.from(product['images']);
    }
    
    // Load product type and quantity
    productType.value = product['productType'] ?? 'on-demand';
    if (product['availableQuantity'] != null) {
      quantityController.text = product['availableQuantity'].toString();
    }
    
    // Load status
    inStock.value = product['inStock'] ?? true;
    isVisible.value = product['isVisible'] ?? true;
    
    // Load tags
    if (product['tags'] != null && product['tags'] is List) {
      tags.value = List<String>.from(product['tags']);
      tagsController.text = tags.join(', ');
    }
    
    // Load variants
    if (product['variants'] != null && product['variants'] is List && (product['variants'] as List).isNotEmpty) {
      final productVariants = product['variants'] as List;
      variants.value = productVariants.map((v) {
        // Handle variant structure from API
        if (v['items'] != null && (v['items'] as List).isNotEmpty) {
          final item = v['items'][0];
          return {
            'name': item['name'] ?? v['name'],
            'price': item['price'] ?? 0,
            'stock': 0, // API doesn't provide stock for variants
          };
        }
        return {
          'name': v['name'] ?? '',
          'price': v['price'] ?? 0,
          'stock': 0,
        };
      }).toList();
      hasVariants.value = variants.isNotEmpty;
    }
    
    // Load discount
    if (product['discount'] != null && product['discount'] > 0) {
      addDiscount.value = true;
      // Assume percentage discount (can be enhanced later)
      discount.value = {
        'type': 'percentage',
        'value': product['discount'],
      };
    }
    
    // Pre-select all branches by default
    for (var branch in branches) {
      selectedBranches.add(branch['id']);
    }
  }

  void _generateSlug() {
    final name = nameController.text;
    if (name.isNotEmpty) {
      final slug = name
          .toLowerCase()
          .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
          .replaceAll(RegExp(r'(^-|-$)'), '');
      slugController.text = slug;
    }
  }
  
  void toggleBranch(String branchId) {
    if (selectedBranches.contains(branchId)) {
      selectedBranches.remove(branchId);
    } else {
      selectedBranches.add(branchId);
    }
  }
  
  bool isBranchSelected(String branchId) {
    return selectedBranches.contains(branchId);
  }
  
  void pickAndUploadImage() async {
    if (images.length >= 3) {
      Get.snackbar(
        'Maximum Reached',
        'You can only upload up to 3 images',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: ColorConstant.red.withValues(alpha: 0.1),
        colorText: ColorConstant.red,
      );
      return;
    }

    try {
      final fileUploadService = FileUploadService();
      final file = await fileUploadService.pickImageWithOptions(crop: false);
      
      if (file == null) return;

      // Validate file size (max 5MB)
      if (!fileUploadService.validateFileSize(file, maxSizeMB: 5)) {
        return;
      }

      isUploading.value = true;

      // Upload to server
      final uploadService = RegistrationApiService();
      final imageUrl = await uploadService.uploadFile(
        file,
        folder: 'products',
      );

      if (imageUrl != null) {
        images.add(imageUrl);
        Get.snackbar(
          'Success',
          'Image uploaded successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: ColorConstant.green.withValues(alpha: 0.1),
          colorText: ColorConstant.green,
        );
      } else {
        Get.snackbar(
          'Error',
          'Failed to upload image',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: ColorConstant.red.withValues(alpha: 0.1),
          colorText: ColorConstant.red,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to upload image: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: ColorConstant.red.withValues(alpha: 0.1),
        colorText: ColorConstant.red,
      );
    } finally {
      isUploading.value = false;
    }
  }

  void removeImage(int index) {
    if (index >= 0 && index < images.length) {
      images.removeAt(index);
    }
  }
  
  void pickImage() async {
    // Legacy method - redirects to new implementation
    pickAndUploadImage();
  }
  
  void updateProduct() async {
    if (productId == null) {
      Get.snackbar('Error', 'Product ID not found');
      return;
    }
    
    // Validate form
    if (nameController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Please enter product name',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: ColorConstant.red.withValues(alpha: 0.1));
      return;
    }
    
    if (selectedCategory.value.isEmpty) {
      Get.snackbar('Error', 'Please select a category',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: ColorConstant.red.withValues(alpha: 0.1));
      return;
    }
    
    if (priceController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Please enter base price',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: ColorConstant.red.withValues(alpha: 0.1));
      return;
    }
    
    if (images.isEmpty) {
      Get.snackbar('Error', 'Please upload at least one image',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: ColorConstant.red.withValues(alpha: 0.1));
      return;
    }
    
    if (productType.value == 'fixed' && quantityController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Please enter available quantity for fixed products',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: ColorConstant.red.withValues(alpha: 0.1));
      return;
    }
    
    isLoading.value = true;
    
    try {
      final businessId = VendorUser.businessId.value;
      final outletId = VendorUser.outletId.value;
      
      if (businessId.isEmpty || outletId.isEmpty) {
        throw Exception('Business or outlet information not available');
      }
      
      // Parse tags from comma-separated string
      if (tagsController.text.trim().isNotEmpty) {
        tags.value = tagsController.text
            .split(',')
            .map((tag) => tag.trim())
            .where((tag) => tag.isNotEmpty)
            .toList();
      }
      
      // Prepare payload
      final payload = {
        'name': nameController.text.trim(),
        'slug': slugController.text.trim(),
        'categoryId': selectedCategory.value,
        'price': double.parse(priceController.text.trim()),
        'currency': 'NGN',
        'description': descriptionController.text.trim(),
        'images': images.toList(),
        'productType': productType.value,
        'tags': tags.toList(),
        'inStock': inStock.value,
        'isVisible': isVisible.value,
        'availableQuantity': productType.value == 'fixed' 
            ? int.parse(quantityController.text.trim())
            : 0,
      };
      
      // Add discount if present
      if (addDiscount.value && discount.value != null) {
        payload['discount'] = discount.value!['type'] == 'fixed'
            ? discount.value!['value']
            : (double.parse(priceController.text.trim()) * discount.value!['value'] / 100);
      }
      
      // Add variants if present
      if (hasVariants.value && variants.isNotEmpty) {
        payload['variants'] = variants.map((variant) {
          return {
            'name': variant['name'],
            'isRequired': false,
            'items': [{
              'name': variant['name'],
              'price': variant['price'],
            }],
          };
        }).toList();
      }
      
      // Call API
      final apiService = ApiService.to;
      final response = await apiService.put(
        '/business/$businessId/outlets/$outletId/products/$productId',
        data: payload,
      );
      
      if (response.statusCode == 200) {
        Get.snackbar('Success', 'Product updated successfully',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: ColorConstant.green.withValues(alpha: 0.1),
            colorText: ColorConstant.green);
        
        // Update product in store
        final updatedProduct = response.data['data'];
        if (updatedProduct != null) {
          _productsStore.updateProduct(productId!, updatedProduct);
        }
        
        // Navigate back
        Get.back();
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to update product: ${e.toString()}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: ColorConstant.red.withValues(alpha: 0.1),
          colorText: ColorConstant.red);
    } finally {
      isLoading.value = false;
    }
  }
  
  void discardProduct() {
    Get.back();
  }

  void manageCategory() {
    Get.toNamed('/category');
  }

  @override
  void onClose() {
    nameController.removeListener(_generateSlug);
    nameController.dispose();
    descriptionController.dispose();
    priceController.dispose();
    prepTimeController.dispose();
    slugController.dispose();
    quantityController.dispose();
    tagsController.dispose();
    super.onClose();
  }
}
