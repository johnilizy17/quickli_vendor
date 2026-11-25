import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../services/api_service.dart';
import '../../../constants/api_route.dart';
import '../../../utils/app_logger.dart';
import '../../../models/vendor_user.dart';
import '../../../store/outlets_store.dart';
import '../../onboarding_completion/controllers/onboarding_completion_controller.dart';
import '../../home/controllers/home_controller.dart';

class OperatingHoursController extends GetxController {
  final _apiService = ApiService.to;

  // Observable for loading state
  final isLoading = false.obs;
  final businessId = ''.obs;
  final outletId = ''.obs;

  // Days of the week
  final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  final dayNames = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

  // Operating hours for each day
  final operatingHours = <String, Map<String, dynamic>>{}.obs;

  @override
  void onInit() {
    super.onInit();
    
    // Initialize with default hours
    for (var day in days) {
      operatingHours[day] = {
        'isOpen': day != 'Sun', // All days open except Sunday by default
        'openTime': '08:00 AM',
        'closeTime': '10:00 PM',
      };
    }
    
    // Load saved hours (this will get businessId and outletId from API)
    loadOperatingHours();
  }

  Future<void> loadOperatingHours() async {
    try {
      isLoading.value = true;
      appLog('[HOURS] ========== Loading operating hours ==========');
      
      // Get businessId from OutletsStore or VendorUser
      if (OutletsStore.to.businessId.value.isNotEmpty) {
        businessId.value = OutletsStore.to.businessId.value;
      } else if (VendorUser.businessId.value.isNotEmpty) {
        businessId.value = VendorUser.businessId.value;
      }
      
      appLog('[HOURS] Business ID: ${businessId.value}');
      
      // Refresh outlets if data is stale or empty
      if (OutletsStore.to.outlets.isEmpty || OutletsStore.to.isDataStale) {
        appLog('[HOURS] Fetching fresh outlets data...');
        await OutletsStore.to.refreshOutlets();
      }
      
      // Get HQ outlet from OutletsStore
      final hqOutlet = OutletsStore.to.hqOutlet;
      
      if (hqOutlet != null && hqOutlet.isNotEmpty) {
        appLog('[HOURS] Selected outlet: ${hqOutlet['name']} (isHq: ${hqOutlet['isHq']})');
        
        // Store outlet ID
        if (hqOutlet['_id'] != null) {
          outletId.value = hqOutlet['_id'];
          appLog('[HOURS] ✅ Outlet ID extracted: ${outletId.value}');
          
          // Store in VendorUser for future use
          VendorUser.outletId.value = outletId.value;
        } else {
          appLog('[HOURS] ❌ No _id in outlet data');
        }
        
        // Load openingHours if available
        if (hqOutlet['openingHours'] != null && hqOutlet['openingHours'] is List) {
          final hours = hqOutlet['openingHours'] as List;
          
          appLog('[HOURS] Found ${hours.length} opening hours entries');
          
          // Convert from array format to map format
          for (var hourEntry in hours) {
            final day = hourEntry['day'];
            final dayShort = _getDayShortForm(day);
            
            if (dayShort != null && days.contains(dayShort)) {
              operatingHours[dayShort] = {
                'isOpen': hourEntry['isOpen'] ?? true,
                'openTime': _formatTime(
                  _parseTime(
                    hourEntry['open'],
                    const TimeOfDay(hour: 8, minute: 0),
                  ),
                ),
                'closeTime': _formatTime(
                  _parseTime(
                    hourEntry['close'],
                    const TimeOfDay(hour: 22, minute: 0),
                  ),
                ),
              };
            }
          }
          
          operatingHours.refresh();
          appLog('[HOURS] ✅ Operating hours loaded successfully');
        } else {
          appLog('[HOURS] ℹ️ No operating hours found, using defaults');
        }
      } else {
        appLog('[HOURS] ⚠️ No HQ outlet found in OutletsStore');
      }
      
      appLog('[HOURS] Final IDs - Business: ${businessId.value}, Outlet: ${outletId.value}');
    } catch (e) {
      appLog('[HOURS] ❌ Error loading hours: $e');
    } finally {
      isLoading.value = false;
      appLog('[HOURS] ========== Load complete ==========');
    }
  }
  
  String? _getDayShortForm(String fullDay) {
    const dayMap = {
      'Monday': 'Mon',
      'Tuesday': 'Tue',
      'Wednesday': 'Wed',
      'Thursday': 'Thu',
      'Friday': 'Fri',
      'Saturday': 'Sat',
      'Sunday': 'Sun',
    };
    return dayMap[fullDay];
  }
  
  String _getDayFullForm(String shortDay) {
    const dayMap = {
      'Mon': 'Monday',
      'Tue': 'Tuesday',
      'Wed': 'Wednesday',
      'Thu': 'Thursday',
      'Fri': 'Friday',
      'Sat': 'Saturday',
      'Sun': 'Sunday',
    };
    return dayMap[shortDay] ?? shortDay;
  }

  void toggleDay(String day) {
    final currentState = operatingHours[day]!['isOpen'];
    operatingHours[day]!['isOpen'] = !currentState;
    operatingHours.refresh();
  }

