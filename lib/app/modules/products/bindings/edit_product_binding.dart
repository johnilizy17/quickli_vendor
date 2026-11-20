import 'package:get/get.dart';
import '../controllers/edit_product_controller.dart';
import '../../../store/categories_store.dart';

class EditProductBinding extends Bindings {
  @override
  void dependencies() {
    // Initialize CategoriesStore if not already registered
    if (!Get.isRegistered<CategoriesStore>()) {
      Get.put(CategoriesStore(), permanent: true);
    }
    
    Get.lazyPut<EditProductController>(() => EditProductController());
  }
}
