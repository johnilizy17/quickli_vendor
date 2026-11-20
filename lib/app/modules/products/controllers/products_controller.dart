import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:io';
import '../../../constants/color_constant.dart';
import '../../../services/api_service.dart';
import '../../../services/registration_api_service.dart';
import '../../../services/file_upload_service.dart';
import '../../../models/vendor_user.dart';
import '../../../store/categories_store.dart';
import '../../../store/products_store.dart';
import '../../wrapper/controllers/wrapper_controller.dart';

class ProductsController extends GetxController {
  final nameController        = TextEditingController();
  final descriptionController = TextEditingController();
  final priceController       = TextEditingController();
  final prepTimeController    = TextEditingController();
  final slugController        = TextEditingController();
  final quantityController    = TextEditingController();
  final isLoading             = false.obs;
  final isUploading           = false.obs;
  final selectedCategory      = ''.obs;
  final inStock               = true.obs;
  final isVisible             = true.obs;
  final images                = <String>[].obs;
  final selectedImage         = Rx<String?>(null);
  final productType           = 'on-demand'.obs; // 'fixed' or 'on-demand'
  
  // Add product form fields
  final hasVariants           = false.obs;
  final addDiscount           = false.obs;
  final selectedBranches      = <String>[].obs;
  final variants              = <Map<String, dynamic>>[].obs;
  final discount              = Rxn<Map<String, dynamic>>();
  final tags                  = <String>[].obs;
  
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

  // Get store data
  ProductsStore get _productsStore => ProductsStore.to;
  
  // Use store's observable data
  RxList<Map<String, dynamic>> get topProducts => _productsStore.topProducts;
  RxInt get activeProductsCount => _productsStore.activeProductsCount;
  RxInt get inactiveProductsCount => _productsStore.inactiveProductsCount;
  RxInt get outOfStockCount => _productsStore.outOfStockCount;
  RxInt get allProductsCount => _productsStore.allProductsCount;
  RxBool get isStoreLoading => _productsStore.isLoading;
  
  // Stats (TODO: Get from analytics API)
  final revenue = 'N2732k'.obs;
  final revenueChange = '↑ 12% vs last week'.obs;
  final ordersCount = '1,018'.obs;
  final ordersChange = '↑ 8% vs last week'.obs;

  @override
  void onInit() {
    super.onInit();
    loadProducts(); // Load from store (uses cache if available)
    prepTimeController.text = '15'; // Default prep time
    quantityController.text = '0'; // Default quantity
    // Pre-select all branches by default
    for (var branch in branches) {
      selectedBranches.add(branch['id']);
    }
    
    // Auto-generate slug from name
    nameController.addListener(_generateSlug);
    
    // Fetch categories from store
    _loadCategories();
  }
  
  void _loadCategories() async {
    try {
      final store = Get.find<CategoriesStore>();
      
      // Load categories (uses cache if fresh)
      await store.loadCategories();
    } catch (e) {
      print('Error loading categories: $e');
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

  Future<void> loadProducts() async {
    // Load from store - uses cache if available and fresh
    await _productsStore.loadProducts();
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
  
  void saveProduct() async {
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
    
    // Branch validation commented out - products available for all branches by default
    // if (selectedBranches.isEmpty) {
    //   Get.snackbar('Error', 'Please select at least one branch',
    //       snackPosition: SnackPosition.BOTTOM,
    //       backgroundColor: ColorConstant.red.withValues(alpha: 0.1));
    //   return;
    // }
    
    isLoading.value = true;
    
    try {
      final businessId = VendorUser.businessId.value;
      final outletId = VendorUser.outletId.value;
      
      if (businessId.isEmpty || outletId.isEmpty) {
        throw Exception('Business or outlet information not available');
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
      final response = await apiService.post(
        '/business/$businessId/outlets/$outletId/products',
        data: payload,
      );
      
      if (response.statusCode == 201 || response.statusCode == 200) {
        // Add product to store
        final createdProduct = response.data['data'];
        if (createdProduct != null) {
          _productsStore.addProduct(createdProduct);
        }
        
        Get.snackbar('Success', 'Product added successfully',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: ColorConstant.green.withValues(alpha: 0.1),
            colorText: ColorConstant.green);
        
        // Clear form
        _clearForm();
        
        // Navigate back to wrapper with products tab selected
        Get.offAllNamed('/wrapper');
        
        // Set products tab as active (index 2)
        try {
          final wrapperController = Get.find<WrapperController>();
          wrapperController.changeTab(2);
        } catch (e) {
          print('Could not find WrapperController: $e');
        }
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to add product: ${e.toString()}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: ColorConstant.red.withValues(alpha: 0.1),
          colorText: ColorConstant.red);
    } finally {
      isLoading.value = false;
    }
  }
  
  void _clearForm() {
    nameController.clear();
    descriptionController.clear();
    priceController.clear();
    prepTimeController.text = '15';
    slugController.clear();
    quantityController.clear();
    selectedCategory.value = '';
    inStock.value = true;
    isVisible.value = true;
    images.clear();
    selectedImage.value = null;
    hasVariants.value = false;
    addDiscount.value = false;
    variants.clear();
    discount.value = null;
    tags.clear();
    productType.value = 'on-demand';
  }
  
  void discardProduct() {
    Get.back();
  }

  void manageCategory() {
    Get.toNamed('/category');
  }

  void addNewProduct() {
    // Navigate to add product page
    Get.toNamed('/products/add');
  }

  void viewAllProducts() {
    Get.toNamed('/products/all');
  }

  // TODO: createProduct, updateProduct, deleteProduct, uploadImage

  @override
  void onClose() {
    nameController.removeListener(_generateSlug);
    nameController.dispose();
    descriptionController.dispose();
    priceController.dispose();
    prepTimeController.dispose();
    slugController.dispose();
    quantityController.dispose();
    super.onClose();
  }
}
