import 'package:get/get.dart';
import '../services/api_service.dart';
import '../constants/api_route.dart';

class ActivityLogStore extends GetxController {
  final ApiService _apiService = ApiService.to;

  final RxList<ActivityLogItem> activityLogs = <ActivityLogItem>[].obs;
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;
  final RxString selectedCategory = 'All'.obs;
  final RxInt currentPage = 1.obs;
  final RxInt totalPages = 1.obs;
  final RxInt totalItems = 0.obs;
  final RxBool hasNextPage = false.obs;
  final RxBool hasPrevPage = false.obs;

  List<ActivityLogItem> get filteredLogs {
    if (selectedCategory.value == 'All') {
      return activityLogs;
    }
    return activityLogs
        .where((log) => log.category == selectedCategory.value.toLowerCase())
        .toList();
  }

  void setCategory(String category) {
    selectedCategory.value = category;
    currentPage.value = 1;
  }

  Future<void> fetchActivityLogs({String? businessId, bool loadMore = false}) async {
    if (!loadMore) {
      isLoading.value = true;
      error.value = '';
    }

    try {
      final category = selectedCategory.value == 'All' ? 'all' : selectedCategory.value.toLowerCase();
      
      final response = await _apiService.get(
        '${ApiRoute.vendorActivityLogs}/business/$businessId',
        queryParameters: {
          'category': category,
          'page': currentPage.value,
          'limit': 20,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data['data'] as List;
        final logs = data.map((item) => ActivityLogItem.fromJson(item)).toList();
        
        if (loadMore) {
          activityLogs.addAll(logs);
        } else {
          activityLogs.value = logs;
        }

        // Update pagination
        final pagination = response.data['pagination'];
        totalPages.value = pagination['pages'] ?? 1;
        totalItems.value = pagination['total'] ?? 0;
        hasNextPage.value = pagination['hasNextPage'] ?? false;
        hasPrevPage.value = pagination['hasPrevPage'] ?? false;
        
        error.value = '';
      } else {
        error.value = response.data['message'] ?? 'Failed to fetch activity logs';
      }
    } catch (e) {
      error.value = 'An error occurred: $e';
      print('Error fetching activity logs: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadMore(String businessId) async {
    if (!hasNextPage.value || isLoading.value) return;
    
    currentPage.value++;
    await fetchActivityLogs(businessId: businessId, loadMore: true);
  }

  Future<void> refreshLogs(String businessId) async {
    currentPage.value = 1;
    await fetchActivityLogs(businessId: businessId);
  }

  Future<ActivityLogItem?> getActivityLogById(String id) async {
    try {
      final response = await _apiService.get('${ApiRoute.vendorActivityLogs}/$id');

      if (response.statusCode == 200) {
        return ActivityLogItem.fromJson(response.data['data']);
      }
    } catch (e) {
      print('Error fetching activity log: $e');
    }
    return null;
  }

  Future<bool> logActivity({
    required String businessId,
    required String userId,
    required String userName,
    required String userRole,
    required String branchName,
    required String action,
    required String category,
    required String event,
    String? branchId,
    String? oldValue,
    String? newValue,
    String? entityType,
    String? entityId,
    String? entityName,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final response = await _apiService.post(
        ApiRoute.vendorActivityLogs,
        data: {
          'businessId': businessId,
          'userId': userId,
          'userName': userName,
          'userRole': userRole,
          'branchId': branchId,
          'branchName': branchName,
          'action': action,
          'category': category,
          'event': event,
          'oldValue': oldValue,
          'newValue': newValue,
          'entityType': entityType,
          'entityId': entityId,
          'entityName': entityName,
          'metadata': metadata,
        },
      );

      return response.statusCode == 201;
    } catch (e) {
      print('Error logging activity: $e');
      return false;
    }
  }

  void clearLogs() {
    activityLogs.clear();
    currentPage.value = 1;
    error.value = '';
  }
}

class ActivityLogItem {
  final String id;
  final String businessId;
  final String userId;
  final String userName;
  final String userRole;
  final String? branchId;
  final String branchName;
  final String action;
  final String category;
  final String event;
  final String? oldValue;
  final String? newValue;
  final String? entityType;
  final String? entityId;
  final String? entityName;
  final Map<String, dynamic>? metadata;
  final DateTime createdAt;

  ActivityLogItem({
    required this.id,
    required this.businessId,
    required this.userId,
    required this.userName,
    required this.userRole,
    this.branchId,
    required this.branchName,
    required this.action,
    required this.category,
    required this.event,
    this.oldValue,
    this.newValue,
    this.entityType,
    this.entityId,
    this.entityName,
    this.metadata,
    required this.createdAt,
  });

  factory ActivityLogItem.fromJson(Map<String, dynamic> json) {
    return ActivityLogItem(
      id: json['_id'] ?? '',
      businessId: json['businessId'] ?? '',
      userId: json['userId'] ?? '',
      userName: json['userName'] ?? '',
      userRole: json['userRole'] ?? '',
      branchId: json['branchId'],
      branchName: json['branchName'] ?? '',
      action: json['action'] ?? '',
      category: json['category'] ?? '',
      event: json['event'] ?? '',
      oldValue: json['oldValue'],
      newValue: json['newValue'],
      entityType: json['entityType'],
      entityId: json['entityId'],
      entityName: json['entityName'],
      metadata: json['metadata'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  String get timestamp {
    final now = DateTime.now();
    final difference = now.difference(createdAt);

    if (difference.inSeconds < 60) {
      return 'Now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} min ago';
    } else if (difference.inHours < 24) {
      if (difference.inHours == 1) {
        return '1 hr ago';
      } else {
        return '${difference.inHours} hrs ago';
      }
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      // Format as HH:MM
      final hour = createdAt.hour.toString().padLeft(2, '0');
      final minute = createdAt.minute.toString().padLeft(2, '0');
      return '$hour:$minute';
    }
  }
}
