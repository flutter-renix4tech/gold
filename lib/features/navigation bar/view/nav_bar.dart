import 'package:aspire_tech/core/utils/app_colors/app_color.dart';
import 'package:aspire_tech/core/utils/app_text_styles/app_text_styles.dart';
import 'package:aspire_tech/features/navigation%20bar/logic/navigation_bar_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class NavigationBarView extends StatelessWidget {
  const NavigationBarView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => NavigationBarCubit(),
      child: BlocBuilder<NavigationBarCubit, NavigationBarState>(
        builder: (context, state) {
          var cubit = NavigationBarCubit.get(context);
          return Scaffold(
            body: cubit.screens[cubit.currentIndex],
            bottomNavigationBar: Container(
              height: 80.h,
              clipBehavior: Clip.antiAliasWithSaveLayer,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30.r),
                  topRight: Radius.circular(30.r),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.greyColor,
                    spreadRadius: 1,
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: BottomNavigationBar(
                type: BottomNavigationBarType.fixed,
                selectedLabelStyle: AppTextStyles.dynamiccairoGoogleFont(
                  fontSize: 14.sp,
                  color: AppColors.primaryColor,
                ),
                unselectedLabelStyle: AppTextStyles.dynamiccairoGoogleFont(
                  fontSize: 12.sp,
                  color: AppColors.boldGreyColor,
                ),
                backgroundColor: AppColors.whiteColor,
                selectedItemColor: AppColors.primaryColor,
                unselectedItemColor: AppColors.boldGreyColor,
                showSelectedLabels: true,
                currentIndex: cubit.currentIndex,
                onTap: (index) {
                  cubit.setCurrentIndex(index);
                },
                items: cubit.bttomItems(),
              ),
            ),
          );
        },
      ),
    );
  }
}
