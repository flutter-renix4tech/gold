import 'package:aspire_tech/core/utils/app_colors/app_color.dart';
import 'package:aspire_tech/core/utils/app_images/app_images.dart';
import 'package:aspire_tech/core/utils/app_strings/app_strings.dart';

import 'package:aspire_tech/features/home/view/home_screen.dart';
import 'package:aspire_tech/features/home/view_model/cubit/banners_cubit.dart';
import 'package:aspire_tech/features/home/view_model/cubit/gold_prices_cubit.dart';
import 'package:aspire_tech/features/home/view_model/cubit/latest_prices_cubit.dart';
import 'package:aspire_tech/features/home/view_model/cubit/provinces_cubit.dart';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

part 'navigation_bar_state.dart';

class NavigationBarCubit extends Cubit<NavigationBarState> {
  late final GoldPricesCubit _goldPricesCubit;
  late final LatestPricesCubit _latestPricesCubit;
  late final ProvincesCubit _provincesCubit;
  late final BannersCubit _bannersCubit;

  NavigationBarCubit() : super(NavigationBarInitial()) {
    _goldPricesCubit = GoldPricesCubit()..fetchGoldPrices();
    _latestPricesCubit = LatestPricesCubit()..fetchLatestPrices();
    _provincesCubit = ProvincesCubit()..fetchProvinces();
    _bannersCubit = BannersCubit()..fetchBanners();
  }

  static NavigationBarCubit get(context) => BlocProvider.of(context);

  int currentIndex = 0;

  List<Widget> get screens => [
        HomeScreen(
          goldPricesCubit: _goldPricesCubit,
          latestPricesCubit: _latestPricesCubit,
          provincesCubit: _provincesCubit,
          bannersCubit: _bannersCubit,
        ),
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

  @override
  Future<void> close() {
    _goldPricesCubit.close();
    _latestPricesCubit.close();
    _provincesCubit.close();
    _bannersCubit.close();
    return super.close();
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
