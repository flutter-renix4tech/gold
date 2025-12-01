import 'package:aspire_tech/core/utils/app_colors/app_color.dart';
import 'package:aspire_tech/core/utils/app_text_styles/app_text_styles.dart';
import 'package:aspire_tech/features/home/controller/home_controller.dart';
import 'package:aspire_tech/features/home/model/gold_prices_response.dart';
import 'package:aspire_tech/features/home/utils/home_utils.dart';
import 'package:aspire_tech/features/home/view_model/cubit/gold_prices_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AccountSummaryWidget extends StatelessWidget {
  final GoldPricesCubit goldPricesCubit;
  final HomeController homeController;

  const AccountSummaryWidget({
    super.key,
    required this.goldPricesCubit,
    required this.homeController,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "نتيجه الحساب",
              style: AppTextStyles.dynamiccairoGoogleFont(
                fontSize: 11.sp,
                color: AppColors.whiteColor,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 15.h),
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.1),
                    const Color(0xFF3F3F46).withOpacity(0.1),
                  ],
                ),
                borderRadius: BorderRadius.circular(24.r),
                border: Border.all(
                  color: AppColors.goldYellow,
                  width: 1,
                ),
              ),
              child: BlocBuilder<GoldPricesCubit, GoldPricesState>(
                bloc: goldPricesCubit,
                builder: (context, goldState) {
                  return AnimatedBuilder(
                    animation: homeController,
                    builder: (context, _) {
                      GoldPricesData? goldPricesData;
                      if (goldState is GoldPricesSuccess) {
                        goldPricesData = goldState.data;
                      }

                      final totalValue = goldPricesData != null
                          ? homeController.calculateTotalValue(
                              goldPricesData,
                              homeController.isBuySelected,
                            )
                          : 0;
                      final finalValue = goldPricesData != null
                          ? homeController.calculateFinalValue(
                              goldPricesData,
                              homeController.isBuySelected,
                            )
                          : 0;

                      final commissionLabel = homeController.isBuySelected
                          ? "المصنعية"
                          : "عموله المحل";
                      final commissionDisplayValue =
                          homeController.isBuySelected
                              ? homeController.commissionValue
                              : homeController.getCalculatedCommissionValue(
                                  totalValue,
                                  homeController.isBuySelected,
                                );

                      return Column(
                        children: [
                          _buildSummaryRow("القيمة", totalValue),
                          SizedBox(height: 10.h),
                          _buildSummaryRow(
                              commissionLabel, commissionDisplayValue),
                          SizedBox(height: 25.h),
                          Container(
                            padding: EdgeInsets.all(12.w),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  const Color(0xFF998151).withOpacity(0.3),
                                  const Color(0xFF332B1B).withOpacity(0.3),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(10.r),
                              border: Border.all(
                                color: AppColors.goldYellow,
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "القيمه النهائيه",
                                  style: AppTextStyles.dynamiccairoGoogleFont(
                                    fontSize: 10.sp,
                                    color: AppColors.whiteColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  "${HomeUtils.formatNumber(finalValue)} ج.م",
                                  style: AppTextStyles.dynamiccairoGoogleFont(
                                    fontSize: 10.sp,
                                    color: AppColors.whiteColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, int value) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 2.5.h, horizontal: 12.w),
      height: 25.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5.r),
        border: Border.all(
          color: const Color(0xFF332B1B),
          width: 0.5,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTextStyles.dynamiccairoGoogleFont(
              fontSize: 10.sp,
              color: AppColors.whiteColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            "${HomeUtils.formatNumber(value)} ج.م",
            style: AppTextStyles.dynamiccairoGoogleFont(
              fontSize: 10.sp,
              color: AppColors.whiteColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
