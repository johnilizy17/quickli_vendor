import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import '../../../constants/color_constant.dart';
import '../../../constants/image_constant.dart';
import '../../../models/place_suggestion.dart';
import '../controllers/business_info_controller.dart';

class BusinessAddressStepView extends GetView<BusinessInfoController> {
  const BusinessAddressStepView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstant.white,
      body: Column(
        children: [
          // Header with SafeArea
          SafeArea(
            child: Padding(
              padding: EdgeInsets.only(left: 20.w, right: 20.w, top: 20.h, bottom: 8.h),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Get.back(),
                    child: Icon(
                      Icons.arrow_back_ios,
                      size: 20.sp,
                      color: ColorConstant.samantic,
                    ),
                  ),
                  SizedBox(width: 16.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Business information',
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w700,
                            color: ColorConstant.samantic,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          'Tell customers about your business',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: ColorConstant.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 8.h),
                  
                  // Title
                  Text(
                    'Where is your main business located?',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: ColorConstant.samantic,
                    ),
                  ),
                  SizedBox(height: 24.h),

                  // Address Search Field with Custom Autocomplete
                  _AddressSearchField(controller: controller),
                  SizedBox(height: 16.h),

                  // Or divider
                  Row(
                    children: [
                      Expanded(
                        child: Divider(
                          color: Colors.grey.shade300,
                          thickness: 1,
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12.w),
                        child: Text(
                          'or enter manually',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: ColorConstant.darkGrey,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Divider(
                          color: Colors.grey.shade300,
                          thickness: 1,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20.h),

                  // Street address
                  Text(
                    'Street address *',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: ColorConstant.samantic,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  TextField(
                    controller: controller.streetAddressController,
                    decoration: InputDecoration(
                      hintText: '14 Marina Road',
                      hintStyle: TextStyle(
                        fontSize: 14.sp,
                        color: ColorConstant.darkGrey.withOpacity(0.5),
                      ),
                      filled: true,
                      fillColor: ColorConstant.greyCard,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 14.h,
                      ),
                    ),
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: ColorConstant.samantic,
                    ),
                  ),
                  SizedBox(height: 20.h),

                  // Apartment / Floor
                  Text(
                    'Apartment / Floor (optional)',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: ColorConstant.samantic,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  TextField(
                    controller: controller.apartmentController,
                    decoration: InputDecoration(
                      hintText: 'Floor 2, Suite 201',
                      hintStyle: TextStyle(
                        fontSize: 14.sp,
                        color: ColorConstant.darkGrey.withOpacity(0.5),
                      ),
                      filled: true,
                      fillColor: ColorConstant.greyCard,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 14.h,
                      ),
                    ),
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: ColorConstant.samantic,
                    ),
                  ),
                  SizedBox(height: 20.h),

                  // City and State Row
                  Row(
                    children: [
                      // City
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'City *',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                                color: ColorConstant.samantic,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            TextField(
                              controller: controller.cityController,
                              decoration: InputDecoration(
                                hintText: 'Lagos',
                                hintStyle: TextStyle(
                                  fontSize: 14.sp,
                                  color: ColorConstant.darkGrey.withOpacity(0.5),
                                ),
                                filled: true,
                                fillColor: ColorConstant.greyCard,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                  borderSide: BorderSide.none,
                                ),
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 16.w,
                                  vertical: 14.h,
                                ),
                              ),
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: ColorConstant.samantic,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 16.w),
                      // State
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'State *',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                                color: ColorConstant.samantic,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            TextField(
                              controller: controller.stateController,
                              decoration: InputDecoration(
                                hintText: 'Lagos State',
                                hintStyle: TextStyle(
                                  fontSize: 14.sp,
                                  color: ColorConstant.darkGrey.withOpacity(0.5),
                                ),
                                filled: true,
                                fillColor: ColorConstant.greyCard,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                  borderSide: BorderSide.none,
                                ),
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 16.w,
                                  vertical: 14.h,
                                ),
                              ),
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: ColorConstant.samantic,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20.h),

                  // Country
                  Text(
                    'Country',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: ColorConstant.samantic,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                    decoration: BoxDecoration(
                      color: ColorConstant.greyCard,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Nigeria',
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w500,
                            color: ColorConstant.samantic,
                          ),
                        ),
                        Icon(
                          Icons.check_circle,
                          size: 18.sp,
                          color: Colors.green,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 12.h),
                  
                  // Info text
                  Text(
                    'We currently operate in Nigeria',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: ColorConstant.darkGrey,
                    ),
                  ),
                  SizedBox(height: 24.h),

                  // Info banner with pin icon
                  Container(
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: ColorConstant.fadedPurpleAccent,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          "📍",
                          style: TextStyle(fontSize: 16.sp),
                        ),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: Text(
                            'After entering your address, you\'ll confirm the exact pin on a map.',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: ColorConstant.samantic,
                              height: 1.4,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 80.h), // Space for button
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: EdgeInsets.all(20.w),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: Offset(0, -2),
              ),
            ],
          ),
          child: Obx(() {
            final isDisabled = !controller.isAddressFormValid.value || 
                              controller.isLoading.value;
            
            return GestureDetector(
              onTap: isDisabled ? null : () => controller.saveAddressAndMoveToMap(),
              child: Container(
                width: double.infinity,
                height: 56.h,
                decoration: BoxDecoration(
                  color: isDisabled
                      ? const Color(0xFF9FA0B0)
                      : ColorConstant.brandColor,
                  borderRadius: BorderRadius.circular(16.r),
                ),
                alignment: Alignment.center,
                child: controller.isLoading.value
                    ? SizedBox(
                        width: 24.w,
                        height: 24.w,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Text(
                        'Confirm on Map',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

// Custom Address Search Widget with Overlay
class _AddressSearchField extends StatefulWidget {
  final BusinessInfoController controller;

  const _AddressSearchField({required this.controller});

  @override
  State<_AddressSearchField> createState() => _AddressSearchFieldState();
}

class _AddressSearchFieldState extends State<_AddressSearchField> {
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;
  bool _isSearching = false;
  List<PlaceSuggestion> _suggestions = [];
  Timer? _debounceTimer;

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _removeOverlay();
    super.dispose();
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  Future<void> _performSearch(String query) async {
    if (query.trim().isEmpty) {
      _removeOverlay();
      return;
    }

    print('[_AddressSearchField] Performing search for: "$query"');

    setState(() {
      _isSearching = true;
    });

    final suggestions = await widget.controller.searchAddress(query, country: 'Nigeria');

    if (!mounted) return;

    print('[_AddressSearchField] Got ${suggestions.length} suggestions');

    setState(() {
      _isSearching = false;
      _suggestions = suggestions;
    });

    if (suggestions.isNotEmpty) {
      print('[_AddressSearchField] Showing overlay with ${suggestions.length} suggestions');
      _showOverlay();
    } else {
      print('[_AddressSearchField] No suggestions, removing overlay');
      _removeOverlay();
    }
  }

  void _showOverlay() {
    _removeOverlay();

    final renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox == null) {
      print('[_AddressSearchField] RenderBox is null, cannot show overlay');
      return;
    }

    final size = renderBox.size;
    print('[_AddressSearchField] Creating overlay at size: ${size.width} x ${size.height}');

    _overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        width: size.width,
        child: CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          offset: Offset(0, size.height + 4.h),
          child: Material(
            elevation: 4,
            borderRadius: BorderRadius.circular(12.r),
            child: Container(
              constraints: BoxConstraints(maxHeight: 250.h),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: Colors.grey.shade200,
                  width: 1,
                ),
              ),
              child: ListView.separated(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                itemCount: _suggestions.length,
                separatorBuilder: (_, __) => Divider(
                  height: 1,
                  color: Colors.grey.shade200,
                ),
                itemBuilder: (context, index) {
                  final suggestion = _suggestions[index];
                  return InkWell(
                    onTap: () => _onSuggestionSelected(suggestion),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 12.h,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            color: ColorConstant.brandColor,
                            size: 20.sp,
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  suggestion.mainText,
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w600,
                                    color: ColorConstant.samantic,
                                  ),
                                ),
                                if (suggestion.secondaryText.isNotEmpty) ...[
                                  SizedBox(height: 2.h),
                                  Text(
                                    suggestion.secondaryText,
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      color: ColorConstant.darkGrey,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );

    Overlay.of(context).insert(_overlayEntry!);
    print('[_AddressSearchField] Overlay inserted successfully');
  }

  void _onSuggestionSelected(PlaceSuggestion suggestion) async {
    _removeOverlay();
    widget.controller.addressSearchController.text = suggestion.mainText;
    
    // Get place details and populate fields
    await widget.controller.getPlaceDetailsAndPopulate(suggestion.placeId);
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: TextField(
        controller: widget.controller.addressSearchController,
        decoration: InputDecoration(
          hintText: 'Search for your address...',
          hintStyle: TextStyle(
            fontSize: 14.sp,
            color: ColorConstant.darkGrey,
          ),
          filled: true,
          fillColor: ColorConstant.greyCard,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.r),
            borderSide: BorderSide.none,
          ),
          prefixIcon: Padding(
            padding: EdgeInsets.all(12.w),
            child: SvgPicture.asset(
              ImageConstant.mapSearch,
              width: 18.w,
              height: 18.h,
              colorFilter: ColorFilter.mode(
                ColorConstant.darkGrey,
                BlendMode.srcIn,
              ),
            ),
          ),
          suffixIcon: _isSearching
              ? Padding(
                  padding: EdgeInsets.all(12.w),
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
              : widget.controller.addressSearchController.text.isNotEmpty
                  ? IconButton(
                      icon: Icon(
                        Icons.clear,
                        size: 20.sp,
                        color: ColorConstant.darkGrey,
                      ),
                      onPressed: () {
                        widget.controller.addressSearchController.clear();
                        _removeOverlay();
                      },
                    )
                  : null,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 16.w,
            vertical: 14.h,
          ),
        ),
        style: TextStyle(
          fontSize: 14.sp,
          color: ColorConstant.samantic,
        ),
        onChanged: (value) {
          // Cancel previous timer
          _debounceTimer?.cancel();
          
          // Start new timer
          _debounceTimer = Timer(Duration(milliseconds: 800), () {
            if (value.isNotEmpty && mounted) {
              _performSearch(value);
            } else {
              _removeOverlay();
            }
          });
        },
      ),
    );
  }
}