  Future<void> selectOpenTime(BuildContext context, String day) async {
    final currentTime = _parseTime(operatingHours[day]!['openTime']);
    
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: currentTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            timePickerTheme: TimePickerThemeData(
              backgroundColor: Colors.white,
              hourMinuteShape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    
    if (picked != null) {
      operatingHours[day]!['openTime'] = _formatTime(picked);
      operatingHours.refresh();
    }
  }

  Future<void> selectCloseTime(BuildContext context, String day) async {
    final currentTime = _parseTime(operatingHours[day]!['closeTime']);
    
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: currentTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            timePickerTheme: TimePickerThemeData(
              backgroundColor: Colors.white,
              hourMinuteShape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    
    if (picked != null) {
      operatingHours[day]!['closeTime'] = _formatTime(picked);
      operatingHours.refresh();
    }
  }

  TimeOfDay _parseTime(
    Object? value, [
    TimeOfDay fallback = const TimeOfDay(hour: 8, minute: 0),
  ]) {
    final match = RegExp(
      r'^(\d{1,2}):(\d{2})(?::\d{2})?\s*(am|pm)?$',
      caseSensitive: false,
    ).firstMatch(value?.toString().trim() ?? '');

    if (match == null) return fallback;

    var hour = int.tryParse(match.group(1)!) ?? fallback.hour;
    final minute = int.tryParse(match.group(2)!) ?? fallback.minute;
    final period = match.group(3)?.toUpperCase();

    if (period == 'PM' && hour < 12) {
      hour += 12;
    } else if (period == 'AM' && hour == 12) {
      hour = 0;
    }

    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) {
      return fallback;
    }

    return TimeOfDay(hour: hour, minute: minute);
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  String _to24HourString(Object? value) {
    final time = _parseTime(value);
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  Future<void> saveOperatingHours() async {
    try {
      isLoading.value = true;

      appLog('[HOURS] ========== Saving operating hours ==========');
      appLog('[HOURS] Current IDs - Business: ${businessId.value}, Outlet: ${outletId.value}');
      
      // Try OutletsStore first, then VendorUser if IDs are missing
      if (businessId.value.isEmpty && OutletsStore.to.businessId.value.isNotEmpty) {
        businessId.value = OutletsStore.to.businessId.value;
        appLog('[HOURS] Got businessId from OutletsStore: ${businessId.value}');
      } else if (businessId.value.isEmpty && VendorUser.businessId.value.isNotEmpty) {
        businessId.value = VendorUser.businessId.value;
        appLog('[HOURS] Got businessId from VendorUser: ${businessId.value}');
      }
      
      if (outletId.value.isEmpty && OutletsStore.to.hqOutletId != null) {
        outletId.value = OutletsStore.to.hqOutletId!;
        appLog('[HOURS] Got outletId from OutletsStore: ${outletId.value}');
      } else if (outletId.value.isEmpty && VendorUser.outletId.value.isNotEmpty) {
        outletId.value = VendorUser.outletId.value;
        appLog('[HOURS] Got outletId from VendorUser: ${outletId.value}');
      }

      // Ensure we have both IDs
      if (businessId.value.isEmpty || outletId.value.isEmpty) {
        appLog('[HOURS] Missing IDs - businessId: ${businessId.value}, outletId: ${outletId.value}');
        appLog('[HOURS] Attempting to reload data...');
        
        // Try to reload the data
        await loadOperatingHours();
        
        appLog('[HOURS] After reload - Business: ${businessId.value}, Outlet: ${outletId.value}');
        
        if (businessId.value.isEmpty || outletId.value.isEmpty) {
          Get.snackbar(
            'Error',
            'Business or Outlet not found. Please try refreshing the page.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
          isLoading.value = false;
          return;
        }
      }

      // Convert to API format (array of day objects)
      final hoursArray = <Map<String, dynamic>>[];
      for (var day in days) {
        final dayFull = _getDayFullForm(day);
        hoursArray.add({
          'day': dayFull,
          'isOpen': operatingHours[day]!['isOpen'],
          'open': _to24HourString(operatingHours[day]!['openTime']),
          'close': _to24HourString(operatingHours[day]!['closeTime']),
        });
      }

      final url = '/business/${businessId.value}/outlets/${outletId.value}';
      appLog('[HOURS] Saving to URL: $url');
      appLog('[HOURS] Hours data: $hoursArray');
      
      final response = await _apiService.put(
        url,
        data: {
          'openingHours': hoursArray,
        },
      );

      appLog('[HOURS] Response status: ${response.statusCode}');
      appLog('[HOURS] Response data: ${response.data}');

      if (response.statusCode == 200) {
        appLog('[HOURS] ✅ Operating hours saved successfully');

        // Refresh OutletsStore to get updated data
        await OutletsStore.to.refreshOutlets();
        appLog('[HOURS] Refreshed OutletsStore');

        // Refresh the onboarding completion controller if it exists
        try {
          final onboardingController = Get.find<OnboardingCompletionController>();
          await onboardingController.refreshStatus();
          appLog('[HOURS] Refreshed onboarding controller');
        } catch (e) {
          appLog('[HOURS] Onboarding controller not found, skipping refresh');
        }

        // Refresh the home controller if it exists
        try {
          final homeController = Get.find<HomeController>();
          await homeController.fetchDashboardData();
          appLog('[HOURS] Refreshed home controller');
        } catch (e) {
          appLog('[HOURS] Home controller not found, skipping refresh');
        }

        Get.snackbar(
          'Success',
          'Operating hours updated successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );

        // Go back
        Get.back();
      } else {
        throw Exception('Failed to save hours: ${response.statusCode}');
      }
    } catch (e) {
      appLog('[HOURS] ❌ Error saving hours: $e');
      Get.snackbar(
        'Error',
        'Failed to save operating hours. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
      appLog('[HOURS] ========== Save complete ==========');
    }
  }
}
