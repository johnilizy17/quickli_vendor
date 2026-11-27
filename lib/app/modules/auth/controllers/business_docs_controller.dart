import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../services/file_upload_service.dart';
import '../../../services/registration_api_service.dart';
import '../../../routes/app_pages.dart';
import '../../../store/registration_state_store.dart';

class BusinessDocsController extends GetxController {
  final _fileUploadService = FileUploadService();
  final _apiService = RegistrationApiService();

  // Store businessId
  final businessId = ''.obs;
  final outletId = ''.obs;
  final isCleanSheet = false.obs;
  
  // CAC Number controller
  final cacNumberController = TextEditingController();

  // Section statuses: 'not_started', 'in_progress', 'completed'
  final businessInfoStatus = 'not_started'.obs;
  final ownerVerificationStatus = 'not_started'.obs;
  final businessDocsStatus = 'not_started'.obs;
  final bankAccountStatus = 'not_started'.obs;

  // Progress tracking
  final completedSections = 0.obs;
  final progressPercentage = 0.obs;

  // Submission state
  final isSubmitting = false.obs;
  final canSubmit = false.obs;
  final isRefreshing = false.obs;

  // Observable fields for required documents (keeping for backward compatibility)
  final businessRegPath = ''.obs;
  final tinPath = ''.obs;
  final foodSafetyCertPath = ''.obs;
  final businessPermitPath = ''.obs;

  // File objects
  final businessRegFile = Rxn<File>();
  final tinFile = Rxn<File>();
  final foodSafetyCertFile = Rxn<File>();
  final businessPermitFile = Rxn<File>();

  // Additional documents
  final additionalDocs = <Map<String, dynamic>>[].obs;
  final isUploading = false.obs;

  @override
  void onInit() {
    super.onInit();
    _configureFlow();
    loadSavedData();
    calculateProgress();
  }

  void _configureFlow() {
    final args = Get.arguments;
    final store = RegistrationStateStore.to;
    final hasExplicitOutlet = args is Map && args.containsKey('outletId');
    final argOutletId = args is Map ? args['outletId']?.toString() : null;

    outletId.value = argOutletId ??
        (hasExplicitOutlet ? '' : store.selectedOutletId.value ?? '');
    isCleanSheet.value =
        (args is Map && args['cleanSheet'] == true) || store.cleanSheet.value;
  }
  
  @override
  void onReady() {
    super.onReady();
    // Refresh data when page becomes visible
    _checkVerificationStatus();
  }

  @override
  void onClose() {
    cacNumberController.dispose();
    super.onClose();
  }

  Future<void> loadSavedData() async {
    isRefreshing.value = true;
    print('[BusinessDocs] 🔄 Loading saved data...');
    
    // Check verification status
    await _checkVerificationStatus();
    
    isRefreshing.value = false;
    print('[BusinessDocs] ✅ Data refresh completed');
  }

  Future<void> _checkVerificationStatus() async {
    if (isCleanSheet.value) {
      businessId.value = '';
      businessInfoStatus.value = 'not_started';
      ownerVerificationStatus.value = 'not_started';
      businessDocsStatus.value = 'not_started';
      bankAccountStatus.value = 'not_started';
      calculateProgress();
      return;
    }

    try {
      print('[BusinessDocs] Fetching verification status...');
      final state = RegistrationStateStore.to;
      final business = await state.refresh();

      if (business == null) {
        print('[BusinessDocs] ⚠️ No business data in response');
        return;
      }

      print('[BusinessDocs] ✅ Business data loaded: ${state.businessId.value}');
      businessId.value = state.businessId.value;

      final stepsCompleted = state.stepsCompleted.toList();
      print('[BusinessDocs] Steps completed: $stepsCompleted');

      businessInfoStatus.value =
          state.hasBusinessInformation ? 'completed' : 'not_started';
      ownerVerificationStatus.value =
          state.hasOwnerVerification ? 'completed' : 'not_started';
      bankAccountStatus.value =
          state.hasBankInformation ? 'completed' : 'not_started';

      if (!state.hasKycUpload) {
        print('[BusinessDocs] ⚠️ kyc-upload step NOT in completed steps');
        businessDocsStatus.value = 'not_started';
        calculateProgress();
        return;
      }

      final documents = business['documents'];
      bool hasTin = false;
      bool hasCacNumber = false;
      if (documents is Map) {
        final tinValue = documents['tin']?.toString();
        final cacValue = documents['cacNumber']?.toString();
        hasTin = tinValue != null && tinValue.isNotEmpty && tinValue != 'null';
        hasCacNumber =
            cacValue != null && cacValue.isNotEmpty && cacValue != 'null';
      }

      print('[BusinessDocs] Final Check - Has TIN: $hasTin, Has CAC Number: $hasCacNumber');
      businessDocsStatus.value =
          (hasTin || hasCacNumber) ? 'completed' : 'not_started';
    } catch (e) {
      print('[BusinessDocs] ❌ Error checking verification status: $e');
    }

    calculateProgress();
  }

  void calculateProgress() {
    int completed = 0;
    
    if (businessInfoStatus.value == 'completed') completed++;
    if (ownerVerificationStatus.value == 'completed') completed++;
    if (businessDocsStatus.value == 'completed') completed++;
    if (bankAccountStatus.value == 'completed') completed++;
    
    completedSections.value = completed;
    progressPercentage.value = ((completed / 4) * 100).round();
    
    // Enable submit when all 4 sections are completed
    canSubmit.value = completed == 4;
  }

