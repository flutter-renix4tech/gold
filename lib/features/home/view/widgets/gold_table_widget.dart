import 'package:aspire_tech/core/utils/app_colors/app_color.dart';
import 'package:aspire_tech/core/utils/app_text_styles/app_text_styles.dart';
import 'package:aspire_tech/features/home/model/gold_prices_response.dart';
import 'package:aspire_tech/features/home/utils/home_utils.dart';
import 'package:aspire_tech/features/home/view_model/cubit/gold_prices_cubit.dart';
import 'package:aspire_tech/features/home/view_model/cubit/latest_prices_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer_animation/shimmer_animation.dart';
import 'package:responsive_framework/responsive_framework.dart';

class GoldTableWidget extends StatelessWidget {
  final GoldPricesCubit goldPricesCubit;
  final LatestPricesCubit latestPricesCubit;

  // Static ValueNotifier to manage karat cycling state
  static final ValueNotifier<int> _karatIndexNotifier = ValueNotifier<int>(0);

  const GoldTableWidget({
    super.key,
    required this.goldPricesCubit,
    required this.latestPricesCubit,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: BlocBuilder<GoldPricesCubit, GoldPricesState>(
        bloc: goldPricesCubit,
        buildWhen: (previous, current) => previous != current,
        builder: (context, state) {
          if (state is GoldPricesLoading) {
            return _buildGoldTableShimmer();
          } else if (state is GoldPricesError) {
            return _buildGoldTableError(state.message);
          } else if (state is GoldPricesSuccess) {
            return _buildGoldTableContent(context, state.data);
          }
          return _buildGoldTableShimmer();
        },
      ),
    );
  }

