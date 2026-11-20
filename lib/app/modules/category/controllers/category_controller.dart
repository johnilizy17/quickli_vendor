import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../constants/color_constant.dart';
import '../../../models/vendor_user.dart';
import '../../../services/api_service.dart';
import '../../../store/categories_store.dart';

class CategoryController extends GetxController {
  final CategoriesStore _store = Get.find<CategoriesStore>();

  // Use store's observables
  RxList<Map<String, dynamic>> get categories => _store.categories;
  RxBool get isLoading => _store.isLoading;

  String get businessId => VendorUser.businessId.value;
  String get outletId => VendorUser.outletId.value;

  @override
  void onInit() {
    super.onInit();
    _store.loadCategories();
  }

  Future<void> loadCategories() => _store.refresh();

  void addCategory() {
    Get.bottomSheet(
      Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(Get.context!).viewInsets.bottom,
        ),
        child: _AddCategoryBottomSheet(
          onAdd: (String name, bool isVisible) async {
            final success = await _store.addCategory(
              name: name,
              description: '',
            );

            if (success) {
              Get.back();
              Get.snackbar(
                'Success',
                'Category added successfully',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: ColorConstant.gradientStart,
                colorText: Colors.white,
              );
            } else {
              Get.snackbar(
                'Error',
                'Failed to add category',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: Colors.red,
                colorText: Colors.white,
              );
            }
          },
        ),
      ),
      isScrollControlled: true,
      isDismissible: true,
      backgroundColor: Colors.transparent,
    );
  }

  void editCategory(Map<String, dynamic> category) {
    Get.bottomSheet(
      Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(Get.context!).viewInsets.bottom,
        ),
        child: _EditCategoryBottomSheet(
          category: category,
          onEdit: (String newName, bool isVisible) async {
            final success = await _store.updateCategory(
              categoryId: category['id'],
              name: newName,
              description: category['description'] ?? '',
            );

            if (success) {
              Get.back();
              Get.snackbar(
                'Success',
                'Category updated successfully',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: ColorConstant.gradientStart,
                colorText: Colors.white,
              );
            } else {
              Get.snackbar(
                'Error',
                'Failed to update category',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: Colors.red,
                colorText: Colors.white,
              );
            }
          },
          onDelete: () {
            deleteCategory(category);
          },
        ),
      ),
      isScrollControlled: true,
      isDismissible: true,
      backgroundColor: Colors.transparent,
    );
  }

  void deleteCategory(Map<String, dynamic> category) {
    Get.back(); // Close edit drawer

    Get.defaultDialog(
      title: 'Delete Category',
      middleText: 'Are you sure you want to delete "${category['name']}"?\n\nThis will unassign all products. Products are not deleted — they move to Uncategorised.',
      textConfirm: 'Delete',
      textCancel: 'Cancel',
      confirmTextColor: Colors.white,
      buttonColor: ColorConstant.red,
      cancelTextColor: ColorConstant.black,
      onConfirm: () async {
        final success = await _store.deleteCategory(category['id']);

        if (success) {
          Get.back();
          Get.snackbar(
            'Success',
            'Category deleted successfully',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: ColorConstant.gradientStart,
            colorText: Colors.white,
          );
        } else {
          Get.snackbar(
            'Error',
            'Failed to delete category',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        }
      },
    );
  }
}

// Add Category Bottom Sheet Widget
class _AddCategoryBottomSheet extends StatefulWidget {
  final Function(String, bool) onAdd;

  const _AddCategoryBottomSheet({required this.onAdd});

  @override
  State<_AddCategoryBottomSheet> createState() => _AddCategoryBottomSheetState();
}

