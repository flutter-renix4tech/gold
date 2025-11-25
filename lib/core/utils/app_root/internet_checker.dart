import 'package:aspire_tech/core/utils/app_colors/app_color.dart';
import 'package:aspire_tech/core/utils/app_strings/app_strings.dart';
import 'package:aspire_tech/core/utils/app_text_styles/app_text_styles.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class InternetCheckWidget extends StatefulWidget {
  const InternetCheckWidget({super.key});

  @override
  State<InternetCheckWidget> createState() => _InternetCheckWidgetState();
}

class _InternetCheckWidgetState extends State<InternetCheckWidget> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(20.r),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.wifi_off,
                size: 100.sp,
                color: AppColors.primaryColor,
              ),
              Row(
                children: [
                  SizedBox(height: 30.h),
                ],
              ),
              Text(
                AppStrings.failureNoInternet.tr(),
                textAlign: TextAlign.center,
                style: AppTextStyles.dynamiccairoGoogleFont(
                  fontSize: 20.sp,
                  color: AppColors.primaryColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