  Widget _buildGoldTableContent(BuildContext context, GoldPricesData data) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row: Price gap and Karat 24
          Row(
            children: [
              Expanded(
                flex: 4,
                child: _buildKarat24Card(context, data: data),
              ),
              SizedBox(width: 12.w),
              Expanded(
                flex: 3,
                child: _buildPriceGapCard(data: data),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          // Middle row: Karats 14, 18, 21
          Row(
            children: [
              Expanded(
                child: _buildKaratCard(context, "14", data: data),
              ),
              SizedBox(width: 6.w),
              Expanded(
                child: _buildKaratCard(context, "18", data: data),
              ),
              SizedBox(width: 6.w),
              Expanded(
                child: _buildKaratCard(context, "21", data: data),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          // Bottom row: Gold pound price and Dollar/Ounce
          Row(
            children: [
              Expanded(
                flex: 4,
                child: _buildDollarOunceCard(data: data),
              ),
              SizedBox(width: 8.w),
              Expanded(
                flex: 3,
                child: _buildGoldPoundCard(data: data),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGoldTableShimmer() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row: Price gap and Karat 24
          Row(
            children: [
              Expanded(
                flex: 4,
                child: _buildShimmerCard(height: 61.h),
              ),
              SizedBox(width: 12.w),
              Expanded(
                flex: 3,
                child: _buildShimmerCard(height: 61.h),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          // Middle row: Karats 14, 18, 21
          Row(
            children: [
              Expanded(
                child: _buildShimmerCard(height: 75.h),
              ),
              SizedBox(width: 6.w),
              Expanded(
                child: _buildShimmerCard(height: 75.h),
              ),
              SizedBox(width: 6.w),
              Expanded(
                child: _buildShimmerCard(height: 75.h),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          // Bottom row: Gold pound price and Dollar/Ounce
          Row(
            children: [
              Expanded(
                flex: 4,
                child: _buildShimmerCard(height: 61.h),
              ),
              SizedBox(width: 8.w),
              Expanded(
                flex: 3,
                child: _buildShimmerCard(height: 61.h),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildShimmerCard({required double height}) {
    return Shimmer(
      duration: const Duration(seconds: 2),
      color: AppColors.goldYellow.withOpacity(0.3),
      child: Container(
        height: height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF3F3F46).withOpacity(0.1),
              Colors.black.withOpacity(0.1),
            ],
          ),
          borderRadius: BorderRadius.circular(15.r),
          border: Border.all(
            color: AppColors.goldYellow.withOpacity(0.3),
            width: 1.w,
          ),
        ),
      ),
    );
  }

  Widget _buildGoldTableError(String message) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Colors.red.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: Colors.red, width: 1),
        ),
        child: Column(
          children: [
            Icon(Icons.error_outline, color: Colors.red, size: 32.sp),
            SizedBox(height: 8.h),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.dynamiccairoGoogleFont(
                fontSize: 12.sp,
                color: Colors.red,
              ),
            ),
            SizedBox(height: 8.h),
            ElevatedButton(
              onPressed: () {
                goldPricesCubit.fetchGoldPrices();
              },
              child: Text('إعادة المحاولة'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceGapCard({GoldPricesData? data}) {
    return BlocBuilder<LatestPricesCubit, LatestPricesState>(
      bloc: latestPricesCubit,
      buildWhen: (previous, current) => previous != current,
      builder: (context, state) {
        double priceGap = 0.0;
        bool isPositive = false;
        DateTime? lastUpdateTime;

        if (state is LatestPricesSuccess) {
          final askString = state.data.ask;
          final bidString = state.data.bid;

          if (askString != null && bidString != null) {
            final askValue = double.tryParse(askString);
            final bidValue = double.tryParse(bidString);

            if (askValue != null && bidValue != null) {
              priceGap = askValue - bidValue;
              isPositive = priceGap >= 0;
            }
          }

          lastUpdateTime = state.lastUpdateTime;
        } else {
          priceGap = 0.0;
          isPositive = priceGap >= 0;
          lastUpdateTime = DateTime.now();
        }

        final lastUpdate =
            '${lastUpdateTime.hour.toString().padLeft(2, '0')}:${lastUpdateTime.minute.toString().padLeft(2, '0')}:${lastUpdateTime.second.toString().padLeft(2, '0')}';

        final gapColor =
            isPositive ? const Color(0xFF7F8846) : const Color(0xFFF75A65);
        final gapIcon = isPositive ? Icons.trending_up : Icons.trending_down;
        final gapSign = isPositive ? '+' : '-';

        return Container(
          height: 61.h,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                const Color(0xFF3F3F46).withOpacity(0.1),
                Colors.black.withOpacity(0.1),
              ],
            ),
            borderRadius: BorderRadius.circular(12.42.r),
            border: Border.all(
              color: AppColors.goldYellow,
              width: 0.828.w,
            ),
          ),
          padding: EdgeInsets.all(10.76.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "الفجوه السعريه",
                    style: AppTextStyles.dynamiccairoGoogleFont(
                      fontSize: 9.sp,
                      color: AppColors.whiteColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Row(
                    children: [
                      Icon(
                        gapIcon,
                        color: gapColor,
                        size: 12.54.sp,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        "${priceGap.toStringAsFixed(2)} $gapSign",
                        style: AppTextStyles.dynamiccairoGoogleFont(
                          fontSize: 9.936.sp,
                          color: gapColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(width: 9.108.w),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    "اخر تحديث",
                    style: AppTextStyles.dynamiccairoGoogleFont(
                      fontSize: 6.624.sp,
                      color: const Color(0xFF9B9B9C),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    lastUpdate,
                    style: AppTextStyles.dynamiccairoGoogleFont(
                      fontSize: 8.28.sp,
                      color: AppColors.goldYellow,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildKarat24Card(BuildContext context, {GoldPricesData? data}) {
    final isMobile = ResponsiveBreakpoints.of(context).isMobile;
    final isTablet = ResponsiveBreakpoints.of(context).isTablet;

    return ValueListenableBuilder<int>(
      valueListenable: _karatIndexNotifier,
      builder: (context, karatIndex, child) {
        // Karat cycle: 0 = 24, 1 = 21, 2 = 18, 3 = 14
        final karats = ['24', '21', '18', '14'];
        final currentKarat = karats[karatIndex];

        final sellPrice = data?.getSellPrice(currentKarat) ?? 0.0;
        final buyPrice = data?.getBuyPrice(currentKarat) ?? 0.0;
        final differenceValue =
            data?.getBuySellDifferenceNumericDisplay(currentKarat) ?? '0';
        final isUp = data?.isBuySellDifferenceUp(currentKarat) ?? false;
        final differenceColor =
            isUp ? const Color(0xFF7F8846) : const Color(0xFFF75A65);

        return Container(
          height: (isMobile
                  ? 55.0
                  : isTablet
                      ? 70.0
                      : 61.0)
              .h,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                const Color(0xFF3F3F46).withOpacity(0.1),
                Colors.black.withOpacity(0.1),
              ],
            ),
            borderRadius: BorderRadius.circular(13.75.r),
            border: Border.all(
              color: AppColors.goldYellow,
              width: (isMobile ? 0.8 : 0.917).w,
            ),
          ),
          padding: EdgeInsets.all((isMobile
                  ? 10.0
                  : isTablet
                      ? 14.0
                      : 12.0)
              .w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            "عيار $currentKarat",
                            style: AppTextStyles.dynamiccairoGoogleFont(
                              fontSize: 12.sp,
                              color: AppColors.goldYellow,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        SizedBox(width: 8.w),
                        InkWell(
                          onTap: () {
                            // Cycle through karats: 24 -> 21 -> 18 -> 14 -> 24
                            _karatIndexNotifier.value =
                                (_karatIndexNotifier.value + 1) % 4;
                          },
                          child: SizedBox(
                            width: 22.w,
                            height: 22.h,
                            child: Image.asset(
                              "assets/images/iconsrefresh.png",
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 2.h),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            "$differenceValue ج",
                            style: AppTextStyles.dynamiccairoGoogleFont(
                              fontSize: 7.sp,
                              color: differenceColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        SizedBox(width: 2.w),
                        Icon(
                          isUp ? Icons.trending_up : Icons.trending_down,
                          color: differenceColor,
                          size: 10.sp,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Flexible(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 4.w, vertical: 2.h),
                          child: Text(
                            "بيع",
                            style: AppTextStyles.dynamiccairoGoogleFont(
                              fontSize: 9.sp,
                              color: const Color(0xFF7F8846),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        SizedBox(width: 4.w),
                        Flexible(
                          child: Text(
                            "${HomeUtils.formatNumber(sellPrice.toInt())} جنيه",
                            style: AppTextStyles.dynamiccairoGoogleFont(
                              fontSize: 10.sp,
                              color: AppColors.whiteColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 3.h),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 4.w, vertical: 2.h),
                          child: Text(
                            "شراء",
                            style: AppTextStyles.dynamiccairoGoogleFont(
                              fontSize: 9.sp,
                              color: const Color(0xFFF75A65),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        SizedBox(width: 4.w),
                        Flexible(
                          child: Text(
                            "${HomeUtils.formatNumber(buyPrice.toInt())} جنيه",
                            style: AppTextStyles.dynamiccairoGoogleFont(
                              fontSize: 10.sp,
                              color: AppColors.whiteColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildKaratCard(BuildContext context, String karat,
      {GoldPricesData? data}) {
    // If this is karat 21, 18, or 14 and container 24 is showing that karat, swap to show 24
    String displayKarat = karat;
    if (karat == "21" || karat == "18" || karat == "14") {
      return ValueListenableBuilder<int>(
        valueListenable: _karatIndexNotifier,
        builder: (context, karatIndex, child) {
          // Karat cycle: 0 = 24, 1 = 21, 2 = 18, 3 = 14
          // If container 24 is showing this karat, show 24 in this container
          // Otherwise show the original karat
          bool shouldShow24 = false;
          if (karat == "21" && karatIndex == 1) {
            shouldShow24 = true;
          } else if (karat == "18" && karatIndex == 2) {
            shouldShow24 = true;
          } else if (karat == "14" && karatIndex == 3) {
            shouldShow24 = true;
          }

          displayKarat = shouldShow24 ? "24" : karat;
          return _buildKaratCardContent(context, displayKarat, data: data);
        },
      );
    }

    return _buildKaratCardContent(context, displayKarat, data: data);
  }

  Widget _buildKaratCardContent(BuildContext context, String karat,
      {GoldPricesData? data}) {
    final sellPrice = data?.getSellPrice(karat) ?? 0.0;
    final buyPrice = data?.getBuyPrice(karat) ?? 0.0;
    final differenceValue =
        data?.getBuySellDifferenceNumericDisplay(karat) ?? '0';
    final isUp = data?.isBuySellDifferenceUp(karat) ?? false;
    final differenceColor =
        isUp ? const Color(0xFF7F8846) : const Color(0xFFF75A65);

    final isMobile = ResponsiveBreakpoints.of(context).isMobile;
    final isTablet = ResponsiveBreakpoints.of(context).isTablet;

    return Container(
      height: (isMobile
              ? 70.0
              : isTablet
                  ? 85.0
                  : 75.0)
          .h,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF3F3F46).withOpacity(0.1),
            Colors.black.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(15.r),
        border: Border.all(
          color: AppColors.goldYellow,
          width: (isMobile ? 0.8 : 1.0).w,
        ),
      ),
      padding: EdgeInsets.all((isMobile
              ? 8.0
              : isTablet
                  ? 12.0
                  : 10.0)
          .w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  "عيار $karat",
                  style: AppTextStyles.dynamiccairoGoogleFont(
                    fontSize: 11.sp,
                    color: AppColors.goldYellow,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              SizedBox(width: 3.w),
              Flexible(
                child: Text(
                  "$differenceValue ج",
                  style: AppTextStyles.dynamiccairoGoogleFont(
                    fontSize: 7.sp,
                    color: differenceColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              SizedBox(width: 2.w),
              Icon(
                isUp ? Icons.trending_up : Icons.trending_down,
                color: differenceColor,
                size: 10.sp,
              ),
            ],
          ),
          SizedBox(height: 1.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            // mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "بيع",
                style: AppTextStyles.dynamiccairoGoogleFont(
                  fontSize: 8.sp,
                  color: AppColors.whiteColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(width: 4.w),
              Flexible(
                child: Text(
                  "${HomeUtils.formatNumber(sellPrice.toInt())} جنيه",
                  style: AppTextStyles.dynamiccairoGoogleFont(
                    fontSize: 10.sp,
                    color: AppColors.whiteColor,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
          SizedBox(height: 3.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            // mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "شراء",
                style: AppTextStyles.dynamiccairoGoogleFont(
                  fontSize: 8.sp,
                  color: AppColors.whiteColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(width: 4.w),
              Flexible(
                child: Text(
                  "${HomeUtils.formatNumber(buyPrice.toInt())} جنيه",
                  style: AppTextStyles.dynamiccairoGoogleFont(
                    fontSize: 10.sp,
                    color: AppColors.whiteColor,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGoldPoundCard({GoldPricesData? data}) {
    final goldPoundPrice = data?.goldPound ?? 0.0;

    return Container(
      height: 61.h,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF3F3F46).withOpacity(0.1),
            Colors.black.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(15.r),
        border: Border.all(
          color: AppColors.goldYellow,
          width: 1.w,
        ),
      ),
      padding: EdgeInsets.all(10.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            "سعر جنية الذهب",
            style: AppTextStyles.dynamiccairoGoogleFont(
              fontSize: 11.sp,
              color: AppColors.goldYellow,
            ),
          ),
          Container(
            height: 1.h,
            width: double.infinity,
            margin: EdgeInsets.symmetric(vertical: 6.h, horizontal: 5.w),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  const Color(0xFFE4B75E),
                  const Color.fromARGB(255, 104, 86, 51),
                  const Color(0xFFE4B75E),
                ],
              ),
            ),
          ),
          Flexible(
            child: Text(
              "${goldPoundPrice.toStringAsFixed(2)} الف جنيه",
              style: AppTextStyles.dynamiccairoGoogleFont(
                fontSize: 11.sp,
                color: AppColors.whiteColor,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDollarOunceCard({GoldPricesData? data}) {
    final ouncePrice = data != null ? data.ounce.toDouble() : 0.0;
    final dollarSaga = data != null ? data.saghaDollar.toDouble() : 0.0;

    return Container(
      height: 61.h,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF3F3F46).withOpacity(0.1),
            Colors.black.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(
          color: AppColors.goldYellow,
          width: 0.828.w,
        ),
      ),
      padding: EdgeInsets.all(12.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            // mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  "دولار الصاغة",
                  style: AppTextStyles.dynamiccairoGoogleFont(
                    fontSize: 11.sp,
                    color: AppColors.goldYellow,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              SizedBox(width: 4.w),
              Flexible(
                child: Text(
                  "${dollarSaga.toStringAsFixed(2)} جنيه",
                  style: AppTextStyles.dynamiccairoGoogleFont(
                    fontSize: 11.sp,
                    color: AppColors.whiteColor,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            // mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  "الاونصه",
                  style: AppTextStyles.dynamiccairoGoogleFont(
                    fontSize: 11.sp,
                    color: AppColors.goldYellow,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              SizedBox(width: 4.w),
              Flexible(
                child: Text(
                  "${HomeUtils.formatNumber(ouncePrice.toInt())} جنيه",
                  style: AppTextStyles.dynamiccairoGoogleFont(
                    fontSize: 11.sp,
                    color: AppColors.whiteColor,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
