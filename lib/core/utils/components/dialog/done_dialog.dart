import 'package:aspire_tech/core/utils/app_colors/app_color.dart';
import 'package:aspire_tech/core/utils/app_strings/app_strings.dart';
import 'package:aspire_tech/core/utils/app_text_styles/app_text_styles.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class DoneDialogComponant extends StatelessWidget {
  const DoneDialogComponant({
    super.key,
    required this.title,
    this.onTap,
  });
  final String title;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 10.w),
        decoration: BoxDecoration(
          color: AppColors.whiteColor,
          borderRadius: BorderRadius.circular(15.sp),
        ),
        child: Material(
          borderRadius: BorderRadius.circular(15.sp),
          color: AppColors.whiteColor,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 10.h),
              Icon(
                Icons.check_circle,
                size: 50.sp,
                color: AppColors.primaryColor,
              ),
              SizedBox(height: 10.h),
              Text(
                title,
                style: AppTextStyles.dynamiccairoGoogleFont(
                  fontSize: 16.sp,
                ),
              ),
              SizedBox(height: 20.h),
              InkWell(
                onTap: onTap ?? () => Navigator.pop(context),
                child: Container(
                  height: 50.h,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor,
                    borderRadius: BorderRadius.circular(15.sp),
                  ),
                  child: Center(
                    child: Text(
                      AppStrings.done.tr(),
                      style: AppTextStyles.dynamiccairoGoogleFont(
                        fontSize: 18.sp,
                        color: AppColors.whiteColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
