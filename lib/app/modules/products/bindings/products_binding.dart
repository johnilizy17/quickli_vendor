import 'package:get/get.dart';
import '../controllers/products_controller.dart';
import '../../../store/categories_store.dart';

class ProductsBinding extends Bindings {
  @override
  void dependencies() {
    // Initialize CategoriesStore if not already registered
    if (!Get.isRegistered<CategoriesStore>()) {
      Get.put(CategoriesStore(), permanent: true);
    }
    
    Get.lazyPut<ProductsController>(() => ProductsController());
  }
}
