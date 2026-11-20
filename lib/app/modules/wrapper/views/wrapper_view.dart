import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import '../../../constants/color_constant.dart';
import '../../home/views/home_view.dart';
import '../../orders/views/orders_view.dart';
import '../../products/views/products_view.dart';
import '../../earnings/views/earnings_view.dart';
import '../../menu/views/menu_view.dart';
import '../controllers/wrapper_controller.dart';

class WrapperView extends GetView<WrapperController> {
  const WrapperView({super.key});

  static final _pages = [
    const HomeView(),
    const OrdersView(),
    const ProductsView(),
    const EarningsView(),
    const MenuView(),
  ];

  @override
  Widget build(BuildContext context) {
    return Obx(() => Scaffold(
          body: _pages[controller.currentIndex.value],
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: controller.currentIndex.value,
            onTap: controller.changeTab,
            type: BottomNavigationBarType.fixed,
            selectedItemColor: ColorConstant.brandColor,
            unselectedItemColor: Colors.grey.shade400,
            selectedLabelStyle: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w600),
            unselectedLabelStyle: TextStyle(fontSize: 11.sp),
            backgroundColor: Colors.white,
            elevation: 8,
            items: [
              BottomNavigationBarItem(
                icon: SvgPicture.asset(
                  'asset/svg/home.svg',
                  width: 24.w,
                  height: 24.h,
                  colorFilter: ColorFilter.mode(
                    Colors.grey.shade400,
                    BlendMode.srcIn,
                  ),
                ),
                activeIcon: SvgPicture.asset(
                  'asset/svg/fill_home.svg',
                  width: 24.w,
                  height: 24.h,
                  colorFilter: ColorFilter.mode(
                    ColorConstant.brandColor,
                    BlendMode.srcIn,
                  ),
                ),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: SvgPicture.asset(
                  'asset/svg/orders.svg',
                  width: 24.w,
                  height: 24.h,
                  colorFilter: ColorFilter.mode(
                    Colors.grey.shade400,
                    BlendMode.srcIn,
                  ),
                ),
                activeIcon: SvgPicture.asset(
                  'asset/svg/fill_order.svg',
                  width: 24.w,
                  height: 24.h,
                  colorFilter: ColorFilter.mode(
                    ColorConstant.brandColor,
                    BlendMode.srcIn,
                  ),
                ),
                label: 'Orders',
              ),
              BottomNavigationBarItem(
                icon: SvgPicture.asset(
                  'asset/svg/product.svg',
                  width: 24.w,
                  height: 24.h,
                  colorFilter: ColorFilter.mode(
                    Colors.grey.shade400,
                    BlendMode.srcIn,
                  ),
                ),
                activeIcon: SvgPicture.asset(
                  'asset/svg/fill_product.svg',
                  width: 24.w,
                  height: 24.h,
                  colorFilter: ColorFilter.mode(
                    ColorConstant.brandColor,
                    BlendMode.srcIn,
                  ),
                ),
                label: 'Products',
              ),
              BottomNavigationBarItem(
                icon: SvgPicture.asset(
                  'asset/svg/earning.svg',
                  width: 24.w,
                  height: 24.h,
                  colorFilter: ColorFilter.mode(
                    Colors.grey.shade400,
                    BlendMode.srcIn,
                  ),
                ),
                activeIcon: SvgPicture.asset(
                  'asset/svg/fill_earning.svg',
                  width: 24.w,
                  height: 24.h,
                  colorFilter: ColorFilter.mode(
                    ColorConstant.brandColor,
                    BlendMode.srcIn,
                  ),
                ),
                label: 'Earnings',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.more_horiz, size: 24.sp),
                activeIcon: Icon(Icons.more_horiz, size: 24.sp),
                label: 'More',
              ),
            ],
          ),
        ));
  }
}
