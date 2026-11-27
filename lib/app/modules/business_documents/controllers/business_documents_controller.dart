import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../services/file_upload_service.dart';
import '../../../services/registration_api_service.dart';
import '../../auth/controllers/business_info_controller.dart';

class BusinessDocumentsController extends GetxController {
  final _fileUploadService = FileUploadService();
  final _apiService = RegistrationApiService();

  // Store businessId
  final businessId = ''.obs;

  // Company registration status
  final isRegisteredCompany = true.obs; // Default to registered

  // Controllers
  final cacNumberController = TextEditingController();
  final tinController = TextEditingController();

  // Observable fields for document uploads
  final cacCertificatePath = ''.obs;
  final tinCertificatePath = ''.obs;
  final cacCertificateFile = Rxn<File>();
  final tinCertificateFile = Rxn<File>();
  final isUploading = false.obs;

  // Validation
  final cacNumberError = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadSavedData();

    // Add listener to validate RC/BN number in real-time
    cacNumberController.addListener(_validateCacNumber);
  }

  @override
  void onClose() {
    cacNumberController.dispose();
    tinController.dispose();
    super.onClose();
  }

  void _validateCacNumber() {
    final value = cacNumberController.text.trim().toUpperCase();

    if (value.isEmpty) {
      cacNumberError.value = '';
      return;
    }

    // RC/BN Number validation: Must be RC or BN followed by 6-7 digits
    final rcBnPattern = RegExp(r'^(RC|BN)\d{6,7}$');

    if (!rcBnPattern.hasMatch(value)) {
      cacNumberError.value =
          'Invalid format. Use RC or BN followed by 6-7 digits (e.g., RC123456)';
    } else {
      cacNumberError.value = '';
    }
  }

  // Input formatter for RC/BN number
  List<TextInputFormatter> getCacNumberFormatters() {
    return [
      // Only allow uppercase letters (R, C, B, N) and digits
      FilteringTextInputFormatter.allow(RegExp(r'[RCBN0-9]')),
      // Uppercase transformation
      TextInputFormatter.withFunction((oldValue, newValue) {
        return TextEditingValue(
          text: newValue.text.toUpperCase(),
          selection: newValue.selection,
        );
      }),
      // Maximum length: RC/BN (2) + 7 digits = 9 characters
      LengthLimitingTextInputFormatter(9),
    ];
  }

  Future<void> loadSavedData() async {
    // Try to get businessId from BusinessInfoController first
    try {
      final businessInfoController = Get.find<BusinessInfoController>();
      if (businessInfoController.businessId.value.isNotEmpty) {
        businessId.value = businessInfoController.businessId.value;
        print(
          '[BUSINESS DOCUMENTS] Loaded businessId from BusinessInfoController: ${businessId.value}',
        );
      }
    } catch (e) {
      print(
        '[BUSINESS DOCUMENTS] BusinessInfoController not found, trying API...',
      );
    }

    // Get vendor business from API to load all data
    try {
      final response = await _apiService.getVendorBusiness();
      print('[BUSINESS DOCUMENTS] API Response: $response');

      if (response != null) {
        // Handle both response formats: { data: { _id: ... } } or { _id: ... }
        final business = response['data'] ?? response;

        // Load businessId if not already loaded
        if (businessId.value.isEmpty) {
          if (business['_id'] != null) {
            businessId.value = business['_id'];
            print(
              '[BUSINESS DOCUMENTS] Loaded businessId from API: ${businessId.value}',
            );
          } else if (business['id'] != null) {
            businessId.value = business['id'];
            print(
              '[BUSINESS DOCUMENTS] Loaded businessId from API (id field): ${businessId.value}',
            );
          }
        }

        // Load saved business documents data if it exists
        if (business['documents'] != null) {
          final documents = business['documents'];
          print('[BUSINESS DOCUMENTS] Loading saved documents data...');

          // Load company registration status
          if (documents['isRegisteredCompany'] != null) {
            isRegisteredCompany.value =
                documents['isRegisteredCompany'] == true;
            print(
              '[BUSINESS DOCUMENTS] ✅ Is Registered Company: ${isRegisteredCompany.value}',
            );
          }

          // Load CAC Number (RC/BN)
          if (documents['cacNumber'] != null &&
              documents['cacNumber'].toString().isNotEmpty) {
            cacNumberController.text = documents['cacNumber'];
            print(
              '[BUSINESS DOCUMENTS] ✅ CAC Number: ${documents['cacNumber']}',
            );
          }

          // Load TIN
          if (documents['tin'] != null &&
              documents['tin'].toString().isNotEmpty) {
            tinController.text = documents['tin'];
            print('[BUSINESS DOCUMENTS] ✅ TIN: ${documents['tin']}');
          }

          // Load CAC Certificate URL if exists
          if (documents['cacCertificateUrl'] != null &&
              documents['cacCertificateUrl'].toString().isNotEmpty) {
            cacCertificatePath.value = documents['cacCertificateUrl'];
            print(
              '[BUSINESS DOCUMENTS] ✅ CAC Certificate URL: ${documents['cacCertificateUrl']}',
            );
          }

          // Load TIN Certificate URL if exists
          if (documents['tinCertificateUrl'] != null &&
              documents['tinCertificateUrl'].toString().isNotEmpty) {
            tinCertificatePath.value = documents['tinCertificateUrl'];
            print(
              '[BUSINESS DOCUMENTS] ✅ TIN Certificate URL: ${documents['tinCertificateUrl']}',
            );
          }
        } else {
          print('[BUSINESS DOCUMENTS] ⚠️ No documents object in business data');
        }
      } else {
        print('[BUSINESS DOCUMENTS] ⚠️ API returned null response');
      }
    } catch (e) {
      print('[BUSINESS DOCUMENTS] ❌ Error loading saved data: $e');
    }
  }

  Future<void> pickCacCertificateFromGallery() async {
    final file = await _fileUploadService.pickImageFromGallery(crop: false);
    if (file != null) {
      if (_fileUploadService.validateFileSize(file, maxSizeMB: 15)) {
        cacCertificateFile.value = file;
        cacCertificatePath.value = file.path;
        Get.snackbar(
          'Success',
          'CAC Certificate selected successfully',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    }
  }

  Future<void> takeCacCertificatePhoto() async {
    final file = await _fileUploadService.takePhoto(crop: false);
    if (file != null) {
      if (_fileUploadService.validateFileSize(file, maxSizeMB: 15)) {
        cacCertificateFile.value = file;
        cacCertificatePath.value = file.path;
        Get.snackbar(
          'Success',
          'CAC Certificate captured successfully',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    }
  }

  void previewCacCertificate() {
    if (cacCertificateFile.value != null) {
      // Preview local file
      _showImagePreview(cacCertificateFile.value!.path, isLocal: true);
    } else if (cacCertificatePath.value.isNotEmpty) {
      // Preview from URL
      _showImagePreview(cacCertificatePath.value, isLocal: false);
    }
  }

  void _showImagePreview(String path, {required bool isLocal}) {
    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.zero,
        alignment: Alignment.bottomCenter,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header with close button
              Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Document preview',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Get.back(),
                      child: Icon(Icons.close, size: 24, color: Colors.black54),
                    ),
                  ],
                ),
              ),

              Divider(height: 1, color: Colors.grey.shade200),

              // File info card
              Container(
                margin: EdgeInsets.all(16),
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.picture_as_pdf,
                        color: Colors.red,
                        size: 24,
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            path.split('/').last,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 2),
                          Text(
                            cacCertificateFile.value != null
                                ? '${(cacCertificateFile.value!.lengthSync() / (1024 * 1024)).toStringAsFixed(1)} MB'
                                : 'Uploaded',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Document preview
              Container(
                constraints: BoxConstraints(maxHeight: Get.height * 0.5),
                margin: EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: isLocal
                      ? Image.file(File(path), fit: BoxFit.contain)
                      : Image.network(
                          path,
                          fit: BoxFit.contain,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Center(
                              child: Padding(
                                padding: EdgeInsets.all(50),
                                child: CircularProgressIndicator(
                                  value:
                                      loadingProgress.expectedTotalBytes != null
                                      ? loadingProgress.cumulativeBytesLoaded /
                                            loadingProgress.expectedTotalBytes!
                                      : null,
                                ),
                              ),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              padding: EdgeInsets.all(50),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.error_outline,
                                    size: 48,
                                    color: Colors.red,
                                  ),
                                  SizedBox(height: 16),
                                  Text(
                                    'Failed to load document',
                                    style: TextStyle(color: Colors.red),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ),

              SizedBox(height: 16),

              // Continue button
              Padding(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: SafeArea(
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Get.back(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF7C6EEE),
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        'Continue',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> submitBusinessDocuments() async {
    print('[BUSINESS DOCUMENTS] ========== SUBMIT STARTED ==========');
    try {
      isUploading.value = true;

      // Ensure businessId is loaded
      if (businessId.value.isEmpty) {
        print('[BUSINESS DOCUMENTS] Business ID empty, loading...');
        await loadSavedData();

        if (businessId.value.isEmpty) {
          throw Exception(
            'Business ID not found. Please complete business information first.',
          );
        }
      }

      print('[BUSINESS DOCUMENTS] Using businessId: ${businessId.value}');
      print(
        '[BUSINESS DOCUMENTS] Is Registered Company: ${isRegisteredCompany.value}',
      );

      // Validate inputs based on company type
      if (isRegisteredCompany.value) {
        // For registered companies: RC/BN Number and TIN are required
        final hasCacNumber = cacNumberController.text.trim().isNotEmpty;
        final hasTin = tinController.text.trim().isNotEmpty;

        print('[BUSINESS DOCUMENTS] Has CAC Number: $hasCacNumber');
        print('[BUSINESS DOCUMENTS] Has TIN: $hasTin');

        if (!hasCacNumber && !hasTin) {
          isUploading.value = false;
          Get.snackbar(
            'Validation Error',
            'Please provide at least TIN or RC/BN Number',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.orange,
            colorText: Colors.white,
          );
          return;
        }

        // Validate RC/BN format if provided
        if (hasCacNumber) {
          final cacValue = cacNumberController.text.trim().toUpperCase();
          final rcBnPattern = RegExp(r'^(RC|BN)\d{6,7}$');

          if (!rcBnPattern.hasMatch(cacValue)) {
            isUploading.value = false;
            Get.snackbar(
              'Validation Error',
              'Invalid RC/BN Number format. Must be RC or BN followed by 6-7 digits (e.g., RC123456)',
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.orange,
              colorText: Colors.white,
            );
            return;
          }
        }
      } else {
        // For non-registered companies: At least TIN should be provided
        final hasTin = tinController.text.trim().isNotEmpty;
        print('[BUSINESS DOCUMENTS] Has TIN: $hasTin');

        if (!hasTin) {
          isUploading.value = false;
          Get.snackbar(
            'Validation Error',
            'Please provide your TIN',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.orange,
            colorText: Colors.white,
          );
          return;
        }
      }

      print('[BUSINESS DOCUMENTS] Validation passed ✅');

      // If RC/BN Number is provided, CAC Certificate is required (only for registered companies)
      if (isRegisteredCompany.value &&
          cacNumberController.text.trim().isNotEmpty &&
          cacCertificateFile.value == null &&
          cacCertificatePath.value.isEmpty) {
        isUploading.value = false;
        Get.snackbar(
          'Validation Error',
          'CAC Certificate document is required when RC/BN Number is provided',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
        return;
      }

      print('[BUSINESS DOCUMENTS] File validation passed ✅');

      // Upload CAC Certificate if provided
      String? cacUrl;
      if (cacCertificateFile.value != null) {
        print('[BUSINESS DOCUMENTS] Uploading CAC Certificate...');
        cacUrl = await _apiService.uploadFile(
          cacCertificateFile.value!,
          folder: 'documents/cac_certificate',
        );

        if (cacUrl == null) {
          throw Exception('Failed to upload CAC Certificate');
        }
        print('[BUSINESS DOCUMENTS] ✅ CAC Certificate uploaded: $cacUrl');
      }

      // Upload TIN Certificate if provided
      String? tinUrl;
      if (tinCertificateFile.value != null) {
        print('[BUSINESS DOCUMENTS] Uploading TIN Certificate...');
        tinUrl = await _apiService.uploadFile(
          tinCertificateFile.value!,
          folder: 'documents/tin_certificate',
        );

        if (tinUrl != null) {
          print('[BUSINESS DOCUMENTS] ✅ TIN Certificate uploaded: $tinUrl');
        }
      }

      print('[BUSINESS DOCUMENTS] ✅ All file uploads completed');

      // Prepare data for KYC details
      final documentsData = <String, dynamic>{
        'isRegisteredCompany': isRegisteredCompany.value,
      };

      // Add CAC Certificate and number if provided (only for registered companies)
      if (isRegisteredCompany.value) {
        // For registered companies, include CAC fields
        documentsData['cacNumber'] = cacNumberController.text.trim().isNotEmpty
            ? cacNumberController.text.trim()
            : null;

        // Add CAC Certificate URL (either newly uploaded or existing)
        if (cacUrl != null) {
          documentsData['cacCertificateUrl'] = cacUrl;
        } else if (cacCertificatePath.value.isNotEmpty) {
          documentsData['cacCertificateUrl'] = cacCertificatePath.value;
        } else {
          documentsData['cacCertificateUrl'] = null;
        }
      } else {
        // For non-registered companies, explicitly set to null
        documentsData['cacNumber'] = null;
        documentsData['cacCertificateUrl'] = null;
      }

      // Add TIN and certificate if provided
      if (tinController.text.trim().isNotEmpty) {
        documentsData['tin'] = tinController.text.trim();
      }
      if (tinUrl != null) {
        documentsData['tinCertificateUrl'] = tinUrl;
      } else if (tinCertificatePath.value.isNotEmpty) {
        // Use existing URL if no new upload
        documentsData['tinCertificateUrl'] = tinCertificatePath.value;
      }

      final data = {'businessId': businessId.value, 'documents': documentsData};

      print('[BUSINESS DOCUMENTS] ========================================');
      print('[BUSINESS DOCUMENTS] SUBMITTING TO BACKEND:');
      print('[BUSINESS DOCUMENTS] Business ID: ${businessId.value}');
      print(
        '[BUSINESS DOCUMENTS] Is Registered Company: ${documentsData['isRegisteredCompany']}',
      );
      print('[BUSINESS DOCUMENTS] CAC Number: ${documentsData['cacNumber']}');
      print(
        '[BUSINESS DOCUMENTS] CAC Certificate URL: ${documentsData['cacCertificateUrl']}',
      );
      print('[BUSINESS DOCUMENTS] TIN: ${documentsData['tin']}');
      print(
        '[BUSINESS DOCUMENTS] TIN Certificate URL: ${documentsData['tinCertificateUrl']}',
      );
      print('[BUSINESS DOCUMENTS] Full payload: ${data.toString()}');
      print('[BUSINESS DOCUMENTS] ========================================');

      // Try approach 1: setupKycDetails endpoint
      print(
        '[BUSINESS DOCUMENTS] 📤 Attempt 1: /business/onboarding/setup-kyc-details',
      );
      var response = await _apiService.setupKycDetails(data);
      print('[BUSINESS DOCUMENTS] Response 1: $response');

      // If null or failed, try approach 2: business-documents endpoint
      if (response == null ||
          (response['data'] == null && response['success'] != true)) {
        print('[BUSINESS DOCUMENTS] 📤 Attempt 2: /vendors/business-documents');

        final altData = {
          'businessId': businessId.value,
          'isRegisteredCompany': documentsData['isRegisteredCompany'],
          'tin': documentsData['tin'],
          'cacNumber': documentsData['cacNumber'],
          'cacCertificateUrl': documentsData['cacCertificateUrl'],
          'tinCertificateUrl': documentsData['tinCertificateUrl'],
        };

        response = await _apiService.saveBusinessDocuments(altData);
        print('[BUSINESS DOCUMENTS] Response 2: $response');
      }

      // If still null, try approach 3: direct PATCH to business
      if (response == null ||
          (response['data'] == null && response['success'] != true)) {
        print(
          '[BUSINESS DOCUMENTS] 📤 Attempt 3: PATCH /business/{businessId}',
        );

        response = await _apiService.updateBusinessDocuments(
          businessId.value,
          documentsData,
        );
        print('[BUSINESS DOCUMENTS] Response 3: $response');
      }

      if (response != null) {
        print('[BUSINESS DOCUMENTS] ✅ API submission successful');

        // Mark step as complete
        try {
          print(
            '[BUSINESS DOCUMENTS] Marking verification step as complete...',
          );
          await _apiService.updateVerificationStep({
            'businessId': businessId.value,
            'step': 'kyc-upload',
          });
          print('[BUSINESS DOCUMENTS] ✅ Verification step marked complete');
        } catch (stepError) {
          print(
            '[BUSINESS DOCUMENTS] ⚠️ Failed to mark step complete (continuing anyway): $stepError',
          );
        }

        isUploading.value = false;
        print('[BUSINESS DOCUMENTS] Set isUploading to false');

        print('[BUSINESS DOCUMENTS] About to navigate back...');
        print('[BUSINESS DOCUMENTS] Current route: ${Get.currentRoute}');

        // Navigate back immediately
        Get.back();

        // Show success message AFTER navigation
        Get.snackbar(
          'Success',
          'Business documents submitted successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: Duration(seconds: 2),
        );

        print('[BUSINESS DOCUMENTS] ✅ Navigation completed');
        print('[BUSINESS DOCUMENTS] ========== SUBMIT COMPLETED ==========');
      } else {
        isUploading.value = false;
        print('[BUSINESS DOCUMENTS] ❌ API returned null response');
        throw Exception('API returned null response');
      }
    } catch (e, stackTrace) {
      isUploading.value = false;
      print('[BUSINESS DOCUMENTS] ========== SUBMIT FAILED ==========');
      print('[BUSINESS DOCUMENTS] ❌ Error: $e');
      print('[BUSINESS DOCUMENTS] Stack trace: $stackTrace');

      Get.snackbar(
        'Error',
        'Failed to submit business documents: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: Duration(seconds: 4),
      );
    }
  }
}
