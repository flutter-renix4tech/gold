import 'package:aspire_tech/core/utils/app_colors/app_color.dart';
import 'package:aspire_tech/core/utils/app_text_styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomDropdownInt extends StatelessWidget {
  final String? hint;
  final String? title;
  final int? intValue;
  final List<DropdownMenuItem<int>> intValueItems;
  final void Function(int?) onChangeIntValue;
  final bool readOnly;
  final Color? color;
  final double? borderRadius;
  final String? Function(int?)? validator;

  const CustomDropdownInt({
    super.key,
    this.intValue,
    required this.intValueItems,
    required this.onChangeIntValue,
    this.hint,
    this.readOnly = false,
    this.color,
    this.borderRadius,
    this.validator,
    this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null)
          Padding(
            padding: EdgeInsetsDirectional.only(bottom: 5.h),
            child: Text(
              title!,
              style: AppTextStyles.dynamiccairoGoogleFont(
                fontSize: 14.sp,
              ),
            ),
          ),
        DropdownButtonFormField(
          value: intValue,
          hint: hint == null
              ? null
              : Text(
                  hint!,
                  style: AppTextStyles.dynamiccairoGoogleFont(
                    fontSize: 14.sp,
                    color: AppColors.boldGreyColor,
                  ),
                ),
          dropdownColor: AppColors.whiteColor,
          isExpanded: true,
          decoration: InputDecoration(
            enabled: !readOnly,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius ?? 12.r),
              borderSide: BorderSide(
                color: AppColors.greyColor,
              ), // No border line
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius ?? 12.r),
              borderSide: BorderSide(
                color: AppColors.greyColor,
              ), // No border line
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius ?? 12.r),
              borderSide: BorderSide(
                color: AppColors.primaryColor,
              ),
            ),
          ),
          onChanged: readOnly
              ? null
              : onChangeIntValue, // Disable dropdown if readOnly
          items: intValueItems,
          validator: validator,
        )
      ],
    );
  }
}

class CustomDropdownString extends StatelessWidget {
  final String? hint;
  final String? title;
  final String? stringValue;
  final List<DropdownMenuItem<String>> stringValueItems;
  final void Function(String?) onChangeStringValue;
  final bool readOnly;
  final Color? color;
  final double? borderRadius;
  final String? Function(String?)? validator;

  const CustomDropdownString({
    super.key,
    this.stringValue,
    required this.onChangeStringValue,
    required this.stringValueItems,
    this.hint,
    this.readOnly = false,
    this.color,
    this.borderRadius,
    this.validator,
    this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null)
          Padding(
            padding: EdgeInsetsDirectional.only(bottom: 5.h),
            child: Text(
              title!,
              style: AppTextStyles.dynamiccairoGoogleFont(
                fontSize: 14.sp,
              ),
            ),
          ),
        DropdownButtonFormField(
          value: stringValue,
          hint: hint == null
              ? null
              : Text(
                  hint!,
                  style: AppTextStyles.dynamiccairoGoogleFont(
                    fontSize: 14.sp,
                    color: AppColors.boldGreyColor,
                  ),
                ),
          dropdownColor: AppColors.whiteColor,
          isExpanded: true,
          decoration: InputDecoration(
            enabled: !readOnly,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius ?? 12.r),
              borderSide: BorderSide(
                color: AppColors.greyColor,
              ), // No border line
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius ?? 12.r),
              borderSide: BorderSide(
                color: AppColors.greyColor,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius ?? 12.r),
              borderSide: BorderSide(
                color: AppColors.primaryColor,
              ),
            ),
          ),
          onChanged: readOnly
              ? null
              : onChangeStringValue, // Disable dropdown if readOnly
          items: stringValueItems,
          validator: validator,
        ),
      ],
    );
  }
}
