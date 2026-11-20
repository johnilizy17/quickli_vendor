import 'package:get/get.dart';
import '../controllers/outlet_selection_controller.dart';

class OutletSelectionBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<OutletSelectionController>(
      () => OutletSelectionController(),
    );
  }
}
