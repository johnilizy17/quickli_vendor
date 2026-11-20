import 'package:get/get.dart';

import '../controllers/bank_account_controller.dart';

class EarningsBankAccountBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<EarningsBankAccountController>(
      () => EarningsBankAccountController(),
    );
  }
}
