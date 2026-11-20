import 'package:get/get.dart';
import '../models/vendor_user.dart';
import '../services/api_service.dart';
import '../utils/app_logger.dart';

/// Global reactive store for categories - Redux pattern
/// Avoids loading screens by caching data and updating in background
class CategoriesStore extends GetxController {
  static CategoriesStore get to => Get.find<CategoriesStore>();

  final ApiService _apiService = Get.find<ApiService>();

  // State
  final categories = <Map<String, dynamic>>[].obs;
  final isLoading = false.obs;
  final isRefreshing = false.obs;
  final error = Rxn<String>();
  final lastFetchTime = Rxn<DateTime>();

  // Cache duration - 5 minutes
  static const _cacheDuration = Duration(minutes: 5);

  String get businessId => VendorUser.businessId.value;
  String get outletId => VendorUser.outletId.value;

  /// Load categories - uses cache if available and fresh
  Future<void> loadCategories({bool forceRefresh = false}) async {
    // If we have cached data and it's fresh, return it
    if (!forceRefresh &&
        categories.isNotEmpty &&
        lastFetchTime.value != null &&
        DateTime.now().difference(lastFetchTime.value!) < _cacheDuration) {
      appLog('[CategoriesStore] Using cached data');
      return;
    }

    // If we have cached data, refresh in background (no loading indicator)
    if (categories.isNotEmpty) {
      isRefreshing.value = true;
    } else {
      isLoading.value = true;
    }

    try {
      final response = await _apiService.get(
        '/business/$businessId/outlets/$outletId/categories',
      );

      if (response.statusCode == 200 && response.data != null) {
        final responseData = response.data;

        if (responseData['status'] == 'success' && responseData['data'] != null) {
          final List<dynamic> data = responseData['data'];
          categories.value = data.map((category) {
            return {
              'id': category['_id'],
              'name': category['name'],
              'description': category['description'] ?? '',
              'logo': category['logo'] ?? '',
              'productCount': category['productCount'] ?? 0,
              'isVisible': true,
            };
          }).toList();

          lastFetchTime.value = DateTime.now();
          error.value = null;
          appLog('[CategoriesStore] Loaded ${categories.length} categories');
        }
      }
    } catch (e) {
      error.value = 'Failed to load categories';
      appLog('[CategoriesStore] Error loading categories: $e');
    } finally {
      isLoading.value = false;
      isRefreshing.value = false;
    }
  }

  /// Add a new category
  Future<bool> addCategory({
    required String name,
    String? description,
    String? logo,
  }) async {
    try {
      final response = await _apiService.post(
        '/business/$businessId/outlets/$outletId/categories',
        data: {
          'name': name,
          if (description != null) 'description': description,
          if (logo != null) 'logo': logo,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Refresh categories list
        await loadCategories(forceRefresh: true);
        appLog('[CategoriesStore] Category added successfully');
        return true;
      }
      return false;
    } catch (e) {
      appLog('[CategoriesStore] Error adding category: $e');
      return false;
    }
  }

  /// Update an existing category
  Future<bool> updateCategory({
    required String categoryId,
    required String name,
    String? description,
    String? logo,
  }) async {
    try {
      final response = await _apiService.put(
        '/business/$businessId/outlets/$outletId/categories/$categoryId',
        data: {
          'name': name,
          if (description != null) 'description': description,
          if (logo != null) 'logo': logo,
        },
      );

      if (response.statusCode == 200) {
        // Refresh categories list
        await loadCategories(forceRefresh: true);
        appLog('[CategoriesStore] Category updated successfully');
        return true;
      }
      return false;
    } catch (e) {
      appLog('[CategoriesStore] Error updating category: $e');
      return false;
    }
  }

  /// Delete a category
  Future<bool> deleteCategory(String categoryId) async {
    try {
      final response = await _apiService.delete(
        '/business/$businessId/outlets/$outletId/categories/$categoryId',
      );

      if (response.statusCode == 200) {
        // Refresh categories list
        await loadCategories(forceRefresh: true);
        appLog('[CategoriesStore] Category deleted successfully');
        return true;
      }
      return false;
    } catch (e) {
      appLog('[CategoriesStore] Error deleting category: $e');
      return false;
    }
  }

  /// Force refresh - clears cache and reloads
  Future<void> refresh() => loadCategories(forceRefresh: true);

  /// Clear all data
  void clear() {
    categories.clear();
    lastFetchTime.value = null;
    error.value = null;
    isLoading.value = false;
    isRefreshing.value = false;
  }
}
