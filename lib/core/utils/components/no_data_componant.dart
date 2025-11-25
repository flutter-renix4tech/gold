import 'package:aspire_tech/core/utils/app_colors/app_color.dart';
import 'package:aspire_tech/core/utils/app_strings/app_strings.dart';
import 'package:aspire_tech/core/utils/app_text_styles/app_text_styles.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class NoDataTextComponant extends StatelessWidget {
  const NoDataTextComponant({
    super.key,
    this.logedIn = true,
  });
  final bool logedIn;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 40.h,
      child: Center(
        child: Text(
          logedIn == true
              ? AppStrings.noData.tr()
              : AppStrings.needToLogin.tr(),
          style: AppTextStyles.dynamiccairoGoogleFont(
            fontSize: logedIn == true ? 14.sp : 18.sp,
            color: AppColors.primaryColor,
          ),
        ),
      ),
    );
  }
}
