import 'package:get/get.dart';
import '../controllers/change_bank_controller.dart';

class ChangeBankBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ChangeBankController>(
      () => ChangeBankController(),
    );
  }
}
