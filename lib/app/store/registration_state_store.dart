import 'package:get/get.dart';
import '../constants/api_route.dart';
import '../services/api_service.dart';
import '../utils/app_logger.dart';

class RegistrationStateStore extends GetxService {
  static RegistrationStateStore get to => Get.find();

  static const flowNewBusiness = 'new-business';
  static const flowNewOutlet = 'new-outlet';
  static const flowEditOutlet = 'edit-outlet';
  static const flowCompleteOutlet = 'complete-outlet';

  static const stepBusinessInformation = 'business-information';
  static const stepOwnerVerification = 'owner-verification';
  static const stepKycUpload = 'kyc-upload';
  static const stepBankInformation = 'bank-info-setup';

  final _apiService = ApiService.to;
  Future<Map<String, dynamic>?>? _refreshFuture;

  final business = Rxn<Map<String, dynamic>>();
  final businessId = ''.obs;
  final businessCategory = ''.obs;
  final stepsCompleted = <String>[].obs;
  final isRefreshing = false.obs;
  final flow = flowNewBusiness.obs;
  final fromOutletSelection = false.obs;
  final cleanSheet = false.obs;
  final selectedOutletId = RxnString();
  final selectedOutletName = ''.obs;

  bool isStepComplete(String step) => stepsCompleted.contains(step);

  bool get hasBusinessInformation => isStepComplete(stepBusinessInformation);
  bool get hasOwnerVerification => isStepComplete(stepOwnerVerification);
  bool get hasKycUpload => isStepComplete(stepKycUpload);
  bool get hasBankInformation => isStepComplete(stepBankInformation);

  bool get hasRequiredSteps =>
      hasBusinessInformation && hasKycUpload && hasBankInformation;

  String? get nextIncompleteStep {
    if (!hasBusinessInformation) return stepBusinessInformation;
    if (!hasKycUpload) return stepKycUpload;
    if (!hasBankInformation) return stepBankInformation;
    return null;
  }

  void hydrate(Map<String, dynamic> data) {
    business.value = data;
    businessId.value = (data['_id'] ?? data['id'] ?? '').toString();
    businessCategory.value =
        (data['businessCategory'] ?? data['category'] ?? '').toString();

    final verification = data['verification'];
    final steps = verification is Map
        ? verification['verificationStepsCompleted']
        : null;
    stepsCompleted.value = steps is List
        ? steps.map((step) => step.toString()).toList()
        : <String>[];
  }

  Future<Map<String, dynamic>?> refresh({bool force = false}) {
    if (!force) {
      final pending = _refreshFuture;
      if (pending != null) return pending;
    }

    final future = _refresh();
    _refreshFuture = future;
    return future.whenComplete(() {
      if (identical(_refreshFuture, future)) _refreshFuture = null;
    });
  }

  Future<Map<String, dynamic>?> _refresh() async {
    isRefreshing.value = true;
    try {
      final response = await _apiService.get(ApiRoute.getVendorBusiness);
      if (response.statusCode != 200 || response.data == null) {
        return business.value;
      }

      final payload = response.data;
      Map<String, dynamic>? data;
      if (payload is Map && payload['data'] is Map) {
        data = Map<String, dynamic>.from(payload['data'] as Map);
      } else if (payload is Map) {
        data = Map<String, dynamic>.from(payload);
      }

      if (data == null) return business.value;
      hydrate(data);
      return business.value;
    } catch (error) {
      appLog('[RegistrationStateStore] Failed to refresh: $error');
      return business.value;
    } finally {
      isRefreshing.value = false;
    }
  }

  void configureFlow({
    required String flow,
    bool fromOutletSelection = false,
    bool cleanSheet = false,
    String? outletId,
    String? outletName,
  }) {
    this.flow.value = flow;
    this.fromOutletSelection.value = fromOutletSelection || flow != flowNewBusiness;
    this.cleanSheet.value = cleanSheet;
    selectedOutletId.value = outletId;
    selectedOutletName.value = outletName ?? '';
  }

  void clearFlow() {
    flow.value = flowNewBusiness;
    fromOutletSelection.value = false;
    cleanSheet.value = false;
    selectedOutletId.value = null;
    selectedOutletName.value = '';
  }
}
