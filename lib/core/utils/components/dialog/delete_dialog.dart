import 'package:aspire_tech/core/utils/app_colors/app_color.dart';
import 'package:aspire_tech/core/utils/app_strings/app_strings.dart';
import 'package:aspire_tech/core/utils/app_text_styles/app_text_styles.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class DeleteAccountDialog extends StatelessWidget {
  const DeleteAccountDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10.r),
      ),
      title: Center(
        child: Text(
          AppStrings.deleteAccount.tr(),
          style: AppTextStyles.dynamiccairoGoogleFont(
            color: AppColors.primaryColor,
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      content: SizedBox(
        // width: MediaQuery.of(context).size.width * 0.8.w,
        // Set the width to 80% of the screen width
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppStrings.deleteAccountConfirmation.tr(),
              textAlign: TextAlign.center,
              style: AppTextStyles.dynamiccairoGoogleFont(
                color: Colors.black,
                fontSize: 14.sp,
              ),
            ),
            // SizedBox(height: 20.h),
          ],
        ),
      ),
      actions: [
        Center(
          child: Column(
            children: [
              InkWell(
                onTap: () {
                  Navigator.of(context).pop();
                },
                child: SizedBox(
                  height: 40.h,
                  width: double.infinity,
                  child: Center(
                    child: Text(
                      AppStrings.deleteAccount.tr(),
                      style: AppTextStyles.dynamiccairoGoogleFont(
                        color: Colors.red,
                        fontSize: 14.sp,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 5.h),
              InkWell(
                onTap: () {
                  Navigator.of(context).pop();
                },
                child: Container(
                  height: 40.h,
                  color: AppColors.primaryColor,
                  width: double.infinity,
                  child: Center(
                    child: Text(
                      AppStrings.dontDelete.tr(),
                      style: AppTextStyles.dynamiccairoGoogleFont(
                        color: AppColors.whiteColor,
                        fontSize: 14.sp,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
