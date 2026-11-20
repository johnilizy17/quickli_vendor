import 'package:get/get.dart';

import '../controllers/request_payout_controller.dart';

class RequestPayoutBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<RequestPayoutController>(
      () => RequestPayoutController(),
    );
  }
}