class _AddCategoryBottomSheetState extends State<_AddCategoryBottomSheet> {
  final _controller = TextEditingController();
  bool _isVisible = true;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle bar
            Center(
              child: Container(
                margin: EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: ColorConstant.borderColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            
            // Header
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Text(
                    'Add category',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: ColorConstant.samantic,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => Get.back(),
                    child: Icon(
                      Icons.close,
                      size: 24,
                      color: ColorConstant.samantic,
                    ),
                  ),
                ],
              ),
            ),
            
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Category name input
                    Text(
                      'Category name',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: ColorConstant.black,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _controller,
                      maxLength: 40,
                      autofocus: true,
                      onChanged: (value) {
                        setState(() {}); // Update counter
                      },
                      decoration: InputDecoration(
                        hintText: 'Enter category name',
                        hintStyle: TextStyle(
                          fontSize: 14,
                          color: ColorConstant.grey,
                        ),
                        counterText: '${_controller.text.length}/40',
                        counterStyle: TextStyle(
                          fontSize: 12,
                          color: ColorConstant.grey,
                        ),
                        filled: true,
                        fillColor: ColorConstant.whiteCard,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: ColorConstant.borderColor),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: ColorConstant.borderColor),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: ColorConstant.brandColor, width: 2),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Visibility toggle
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: ColorConstant.whiteCard,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: ColorConstant.borderColor),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Visible to customers',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: ColorConstant.black,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '0 products in this category',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: ColorConstant.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: _isVisible,
                            onChanged: (value) {
                              setState(() {
                                _isVisible = value;
                              });
                            },
                            activeColor: ColorConstant.brandColor,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
            
            // Create button
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(
                    color: ColorConstant.borderColor,
                    width: 1,
                  ),
                ),
              ),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (_controller.text.trim().isEmpty) {
                      Get.snackbar(
                        'Error',
                        'Please enter category name',
                        snackPosition: SnackPosition.BOTTOM,
                        backgroundColor: Colors.red,
                        colorText: Colors.white,
                      );
                      return;
                    }
                    
                    widget.onAdd(_controller.text.trim(), _isVisible);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColorConstant.gradientStart,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Create category',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Edit Category Dialog Widget
class _EditCategoryBottomSheet extends StatefulWidget {
  final Map<String, dynamic> category;
  final Function(String, bool) onEdit;
  final VoidCallback onDelete;

  const _EditCategoryBottomSheet({
    required this.category,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  State<_EditCategoryBottomSheet> createState() => _EditCategoryBottomSheetState();
}

class _EditCategoryBottomSheetState extends State<_EditCategoryBottomSheet> {
  late final TextEditingController _controller;
  late bool _isVisible;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.category['name']);
    _isVisible = widget.category['isVisible'] ?? true;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productCount = widget.category['productCount'] ?? 0;
    
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle bar
            Center(
              child: Container(
                margin: EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: ColorConstant.borderColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            
            // Header
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Text(
                    'Edit category',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: ColorConstant.black,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => Get.back(),
                    child: Icon(
                      Icons.close,
                      size: 24,
                      color: ColorConstant.grey,
                    ),
                  ),
                ],
              ),
            ),
            
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Category name input
                    Text(
                      'Category name',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: ColorConstant.black,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _controller,
                      maxLength: 40,
                      onChanged: (value) {
                        setState(() {}); // Update counter
                      },
                      decoration: InputDecoration(
                        hintText: 'Enter category name',
                        hintStyle: TextStyle(
                          fontSize: 14,
                          color: ColorConstant.grey,
                        ),
                        counterText: '${_controller.text.length}/40',
                        counterStyle: TextStyle(
                          fontSize: 12,
                          color: ColorConstant.grey,
                        ),
                        filled: true,
                        fillColor: ColorConstant.whiteCard,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: ColorConstant.borderColor),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: ColorConstant.borderColor),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: ColorConstant.brandColor, width: 2),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Visibility toggle
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: ColorConstant.whiteCard,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: ColorConstant.borderColor),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Visible to customers',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: ColorConstant.black,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '$productCount products in this category',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: ColorConstant.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: _isVisible,
                            onChanged: (value) {
                              setState(() {
                                _isVisible = value;
                              });
                            },
                            activeColor: ColorConstant.brandColor,
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // Danger zone
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Danger zone',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: ColorConstant.red,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Deleting this category will unassign all $productCount products. Products are not deleted — they move to Uncategorised.',
                          style: TextStyle(
                            fontSize: 12,
                            color: ColorConstant.grey,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 16),
                        GestureDetector(
                          onTap: widget.onDelete,
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: ColorConstant.red),
                            ),
                            child: Text(
                              'Delete Category',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: ColorConstant.red,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
            
            // Save button
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(
                    color: ColorConstant.borderColor,
                    width: 1,
                  ),
                ),
              ),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (_controller.text.trim().isEmpty) {
                      Get.snackbar(
                        'Error',
                        'Please enter category name',
                        snackPosition: SnackPosition.BOTTOM,
                        backgroundColor: Colors.red,
                        colorText: Colors.white,
                      );
                      return;
                    }
                    
                    widget.onEdit(_controller.text.trim(), _isVisible);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColorConstant.brandColor,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Save change',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
