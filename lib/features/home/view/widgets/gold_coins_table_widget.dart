import 'package:aspire_tech/core/utils/app_colors/app_color.dart';
import 'package:aspire_tech/core/utils/app_text_styles/app_text_styles.dart';
import 'package:aspire_tech/features/home/controller/home_controller.dart';
import 'package:aspire_tech/features/home/model/gold_prices_response.dart';
import 'package:aspire_tech/features/home/model/manufacturing_costs.dart';
import 'package:aspire_tech/features/home/utils/home_utils.dart';
import 'package:aspire_tech/features/home/view_model/cubit/gold_prices_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class GoldCoinsTableWidget extends StatelessWidget {
  final GoldPricesCubit goldPricesCubit;
  final HomeController homeController;

  const GoldCoinsTableWidget({
    super.key,
    required this.goldPricesCubit,
    required this.homeController,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: BlocBuilder<GoldPricesCubit, GoldPricesState>(
        bloc: goldPricesCubit,
        buildWhen: (previous, current) => previous != current,
        builder: (context, state) {
          GoldPricesData? goldPricesData;
          if (state is GoldPricesSuccess) {
            goldPricesData = state.data;
          }

          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(
                  color: AppColors.goldYellow,
                  width: 1,
                ),
                borderRadius: BorderRadius.circular(24.r),
              ),
              padding: EdgeInsets.all(0.5.w),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(24.r),
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return Stack(
                      children: [
                        // Vertical gradient lines
                        Positioned(
                          left: constraints.maxWidth / 4,
                          top: 0,
                          bottom: 0,
                          child: Container(
                            width: 1.w,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  const Color(0xFFE4B75E),
                                  const Color(0xFF998151),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          left: constraints.maxWidth / 2,
                          top: 0,
                          bottom: 0,
                          child: Container(
                            width: 1.w,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  const Color(0xFFE4B75E),
                                  const Color(0xFF998151),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          left: 3 * constraints.maxWidth / 4,
                          top: 0,
                          bottom: 0,
                          child: Container(
                            width: 1.w,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  const Color(0xFFE4B75E),
                                  const Color(0xFF998151),
                                ],
                              ),
                            ),
                          ),
                        ),
                        // Table content
                        Column(
                          children: [
                            // Table header
                            IntrinsicHeight(
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                    vertical: 9.4.h, horizontal: 8.w),
                                decoration: BoxDecoration(
                                  border: Border(
                                    bottom: BorderSide(
                                      color: AppColors.goldYellow,
                                      width: 1,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        "الوزن",
                                        textAlign: TextAlign.center,
                                        style: AppTextStyles
                                            .dynamiccairoGoogleFont(
                                          fontSize: 13.sp,
                                          color: AppColors.whiteColor,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Text(
                                        "BTC",
                                        textAlign: TextAlign.center,
                                        style: AppTextStyles
                                            .dynamiccairoGoogleFont(
                                          fontSize: 13.sp,
                                          color: AppColors.whiteColor,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Text(
                                        "SAM",
                                        textAlign: TextAlign.center,
                                        style: AppTextStyles
                                            .dynamiccairoGoogleFont(
                                          fontSize: 13.sp,
                                          color: AppColors.whiteColor,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Text(
                                        "Gold Era",
                                        textAlign: TextAlign.center,
                                        style: AppTextStyles
                                            .dynamiccairoGoogleFont(
                                          fontSize: 13.sp,
                                          color: AppColors.whiteColor,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            // Table rows
                            ...homeController.goldCoins
                                .asMap()
                                .entries
                                .map((entry) {
                              final index = entry.key;
                              final coin = entry.value;
                              final isLast =
                                  index == homeController.goldCoins.length - 1;

                              final isBuy =
                                  homeController.isBarsCoinsBuySelected;
                              final price21KString = isBuy
                                  ? goldPricesData?.getBuyPriceString('21')
                                  : goldPricesData?.getSellPriceString('21');
                              final weightInGrams =
                                  ManufacturingCosts.parseCoinWeight(
                                      coin.weight);
                              final price21K = price21KString != null
                                  ? double.tryParse(price21KString) ?? 0.0
                                  : 0.0;
                              final basePrice = price21K * weightInGrams;

                              // Print operation details
                              print(
                                  '═══════════════════════════════════════════════════════');
                              print('🪙 حساب سعر العملة: ${coin.weight}');
                              print(
                                  '   نوع العملية: ${isBuy ? "شراء" : "بيع"}');
                              print(
                                  '   السعر المستخدم: ${isBuy ? "سعر الشراء" : "سعر البيع"}');
                              print('   سعر 21K: $price21K');
                              print('   الوزن بالجرام: $weightInGrams');
                              print('   السعر الأساسي: $basePrice');
                              print(
                                  '═══════════════════════════════════════════════════════');

                              final btcManufacturingPerGram =
                                  ManufacturingCosts.getCoinManufacturingCost(
                                          coin.weight, "BTC") ??
                                      0;
                              final samManufacturingPerGram =
                                  ManufacturingCosts.getCoinManufacturingCost(
                                          coin.weight, "SAM") ??
                                      0;
                              final goldEraManufacturingPerGram =
                                  ManufacturingCosts.getCoinManufacturingCost(
                                          coin.weight, "Gold Era") ??
                                      0;

                              final btcManufacturing =
                                  btcManufacturingPerGram * weightInGrams;
                              final samManufacturing =
                                  samManufacturingPerGram * weightInGrams;
                              final goldEraManufacturing =
                                  goldEraManufacturingPerGram * weightInGrams;

                              // In case of Sell (بيع), don't add manufacturing costs
                              final btcValue = isBuy
                                  ? (basePrice + btcManufacturing).toInt()
                                  : basePrice.toInt();
                              final samValue = isBuy
                                  ? (basePrice + samManufacturing).toInt()
                                  : basePrice.toInt();
                              final goldEraValue = isBuy
                                  ? (basePrice + goldEraManufacturing).toInt()
                                  : basePrice.toInt();

                              // Print final calculated values
                              if (isBuy) {
                                print(
                                    '   تكلفة التصنيع BTC: $btcManufacturing');
                                print(
                                    '   تكلفة التصنيع SAM: $samManufacturing');
                                print(
                                    '   تكلفة التصنيع Gold Era: $goldEraManufacturing');
                              } else {
                                print('   ⚠️ حالة البيع: بدون إضافة المصنعية');
                              }
                              print('   القيمة النهائية BTC: $btcValue');
                              print('   القيمة النهائية SAM: $samValue');
                              print(
                                  '   القيمة النهائية Gold Era: $goldEraValue');
                              print('');

                              return IntrinsicHeight(
                                child: Stack(
                                  children: [
                                    if (!isLast)
                                      Positioned(
                                        left: 0,
                                        right: 0,
                                        bottom: 0,
                                        child: Container(
                                          height: 1.h,
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              begin: Alignment.centerLeft,
                                              end: Alignment.centerRight,
                                              colors: [
                                                const Color(0xFFE4B75E),
                                                const Color(0xFF998151),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                          vertical: 8.h, horizontal: 8.w),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              coin.weight,
                                              textAlign: TextAlign.center,
                                              style: AppTextStyles
                                                  .dynamiccairoGoogleFont(
                                                fontSize: 12.sp,
                                                color: AppColors.whiteColor,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            child: Text(
                                              HomeUtils.formatNumber(btcValue),
                                              textAlign: TextAlign.center,
                                              style: AppTextStyles
                                                  .dynamiccairoGoogleFont(
                                                fontSize: 13.sp,
                                                color: AppColors.whiteColor,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            child: Text(
                                              HomeUtils.formatNumber(samValue),
                                              textAlign: TextAlign.center,
                                              style: AppTextStyles
                                                  .dynamiccairoGoogleFont(
                                                fontSize: 13.sp,
                                                color: AppColors.whiteColor,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            child: Text(
                                              HomeUtils.formatNumber(
                                                  goldEraValue),
                                              textAlign: TextAlign.center,
                                              style: AppTextStyles
                                                  .dynamiccairoGoogleFont(
                                                fontSize: 13.sp,
                                                color: AppColors.whiteColor,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
