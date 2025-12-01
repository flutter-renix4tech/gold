import 'package:aspire_tech/core/utils/app_colors/app_color.dart';
import 'package:aspire_tech/core/utils/app_text_styles/app_text_styles.dart';
import 'package:aspire_tech/features/home/controller/home_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class BuySellButtonsWidget extends StatelessWidget {
  final HomeController homeController;

  const BuySellButtonsWidget({
    super.key,
    required this.homeController,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        children: [
          // Sell Button
          Expanded(
            child: InkWell(
              onTap: () => homeController.setBuySell(false),
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 10.h),
                decoration: BoxDecoration(
                  gradient: homeController.isBuySelected
                      ? null
                      : LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            const Color(0xFF998151),
                            const Color(0xFF332B1B),
                          ],
                        ),
                  color:
                      homeController.isBuySelected ? Colors.transparent : null,
                  borderRadius: BorderRadius.circular(10.r),
                  border: homeController.isBuySelected
                      ? Border.all(
                          color: AppColors.goldYellow,
                          width: 1,
                        )
                      : null,
                ),
                child: Center(
                  child: Text(
                    "بيع",
                    style: AppTextStyles.dynamiccairoGoogleFont(
                      fontSize: 13.sp,
                      color: AppColors.whiteColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: 17.w),
          // Buy Button
          Expanded(
            child: InkWell(
              onTap: () => homeController.setBuySell(true),
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 10.h),
                decoration: BoxDecoration(
                  gradient: homeController.isBuySelected
                      ? LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            const Color(0xFF998151),
                            const Color(0xFF332B1B),
                          ],
                        )
                      : null,
                  color:
                      homeController.isBuySelected ? null : Colors.transparent,
                  borderRadius: BorderRadius.circular(10.r),
                  border: homeController.isBuySelected
                      ? null
                      : Border.all(
                          color: AppColors.goldYellow,
                          width: 1,
                        ),
                ),
                child: Center(
                  child: Text(
                    "شراء",
                    style: AppTextStyles.dynamiccairoGoogleFont(
                      fontSize: 13.sp,
                      color: AppColors.whiteColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
