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
  late final TextEditingController nameController;
  late final TextEditingController descriptionController;
  late final TextEditingController priceController;
  late final TextEditingController prepTimeController;
  late final TextEditingController slugController;
  late final TextEditingController quantityController;
  
  bool isControllerInitialized = false;
  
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
  
  // Stats — fetched from analytics API (week period)
  final revenue7d = RxDouble(0.0);
  final orders7d = RxInt(0);
  final revenue7dChange = RxDouble(0.0);
  final orders7dChange = RxInt(0);
  final isStatsLoading = false.obs;

  // Legacy obs kept for view compatibility
  final revenue = 'N0'.obs;
  final revenueChange = ''.obs;
  final ordersCount = '0'.obs;
  final ordersChange = '↑ 0% vs last week'.obs;

  @override
  void onInit() {
    super.onInit();
    
    // Only initialize once to prevent re-initialization on subsequent navigations
    if (!isControllerInitialized) {
      print('[ProductsController] Initializing controllers for the first time');
      
      // Initialize TextEditingControllers
      nameController = TextEditingController();
      descriptionController = TextEditingController();
      priceController = TextEditingController();
      prepTimeController = TextEditingController();
      slugController = TextEditingController();
      quantityController = TextEditingController();
      
      prepTimeController.text = '15';
      quantityController.text = '0';
      
      // Pre-select all branches by default
      for (var branch in branches) {
        selectedBranches.add(branch['id']);
      }
      
      // Auto-generate slug from name
      nameController.addListener(_generateSlug);
      
      isControllerInitialized = true;
    } else {
      print('[ProductsController] Controllers already initialized, skipping');
    }
    
    loadProducts();
    fetchProductStats();
    everAll([VendorUser.businessId, VendorUser.outletId], (_) {
      if (VendorUser.businessId.value.isNotEmpty &&
          VendorUser.outletId.value.isNotEmpty) {
        fetchProductStats();
      }
    });
    
    // Fetch categories from store (force refresh to ensure latest data)
    _loadCategories();
  }
  
  void _loadCategories() async {
    try {
      final store = Get.find<CategoriesStore>();
      
      // Force load categories to ensure fresh data
      await store.loadCategories(forceRefresh: false);
      
      print('[ProductsController] Categories loaded: ${store.categories.length}');
    } catch (e) {
      print('[ProductsController] Error loading categories: $e');
      // Try to initialize CategoriesStore if not found
      try {
        Get.put(CategoriesStore());
        final store = Get.find<CategoriesStore>();
        await store.loadCategories(forceRefresh: true);
        print('[ProductsController] Categories initialized and loaded: ${store.categories.length}');
      } catch (e2) {
        print('[ProductsController] Failed to initialize categories store: $e2');
      }
    }
  }

  void resetForm() {
    // Clear all form fields
    nameController.clear();
    descriptionController.clear();
    priceController.clear();
    slugController.clear();
    quantityController.clear();
    prepTimeController.text = '15';
    
    // Reset observables
    selectedCategory.value = '';
    inStock.value = true;
    isVisible.value = true;
    images.clear();
    selectedImage.value = null;
    productType.value = 'on-demand';
    hasVariants.value = false;
    addDiscount.value = false;
    variants.clear();
    discount.value = null;
    tags.clear();
    
    // Reset selected branches
    selectedBranches.clear();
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

  Future<void> fetchProductStats() async {
    try {
      isStatsLoading.value = true;

      final businessId = VendorUser.businessId.value;
      final outletId = VendorUser.outletId.value;

      if (businessId.isEmpty || outletId.isEmpty) return;

      // Fetch week analytics: /business/{id}/outlets/{id}/analytics?period=week
      final apiService = ApiService.to;
      final response = await apiService.get(
        '/business/$businessId/outlets/$outletId/analytics',
        queryParameters: {'period': 'week'},
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data['data'] ?? response.data;
        final metrics = data['metrics'];

        if (metrics != null) {
          final totalSales = _parseDouble(metrics['totalSales']);
          final totalOrders = _parseInt(metrics['totalOrders']);

          revenue7d.value = totalSales;
          orders7d.value = totalOrders;

          // Format for view
          revenue.value = '₦${_formatAmount(totalSales)}';
          ordersCount.value = _formatCount(totalOrders);
        }

        // Compute change vs previous period from salesBreakdown if available
        final salesBreakdown = data['salesBreakdown'];
        if (salesBreakdown != null) {
          final breakdownData = salesBreakdown['data'] as List? ?? [];
          if (breakdownData.length >= 2) {
            final lastAmount = _parseDouble(breakdownData.last['amount']);
            final prevAmount = _parseDouble(breakdownData[breakdownData.length - 2]['amount']);
            if (prevAmount > 0) {
              revenue7dChange.value = ((lastAmount - prevAmount) / prevAmount) * 100;
            }
          }
        }

        // Build change label
        final revSign = revenue7dChange.value >= 0 ? '↑' : '↓';
        revenueChange.value = '$revSign ${revenue7dChange.value.abs().toStringAsFixed(1)}% vs last week';
        ordersChange.value = ''; // orders period-over-period not in API response
      }
    } catch (e) {
      print('[ProductsController] Error fetching product stats: $e');
    } finally {
      isStatsLoading.value = false;
    }
  }

  double _parseDouble(dynamic v) {
    if (v == null) return 0.0;
    if (v is double) return v;
    if (v is int) return v.toDouble();
    if (v is String) return double.tryParse(v) ?? 0.0;
    return 0.0;
  }

  int _parseInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    if (v is double) return v.toInt();
    if (v is String) return int.tryParse(v) ?? 0;
    return 0;
  }

  String _formatAmount(double amount) {
    if (amount >= 1000000) return '${(amount / 1000000).toStringAsFixed(1)}M';
    if (amount >= 1000) return '${(amount / 1000).toStringAsFixed(1)}K';
    return amount.toStringAsFixed(0);
  }

  String _formatCount(int count) {
    if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}K';
    return count.toString();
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
  @override
  void onClose() {
    // Don't dispose controllers when controller is permanent
    // They will be reused on next navigation
    nameController.removeListener(_generateSlug);
    super.onClose();
  }
}
