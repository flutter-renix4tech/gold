import 'package:aspire_tech/core/utils/components/circular_progress_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../app_colors/app_color.dart';

class AppFunctions {
  static navigateTo({required context, required navigatedScreen}) =>
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => navigatedScreen,
        ),
      );

  static navigateToAndReplaceRoute(
          {required context, required navigatedScreen}) =>
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => navigatedScreen,
        ),
      );
  static navigateToAndRemoveRoutes(
          {required context, required navigatedScreen}) =>
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => navigatedScreen,
        ),
        (route) => false,
      );

  static popNavigate({required context}) => Navigator.pop(context);

  static Future<String> showDatePickerComponent(
      {required context, DateTime? firstDate, DateTime? lastDate}) async {
    final value = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate:
          firstDate ?? DateTime.now().subtract(const Duration(days: 10000)),
      lastDate: lastDate ?? DateTime.now().add(const Duration(days: 10000)),
    );
    if (value != null) {
      return value.toString().substring(0, 10);
    } else {
      return "";
    }
  }

  static Future<String> showTimePickerComponent({required context}) async {
    final value = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (value != null) {
      return value.hour < 10 && value.minute < 10
          ? "0${value.hour}:0${value.minute}"
          : value.hour < 10
              ? "0${value.hour}:${value.minute}"
              : value.minute < 10
                  ? "${value.hour}:0${value.minute}"
                  : "${value.hour}:${value.minute}";
    } else {
      return "";
    }
  }

  static showToast({required String text}) =>
      // Color? color
      Fluttertoast.showToast(
        msg: text,
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 1,
        backgroundColor: AppColors.primaryColor, //color ??
        textColor: AppColors.whiteColor,
        fontSize: 16.sp,
      );

  static showLoadingDialog({required context}) => showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => Center(
          child: Container(
            width: 100.w,
            height: 100.h,
            decoration: BoxDecoration(
              color: AppColors.whiteColor,
              borderRadius: BorderRadius.circular(15.sp),
            ),
            child: const LoadingProgressComponant(),
          ),
        ),
      );
}
