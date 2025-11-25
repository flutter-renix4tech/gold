import 'package:aspire_tech/core/utils/app_colors/app_color.dart';
import 'package:aspire_tech/core/utils/app_text_styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ErrorTextComponant extends StatelessWidget {
  const ErrorTextComponant({
    super.key,
    required this.msg,
  });
  final String msg;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        msg,
        textAlign: TextAlign.center,
        style: AppTextStyles.dynamiccairoGoogleFont(
          fontSize: 18.sp,
          color: AppColors.primaryColor,
        ),
      ),
    );
  }
}

class ErrorDialogComponant extends StatelessWidget {
  const ErrorDialogComponant({
    super.key,
    required this.msg,
  });
  final String msg;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 300.w,
      height: 350.h,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconButton(
            onPressed: () {
              Navigator.pop(context);
            },
            icon: Icon(
              Icons.close,
              size: 30.sp,
              color: AppColors.primaryColor,
            ),
          ),
          SizedBox(height: 50.h),
          ErrorTextComponant(msg: msg),
        ],
      ),
    );
  }
}