  Future<void> uploadBusinessReg() async {
    final file = await _fileUploadService.pickDocument();
    if (file != null) {
      if (_fileUploadService.validateFileSize(file, maxSizeMB: 10)) {
        businessRegFile.value = file;
        businessRegPath.value = file.path;
        Get.snackbar(
          'Success',
          'Business registration document selected',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    }
  }

  Future<void> uploadTin() async {
    final file = await _fileUploadService.pickDocument();
    if (file != null) {
      if (_fileUploadService.validateFileSize(file, maxSizeMB: 10)) {
        tinFile.value = file;
        tinPath.value = file.path;
        Get.snackbar(
          'Success',
          'TIN document selected',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    }
  }

  Future<void> uploadFoodSafetyCert() async {
    final file = await _fileUploadService.pickDocument();
    if (file != null) {
      if (_fileUploadService.validateFileSize(file, maxSizeMB: 10)) {
        foodSafetyCertFile.value = file;
        foodSafetyCertPath.value = file.path;
        Get.snackbar(
          'Success',
          'Food safety certificate selected',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    }
  }

  Future<void> uploadBusinessPermit() async {
    final file = await _fileUploadService.pickDocument();
    if (file != null) {
      if (_fileUploadService.validateFileSize(file, maxSizeMB: 10)) {
        businessPermitFile.value = file;
        businessPermitPath.value = file.path;
        Get.snackbar(
          'Success',
          'Business permit selected',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    }
  }

  Future<void> addAdditionalDoc() async {
    final file = await _fileUploadService.pickDocument();
    if (file != null) {
      if (_fileUploadService.validateFileSize(file, maxSizeMB: 10)) {
        final fileName = file.path.split('/').last;
        final doc = {
          'name': fileName,
          'file': file,
          'path': file.path,
        };
        additionalDocs.add(doc);
        Get.snackbar(
          'Success',
          'Additional document added',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    }
  }

  void removeAdditionalDoc(Map<String, dynamic> doc) {
    additionalDocs.remove(doc);
  }

  Future<void> saveDocuments() async {
    // Validate required documents
    if (businessRegFile.value == null || tinFile.value == null) {
      Get.snackbar(
        'Error',
        'Please upload all required documents',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    try {
      Get.dialog(
        Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );

      isUploading.value = true;

      // Upload required documents
      final businessRegUrl = await _apiService.uploadFile(
        businessRegFile.value!,
        folder: 'documents/business_reg',
      );
      final tinUrl = await _apiService.uploadFile(
        tinFile.value!,
        folder: 'documents/tin',
      );

      // Note: foodSafety and businessPermit can be uploaded later if needed
      // For now, we only use CAC certificate and TIN for KYC

      isUploading.value = false;

      if (businessRegUrl == null || tinUrl == null) {
        throw Exception('Failed to upload required documents');
      }

      // Validate CAC number
      if (cacNumberController.text.trim().isEmpty) {
        Get.back(); // Close loading dialog
        Get.snackbar(
          'Error',
          'Please enter CAC registration number',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      // Prepare data for KYC details
      final data = {
        'businessId': businessId.value,
        'documents': {
          'cacCertificateUrl': businessRegUrl,
          'cacNumber': cacNumberController.text.trim(),
          'tin': tinUrl,
        },
      };

      // Save KYC documents via setupKycDetails endpoint
      final response = await _apiService.setupKycDetails(data);

      Get.back(); // Close loading dialog

      if (response != null) {
        businessDocsStatus.value = 'completed';
        
        // Mark step as complete
        await _apiService.updateVerificationStep({
          'businessId': businessId.value,
          'step': 'kyc-upload',
        });
        
        calculateProgress();
        
        Get.back(); // Go back to registration screen
        Get.snackbar(
          'Success',
          'Business documents saved successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      } else {
        Get.snackbar(
          'Error',
          'Failed to save business documents',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      isUploading.value = false;
      Get.back(); // Close loading dialog
      Get.snackbar(
        'Error',
        'Failed to save business documents: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> submitApplication() async {
    print('[BusinessDocs] ========== RETURNING TO REGISTRATION ==========');
    print('[BusinessDocs] completedSections: ${completedSections.value}/4');
    print('[BusinessDocs] canSubmit: ${canSubmit.value}');
    print('[BusinessDocs] Current route: ${Get.currentRoute}');
    
    try {
      // Use offNamed to replace current route - most reliable for this use case
      print('[BusinessDocs] Navigating with Get.offNamed()...');
      await Get.offNamed(Routes.BUSINESS_REGISTRATION);
      
      print('[BusinessDocs] Navigation command sent');
      print('[BusinessDocs] New route should be: ${Get.currentRoute}');
      
      // Show appropriate message based on completion
      await Future.delayed(Duration(milliseconds: 300));
      
      if (completedSections.value == 4) {
        print('[BusinessDocs] ✅ All 4 sections complete!');
        Get.snackbar(
          'Success',
          'All sections completed! You can now submit your application.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: Duration(seconds: 3),
        );
      } else {
        print('[BusinessDocs] ℹ️ ${completedSections.value}/4 sections complete');
        Get.snackbar(
          'Progress Saved',
          'Complete remaining sections to submit your application.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.blue,
          colorText: Colors.white,
          duration: Duration(seconds: 3),
        );
      }
      
      print('[BusinessDocs] ========== NAVIGATION COMPLETE ==========');
    } catch (e, stackTrace) {
      print('[BusinessDocs] ❌ Navigation Error: $e');
      print('[BusinessDocs] Stack: $stackTrace');
      Get.snackbar(
        'Error',
        'Navigation failed: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }
}
