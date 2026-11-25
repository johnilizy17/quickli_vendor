import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../constants/color_constant.dart';
import '../controllers/select_location_controller.dart';

class SelectLocationView extends GetView<SelectLocationController> {
  const SelectLocationView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: ColorConstant.samantic),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Select Branch Location',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: ColorConstant.samantic,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: Obx(() => Stack(
              children: [
                GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: LatLng(controller.lat, controller.lng),
                    zoom: 16,
                  ),
                  onMapCreated: controller.onMapCreated,
                  onTap: controller.onMapTap,
                  markers: controller.markers,
                  myLocationEnabled: true,
                  myLocationButtonEnabled: false,
                  zoomControlsEnabled: false,
                  mapType: MapType.normal,
                ),
                Positioned(
                  top: 12.h,
                  right: 12.w,
                  child: Material(
                    elevation: 2,
                    borderRadius: BorderRadius.circular(8.r),
                    child: InkWell(
                      onTap: controller.getCurrentLocation,
                      borderRadius: BorderRadius.circular(8.r),
                      child: Container(
                        width: 40.w,
                        height: 40.w,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: controller.isLocating.value
                            ? Center(
                                child: SizedBox(
                                  width: 20.w,
                                  height: 20.w,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      ColorConstant.brandColor,
                                    ),
                                  ),
                                ),
                              )
                            : Icon(
                                Icons.my_location,
                                size: 20.sp,
                                color: ColorConstant.brandColor,
                              ),
                      ),
                    ),
                  ),
                ),
              ],
            )),
          ),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(20.w),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.location_on,
                      size: 20.sp,
                      color: ColorConstant.brandColor,
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Obx(() => Text(
                        controller.isResolvingAddress.value
                            ? 'Finding address...'
                            : (controller.address.value.isEmpty
                                ? 'Lat: ${controller.lat.toStringAsFixed(4)}, Lng: ${controller.lng.toStringAsFixed(4)}'
                                : controller.address.value),
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: ColorConstant.samantic,
                          fontWeight: FontWeight.w600,
                        ),
                      )),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                Text(
                  'Tap the map to move the pin to the exact branch entrance',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: ColorConstant.grey,
                  ),
                ),
                SizedBox(height: 16.h),
                Obx(() => SizedBox(
                  width: double.infinity,
                  height: 52.h,
                  child: ElevatedButton(
                    onPressed: controller.isResolvingAddress.value
                        ? null
                        : controller.confirm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ColorConstant.brandColor,
                      disabledBackgroundColor:
                          ColorConstant.brandColor.withValues(alpha: 0.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      elevation: 0,
                    ),
                    child: controller.isResolvingAddress.value
                        ? SizedBox(
                            width: 20.w,
                            height: 20.w,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : Text(
                            'Use This Location',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                  ),
                )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
