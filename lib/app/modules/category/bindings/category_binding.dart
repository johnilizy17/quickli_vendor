import 'package:get/get.dart';
import '../../../store/categories_store.dart';
import '../controllers/category_controller.dart';

class CategoryBinding extends Bindings {
  @override
  void dependencies() {
    // Initialize CategoriesStore if not already initialized
    if (!Get.isRegistered<CategoriesStore>()) {
      Get.put<CategoriesStore>(CategoriesStore(), permanent: true);
    }
    
    Get.lazyPut<CategoryController>(
      () => CategoryController(),
    );
  }
}
