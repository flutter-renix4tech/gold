import 'package:aspire_tech/core/utils/app_colors/app_color.dart';
import 'package:aspire_tech/core/utils/app_text_styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ButtonComponent extends StatelessWidget {
  final String text;
  final void Function()? onPressed;
  final double? width;
  final double? height;
  final BorderRadiusGeometry? borderRadius;
  final double? fontSize;
  final FontWeight? fontWeight;
  final bool whiteBackground;
  final bool enabled;

  const ButtonComponent({
    super.key,
    required this.text,
    required this.onPressed,
    this.height,
    this.width,
    this.fontSize,
    this.fontWeight,
    this.borderRadius,
    this.whiteBackground = false,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onPressed : null,
      child: Container(
        width: width ?? double.infinity,
        height: height ?? 40.h,
        decoration: BoxDecoration(
          color: whiteBackground
              ? AppColors.whiteColor
              : enabled
                  ? AppColors.primaryColor
                  : AppColors.primaryColor.withValues(alpha: 0.5),
          borderRadius: borderRadius ?? BorderRadius.circular(10.r),
          border: Border.all(
            color: AppColors.primaryColor.withValues(alpha: 0.5),
          ),
        ),
        child: Center(
          child: Text(
            text,
            style: AppTextStyles.dynamiccairoGoogleFont(
              color:
                  whiteBackground ? AppColors.blackColor : AppColors.whiteColor,
              fontSize: fontSize ?? 14.sp,
              fontWeight: fontWeight ?? FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
