import 'package:get/get.dart';
import '../../../models/vendor_user.dart';
import '../../../services/api_service.dart';
import '../../../constants/api_route.dart';

class ProfileController extends GetxController {
  final _apiService = ApiService.to;
  
  final isLoading = false.obs;
  final businessLogo = ''.obs;
  final businessName = ''.obs;

  String get fullname => VendorUser.userFullname.value;
  String get email    => VendorUser.userEmail.value;
  String get phone    => VendorUser.userPhone.value;
  String get outlet   => VendorUser.outletName.value;

  @override
  void onInit() {
    super.onInit();
    _loadBusinessProfile();
  }

  Future<void> _loadBusinessProfile() async {
    try {
      isLoading.value = true;
      final response = await _apiService.get(ApiRoute.getVendorBusiness);
      
      if (response.statusCode == 200 && response.data != null) {
        final data = response.data['data'] ?? response.data;
        businessLogo.value = data['logo'] ?? '';
        businessName.value = data['name'] ?? '';
      }
    } catch (e) {
      print('Error loading business profile: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void signOut() {
    VendorUser.clear();
    // TODO: clear tokens and navigate to auth
  }
}
