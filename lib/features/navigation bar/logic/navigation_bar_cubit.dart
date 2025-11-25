import 'package:aspire_tech/core/utils/app_colors/app_color.dart';
import 'package:aspire_tech/core/utils/app_images/app_images.dart';
import 'package:aspire_tech/core/utils/app_strings/app_strings.dart';

import 'package:aspire_tech/features/home/view/home_screen.dart';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

part 'navigation_bar_state.dart';

class NavigationBarCubit extends Cubit<NavigationBarState> {
  NavigationBarCubit() : super(NavigationBarInitial());

  static NavigationBarCubit get(context) => BlocProvider.of(context);

  int currentIndex = 0;
  List<Widget> screens = [
    const HomeScreen(),
     Container(),
    Container(),
     Container(),
     Container(),
  ];

  // List<Widget> screens = [
  //   const HomeScreen(),
  //   const AlertsScreens(),
  //   CartScreen(),
  //   const MyOrdersScreen(),
  //   const MoreScreen(),
  // ];

  void setCurrentIndex(int index) {
    currentIndex = index;
    emit(NavBarState());
  }

  List<BottomNavigationBarItem> bttomItems() {
    return [
      BottomNavigationBarItem(
        icon: Image.asset(
          AppImages.homeIcon,
          height: currentIndex == 0 ? 25.h : 20.h,
          color:
              currentIndex == 0 ? AppColors.primaryColor : AppColors.greyColor,
        ),
        label: AppStrings.home.tr(),
      ),
      BottomNavigationBarItem(
        icon: Image.asset(
          AppImages.notiIcon,
          height: currentIndex == 1 ? 25.h : 20.h,
          color:
              currentIndex == 1 ? AppColors.primaryColor : AppColors.greyColor,
        ),
        label: AppStrings.notifications.tr(),
      ),
      BottomNavigationBarItem(
        icon: Image.asset(
          AppImages.ordersIcon,
          height: currentIndex == 2 ? 25.h : 20.h,
          color:
              currentIndex == 2 ? AppColors.primaryColor : AppColors.greyColor,
        ),
        label: "السلة", // ← أو "السلة" بدلاً من orders
      ),
      BottomNavigationBarItem(
        icon: Icon(
          Icons.receipt_long,
          color:
              currentIndex == 3 ? AppColors.primaryColor : AppColors.greyColor,
          size: 20.h,
        ),
        label: "طلباتي", // ← "طلباتي"
      ),
      BottomNavigationBarItem(
        icon: Image.asset(
          AppImages.moreIcon,
          height: currentIndex == 4 ? 25.h : 20.h,
          color:
              currentIndex == 4 ? AppColors.primaryColor : AppColors.greyColor,
        ),
        label: AppStrings.more.tr(),
      ),
    ];
  }

  // List<BottomNavigationBarItem> bttomItems() {
  //   return [
  //     BottomNavigationBarItem(
  //       icon: Image.asset(
  //         AppImages.homeIcon,
  //         height: currentIndex == 0 ? 25.h : 20.h,
  //         color:
  //             currentIndex == 0 ? AppColors.primaryColor : AppColors.greyColor,
  //         fit: BoxFit.contain,
  //       ),
  //       label: AppStrings.home.tr(),
  //     ),
  //     BottomNavigationBarItem(
  //       icon: Image.asset(
  //         AppImages.notiIcon,
  //         height: currentIndex == 1 ? 25.h : 20.h,
  //         color:
  //             currentIndex == 1 ? AppColors.primaryColor : AppColors.greyColor,
  //         fit: BoxFit.contain,
  //       ),
  //       label: AppStrings.notifications.tr(),
  //     ),
  //     BottomNavigationBarItem(
  //       icon: Image.asset(
  //         AppImages.ordersIcon,
  //         height: currentIndex == 2 ? 25.h : 20.h,
  //         color:
  //             currentIndex == 2 ? AppColors.primaryColor : AppColors.greyColor,
  //         fit: BoxFit.contain,
  //       ),
  //       label: AppStrings.orders.tr(),
  //     ),
  //     BottomNavigationBarItem(
  //       icon: Icon(
  //         Icons.receipt_long,
  //         color:
  //             currentIndex == 3 ? AppColors.primaryColor : AppColors.greyColor,
  //         size: 20.h,
  //       ),
  //       label: "طلباتي",
  //     ),
  //     BottomNavigationBarItem(
  //       icon: Image.asset(
  //         AppImages.moreIcon,
  //         height: currentIndex == 4 ? 25.h : 20.h,
  //         color:
  //             currentIndex == 4 ? AppColors.primaryColor : AppColors.greyColor,
  //         fit: BoxFit.contain,
  //       ),
  //       label: AppStrings.more.tr(),
  //     ),
  //   ];
  // }
}
