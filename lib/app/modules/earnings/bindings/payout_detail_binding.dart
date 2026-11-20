import 'package:get/get.dart';

import '../controllers/payout_detail_controller.dart';

class PayoutDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PayoutDetailController>(
      () => PayoutDetailController(),
    );
  }
}
