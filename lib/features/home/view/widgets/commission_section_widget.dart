import 'package:aspire_tech/core/utils/app_colors/app_color.dart';
import 'package:aspire_tech/core/utils/app_text_styles/app_text_styles.dart';
import 'package:aspire_tech/features/home/controller/home_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CommissionSectionWidget extends StatelessWidget {
  final TextEditingController commissionController;
  final HomeController homeController;

  const CommissionSectionWidget({
    super.key,
    required this.commissionController,
    required this.homeController,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF3F3F46).withOpacity(0.1),
                  Colors.black.withOpacity(0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(24.r),
              border: Border.all(
                color: AppColors.goldYellow,
                width: 1,
              ),
            ),
            child: AnimatedBuilder(
              animation: homeController,
              builder: (context, _) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      homeController.isBuySelected ? "المصنعية" : "عموله المحل",
                      style: AppTextStyles.dynamiccairoGoogleFont(
                        fontSize: 10.sp,
                        color: AppColors.whiteColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Container(
                      height: 21.h,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(5.sp),
                        border: Border.all(
                          color: const Color(0xFF332B1B),
                          width: 0.5,
                        ),
                      ),
                      child: TextField(
                        controller: commissionController,
                        textAlign: TextAlign.center,
                        keyboardType: TextInputType.number,
                        style: AppTextStyles.dynamiccairoGoogleFont(
                          fontSize: 10.sp,
                          color: AppColors.whiteColor,
                          fontWeight: FontWeight.w500,
                        ),
                        cursorHeight: 12.sp,
                        cursorColor: AppColors.goldYellow,
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          disabledBorder: InputBorder.none,
                          filled: false,
                          fillColor: Colors.transparent,
                          contentPadding: EdgeInsets.zero,
                          isDense: true,
                          suffix: homeController.isBuySelected
                              ? null
                              : Padding(
                                  padding: EdgeInsets.only(left: 4.w),
                                  child: Text(
                                    '%',
                                    style: AppTextStyles.dynamiccairoGoogleFont(
                                      fontSize: 10.sp,
                                      color: AppColors.whiteColor,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
