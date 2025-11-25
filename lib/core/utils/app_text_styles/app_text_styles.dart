import 'package:aspire_tech/core/utils/app_colors/app_color.dart';
import 'package:flutter/material.dart';

abstract class AppTextStyles {
  static TextStyle dynamiccairoGoogleFont({
    required double fontSize,
    Color? color,
    FontWeight? fontWeight,
    double? height,
    TextDecoration? decoration,
  }) =>
      TextStyle(
        fontFamily: 'Cairo',
        fontSize: fontSize,
        color: color ?? AppColors.blackColor,
        fontWeight: fontWeight ?? FontWeight.normal,
        height: height,
        decoration: decoration,
      );
}
