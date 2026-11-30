import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:quickli_vendor/app/constants/color_constant.dart';
import '../../../store/activity_log_store.dart';
import '../../../models/vendor_user.dart';

class ActivityLogView extends StatefulWidget {
  const ActivityLogView({Key? key}) : super(key: key);

  @override
  State<ActivityLogView> createState() => _ActivityLogViewState();
}

class _ActivityLogViewState extends State<ActivityLogView> {
  final ActivityLogStore _store = Get.put(ActivityLogStore());
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadActivityLogs();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      _loadMore();
    }
  }

  Future<void> _loadActivityLogs() async {
    final businessId = VendorUser.businessId.value;
    if (businessId.isNotEmpty) {
      await _store.fetchActivityLogs(businessId: businessId);
    }
  }

  Future<void> _loadMore() async {
    final businessId = VendorUser.businessId.value;
    if (businessId.isNotEmpty) {
      await _store.loadMore(businessId);
    }
  }

  Future<void> _onRefresh() async {
    final businessId = VendorUser.businessId.value;
    if (businessId.isNotEmpty) {
      await _store.refreshLogs(businessId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, size: 20.sp, color: Colors.black),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Activity Log',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Column(
        children: [
          // Filter chips
          Container(
            color: Colors.white,
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip('All'),
                  SizedBox(width: 8.w),
                  _buildFilterChip('Staff'),
                  SizedBox(width: 8.w),
                  _buildFilterChip('Orders'),
                  SizedBox(width: 8.w),
                  _buildFilterChip('Products'),
                  SizedBox(width: 8.w),
                  _buildFilterChip('Inventory'),
                  SizedBox(width: 8.w),
                  _buildFilterChip('PC'),
                ],
              ),
            ),
          ),
          
          Divider(height: 1, color: Colors.grey[200]),
          
          // Activity list
          Expanded(
            child: Obx(
              () {
                if (_store.isLoading.value && _store.activityLogs.isEmpty) {
                  return Center(child: CircularProgressIndicator());
                }

                if (_store.error.value.isNotEmpty && _store.activityLogs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline, size: 64.sp, color: Colors.red[300]),
                        SizedBox(height: 16.h),
                        Text(
                          _store.error.value,
                          style: TextStyle(fontSize: 16.sp, color: Colors.grey[600]),
                        ),
                        SizedBox(height: 16.h),
                        ElevatedButton(
                          onPressed: _loadActivityLogs,
                          child: Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                final logs = _store.filteredLogs;

                if (logs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.history, size: 64.sp, color: Colors.grey[300]),
                        SizedBox(height: 16.h),
                        Text(
                          'No activity yet',
                          style: TextStyle(
                            fontSize: 16.sp,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  );
                }
                
                return RefreshIndicator(
                  onRefresh: _onRefresh,
                  child: ListView.separated(
                    controller: _scrollController,
                    padding: EdgeInsets.all(16.w),
                    itemCount: logs.length + (_store.hasNextPage.value ? 1 : 0),
                    separatorBuilder: (context, index) => SizedBox(height: 12.h),
                    itemBuilder: (context, index) {
                      if (index >= logs.length) {
                        return Center(
                          child: Padding(
                            padding: EdgeInsets.all(16.h),
                            child: CircularProgressIndicator(),
                          ),
                        );
                      }
                      
                      final activity = logs[index];
                      return _buildActivityCard(activity);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    return Obx(
      () {
        final isSelected = _store.selectedCategory.value == label;
        return GestureDetector(
          onTap: () {
            _store.setCategory(label);
            _loadActivityLogs();
          },
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: isSelected ? ColorConstant.gradientEnd : Colors.grey[100],
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(
                color: isSelected ? ColorConstant.gradientEnd : Colors.transparent,
              ),
            ),
            child: Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.grey[700],
                fontSize: 14.sp,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildActivityCard(ActivityLogItem activity) {
    return InkWell(
      onTap: () => Get.toNamed('/activity-detail', arguments: activity.id),
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: Colors.grey[200]!, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title and timestamp
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    activity.action,
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                ),
                SizedBox(width: 8.w),
                Text(
                  activity.timestamp,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
            SizedBox(height: 6.h),
            
            // User info
            Text(
              '${activity.userName} · ${activity.userRole} · ${activity.branchName}',
              style: TextStyle(
                fontSize: 13.sp,
                color: Colors.grey[600],
              ),
            ),
            
            // Old value → New value
            if (activity.oldValue != null && activity.newValue != null) ...[
              SizedBox(height: 12.h),
              Row(
                children: [
                  Text(
                    activity.oldValue!,
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: Colors.grey[600],
                      decoration: TextDecoration.lineThrough,
                      decorationColor: Colors.grey[400],
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8.w),
                    child: Icon(
                      Icons.arrow_forward,
                      size: 16.sp,
                      color: Colors.grey[400],
                    ),
                  ),
                  Text(
                    activity.newValue!,
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: ColorConstant.gradientEnd,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
