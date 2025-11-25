import 'package:aspire_tech/core/utils/app_colors/app_color.dart';
import 'package:aspire_tech/core/utils/app_images/app_images.dart';
import 'package:aspire_tech/core/utils/app_text_styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TextFieldComponent extends StatelessWidget {
  final String? hintText;
  final String? title;
  final int? maxLines;
  final double? borderRadius;
  final double? contentPadding;
  final TextInputType? keyboardType;
  final void Function()? onTap;
  final bool? readOnly;
  final bool? enabled;
  final bool isPassword;
  final bool showPassword;
  final IconData? suffixIcon;
  final void Function()? suffixPressed;
  final String? Function(String?)? validator;
  final void Function(String)? onChange;
  final void Function(String?)? onSaved;
  final TextEditingController? controller;
  final TextAlign? textAlign;

  const TextFieldComponent({
    super.key,
    this.hintText,
    this.title,
    required this.controller,
    this.keyboardType,
    this.validator,
    this.onTap,
    this.suffixIcon,
    this.showPassword = false,
    this.suffixPressed,
    this.textAlign,
    this.isPassword = false,
    this.readOnly,
    this.enabled,
    this.maxLines,
    this.onChange,
    this.onSaved,
    this.borderRadius,
    this.contentPadding,
  });

  @override
  Widget build(BuildContext context) {
    return isPassword == false
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (title != null)
                Padding(
                  padding: EdgeInsetsDirectional.only(bottom: 5.h),
                  child: Text(
                    title!,
                    style: AppTextStyles.dynamiccairoGoogleFont(
                      fontSize: 14.sp,
                      color: AppColors.blackColor,
                    ),
                  ),
                ),
              TextFormField(
                textAlign: textAlign ?? TextAlign.start,
                controller: controller,
                readOnly: readOnly ?? false,
                enabled: enabled ?? true,
                keyboardType: keyboardType,
                maxLines: maxLines,
                onChanged: onChange,
                validator: validator,
                onTap: onTap,
                onFieldSubmitted: onSaved,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  hintText: hintText,
                  contentPadding: EdgeInsetsDirectional.symmetric(
                      horizontal: contentPadding ?? 15.w, vertical: 10.h),
                  hintStyle: AppTextStyles.dynamiccairoGoogleFont(
                    fontSize: 13.sp,
                    color: AppColors.greyColor,
                  ),
                  suffixIcon: IconButton(
                    onPressed: suffixPressed,
                    icon: Icon(
                      suffixIcon,
                      color: AppColors.primaryColor,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(borderRadius ?? 10.r),
                    borderSide: BorderSide(color: AppColors.greyColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(borderRadius ?? 10.r),
                    borderSide: BorderSide(color: AppColors.primaryColor),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(borderRadius ?? 10.r),
                    borderSide: BorderSide(color: AppColors.greyColor),
                  ),
                ),
              ),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (title != null)
                Padding(
                  padding: EdgeInsetsDirectional.only(bottom: 5.h),
                  child: Text(
                    title!,
                    style: AppTextStyles.dynamiccairoGoogleFont(
                      color: AppColors.blackColor,
                      fontSize: 14.sp,
                    ),
                  ),
                ),
              TextFormField(
                controller: controller,
                enabled: enabled,
                keyboardType: keyboardType,
                onChanged: onChange,
                validator: validator,
                obscureText: !showPassword,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  hintText: hintText,
                  contentPadding: EdgeInsetsDirectional.symmetric(
                      horizontal: contentPadding ?? 15.w, vertical: 10.h),
                  hintStyle: AppTextStyles.dynamiccairoGoogleFont(
                    fontSize: 13.sp,
                    color: AppColors.greyColor,
                  ),
                  suffixIcon: IconButton(
                    onPressed: suffixPressed,
                    icon: Icon(
                      suffixIcon,
                      color: AppColors.primaryColor,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(borderRadius ?? 10.r),
                    borderSide: BorderSide(color: AppColors.greyColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(borderRadius ?? 10.r),
                    borderSide: BorderSide(color: AppColors.primaryColor),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(borderRadius ?? 10.r),
                    borderSide: BorderSide(color: AppColors.greyColor),
                  ),
                ),
              ),
            ],
          );
  }
}

class PhoneFormField extends StatelessWidget {
  final String? hintText;
  final String? title;
  final double? borderRadius;
  final double? contentPadding;
  final bool? readOnly;
  final bool? enabled;
  final String? Function(String?)? validator;
  final TextEditingController? controller;

  const PhoneFormField({
    super.key,
    this.hintText,
    this.title,
    this.borderRadius,
    this.contentPadding,
    this.readOnly,
    this.enabled,
    this.validator,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (title != null)
          Padding(
            padding: EdgeInsetsDirectional.only(bottom: 5.h),
            child: Text(
              title!,
              style: AppTextStyles.dynamiccairoGoogleFont(
                fontSize: 14.sp,
                color: AppColors.blackColor,
              ),
            ),
          ),
        TextFormField(
          controller: controller,
          readOnly: readOnly ?? false,
          enabled: enabled ?? true,
          keyboardType: TextInputType.phone,
          maxLength: 11,
          validator: validator,
          textInputAction: TextInputAction.next,
          // textAlign: TextAlign.center,
          decoration: InputDecoration(
            hintText: hintText,
            contentPadding: EdgeInsetsDirectional.symmetric(
                horizontal: contentPadding ?? 15.w, vertical: 10.h),
            hintStyle: AppTextStyles.dynamiccairoGoogleFont(
              fontSize: 13.sp,
              color: AppColors.greyColor,
            ),
            suffixIcon: Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.w),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "20+",
                    style: AppTextStyles.dynamiccairoGoogleFont(
                      fontSize: 12.sp,
                    ),
                  ),
                  SizedBox(width: 5.w),
                  Image.asset(
                    AppImages.egyptFlag,
                    width: 25.w,
                    height: 25.h,
                  ),
                ],
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius ?? 10.r),
              borderSide: BorderSide(color: AppColors.greyColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius ?? 10.r),
              borderSide: BorderSide(color: AppColors.primaryColor),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius ?? 10.r),
              borderSide: BorderSide(color: AppColors.greyColor),
            ),
          ),
        ),
      ],
    );
  }
}
