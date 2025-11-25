import 'package:aspire_tech/core/utils/app_colors/app_color.dart';
import 'package:aspire_tech/core/utils/app_strings/app_strings.dart';
import 'package:aspire_tech/core/utils/app_text_styles/app_text_styles.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomYesNoDialog extends StatelessWidget {
  final String title;
  final String content;
  final VoidCallback? noTap;
  final VoidCallback? yesTap;

  const CustomYesNoDialog({
    super.key,
    required this.title,
    required this.content,
    this.noTap,
    this.yesTap,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      actionsAlignment: MainAxisAlignment.center,
      title: Text(
        title,
        style: AppTextStyles.dynamiccairoGoogleFont(
          fontSize: 16.sp,
          color: AppColors.blackColor,
        ),
      ),
      content: Text(
        content,
        textAlign: TextAlign.center,
        style: AppTextStyles.dynamiccairoGoogleFont(
          fontSize: 14.sp,
          fontWeight: FontWeight.w600,
          color: AppColors.blackColor,
        ),
      ),
      actions: [
        InkWell(
          onTap: yesTap,
          child: Container(
            width: 60.w,
            height: 30.h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(5.r),
              color: AppColors.primaryColor,
            ),
            child: Center(
              child: Text(
                AppStrings.yes.tr(),
                style: AppTextStyles.dynamiccairoGoogleFont(
                  fontSize: 16.sp,
                  color: AppColors.whiteColor,
                ),
              ),
            ),
          ),
        ),
        InkWell(
          onTap: noTap,
          child: Container(
            width: 60.w,
            height: 30.h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(5.r),
              color: AppColors.primaryColor,
            ),
            child: Center(
              child: Text(
                AppStrings.no.tr(),
                style: AppTextStyles.dynamiccairoGoogleFont(
                  fontSize: 16.sp,
                  color: AppColors.whiteColor,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
