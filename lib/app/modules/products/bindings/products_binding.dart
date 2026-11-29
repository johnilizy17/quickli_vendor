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
    
    // Use lazyPut with fenix: true to keep controller alive and reuse it
    Get.lazyPut<ProductsController>(() => ProductsController(), fenix: true);
  }
}
