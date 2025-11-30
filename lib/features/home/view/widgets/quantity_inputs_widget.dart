import 'package:aspire_tech/core/utils/app_colors/app_color.dart';
import 'package:aspire_tech/core/utils/app_text_styles/app_text_styles.dart';
import 'package:aspire_tech/features/home/controller/home_controller.dart';
import 'package:aspire_tech/features/home/view_model/cubit/gold_prices_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class QuantityInputsWidget extends StatelessWidget {
  final GoldPricesCubit goldPricesCubit;
  final HomeController homeController;
  final Map<String, TextEditingController> karatControllers;

  const QuantityInputsWidget({
    super.key,
    required this.goldPricesCubit,
    required this.homeController,
    required this.karatControllers,
  });

  @override
  Widget build(BuildContext context) {
    final karats = ["14", "18", "21", "24"];
    return BlocBuilder<GoldPricesCubit, GoldPricesState>(
      bloc: goldPricesCubit,
      buildWhen: (previous, current) => previous != current,
      builder: (context, state) {
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Container(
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                ...karats.map((karat) {
                  final textController = karatControllers[karat]!;

                  return Padding(
                    padding: EdgeInsets.only(bottom: 14.h),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "عيار $karat",
                          style: AppTextStyles.dynamiccairoGoogleFont(
                            fontSize: 11.sp,
                            color: AppColors.whiteColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Container(
                          width: 250.w,
                          height: 21.h,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(5.r),
                            border: Border.all(
                              color: const Color(0xFF332B1B),
                              width: 0.5,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  key: ValueKey('karat_$karat'),
                                  controller: textController,
                                  textAlign: TextAlign.center,
                                  keyboardType: TextInputType.number,
                                  style: AppTextStyles.dynamiccairoGoogleFont(
                                    fontSize: 10.sp,
                                    color: AppColors.whiteColor,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  decoration: InputDecoration(
                                    border: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    focusedBorder: InputBorder.none,
                                    disabledBorder: InputBorder.none,
                                    filled: false,
                                    fillColor: Colors.transparent,
                                    contentPadding: EdgeInsets.zero,
                                    isDense: true,
                                  ),
                                  onChanged: (value) {
                                    if (value.isEmpty) {
                                      homeController.setKaratQuantity(karat, 0);
                                      return;
                                    }

                                    final intValue = int.tryParse(value);
                                    if (intValue != null && intValue >= 0) {
                                      homeController.setKaratQuantity(
                                          karat, intValue);
                                    }
                                  },
                                  onSubmitted: (value) {
                                    final intValue = int.tryParse(value) ?? 0;
                                    homeController.setKaratQuantity(
                                        karat, intValue);
                                    if (intValue > 0 &&
                                        textController.text !=
                                            intValue.toString()) {
                                      textController.text = intValue.toString();
                                      textController.selection =
                                          TextSelection.fromPosition(
                                        TextPosition(
                                            offset: textController.text.length),
                                      );
                                    } else if (intValue == 0 &&
                                        textController.text.isNotEmpty) {
                                      textController.text = '';
                                    }
                                  },
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.only(left: 6.w),
                                child: InkWell(
                                  onTap: () {
                                    homeController.updateKaratQuantity(karat, 1);
                                    final quantity = homeController
                                            .karatQuantities[karat]?.quantity ??
                                        0;
                                    textController.text =
                                        quantity > 0 ? quantity.toString() : '';
                                    textController.selection =
                                        TextSelection.fromPosition(
                                      TextPosition(
                                          offset: textController.text.length),
                                    );
                                  },
                                  child: SizedBox(
                                    width: 12.w,
                                    height: 15.h,
                                    child: OverflowBox(
                                      maxHeight: 15.h,
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.keyboard_arrow_up,
                                            color: AppColors.goldYellow,
                                            size: 8.2.sp,
                                          ),
                                          Transform.translate(
                                            offset: Offset(0, -3.h),
                                            child: InkWell(
                                              onTap: () {
                                                homeController
                                                    .updateKaratQuantity(
                                                        karat, -1);
                                                final quantity = homeController
                                                        .karatQuantities[karat]
                                                        ?.quantity ??
                                                    0;
                                                textController.text =
                                                    quantity > 0
                                                        ? quantity.toString()
                                                        : '';
                                                textController.selection =
                                                    TextSelection.fromPosition(
                                                  TextPosition(
                                                      offset: textController
                                                          .text.length),
                                                );
                                              },
                                              child: Icon(
                                                Icons.keyboard_arrow_down,
                                                color: AppColors.goldYellow,
                                                size: 8.2.sp,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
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
          ),
        );
      },
    );
  }
}

