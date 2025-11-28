import 'package:aspire_tech/core/utils/app_colors/app_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Footer widget with continuously scrolling company logos
class FooterWidget extends StatelessWidget {
  final ScrollController scrollController;

  const FooterWidget({
    super.key,
    required this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    // Duplicate items for seamless loop
    final items = List.generate(8, (index) => index % 4);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFFE4B75E),
            const Color.fromARGB(255, 79, 62, 28),
          ],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(8.r),
          bottomRight: Radius.circular(8.r),
        ),
      ),
      padding: EdgeInsets.only(top: 4.h, bottom: 16.h),
      height: 70.h,
      child: ListView.builder(
        controller: scrollController,
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(), // Disable manual scroll
        itemCount: items.length,
        itemBuilder: (context, index) {
          return Container(
            width: 60.w,
            margin: EdgeInsets.symmetric(horizontal: 9.w),
            child: ClipOval(
              child: Image.asset(
                'assets/images/company.png',
                fit: BoxFit.cover,
                width: 60.w,
                height: 50.w,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 60.w,
                    height: 40.w,
                    decoration: BoxDecoration(
                      color: AppColors.goldYellow.withOpacity(0.3),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.business,
                      color: AppColors.goldYellow,
                      size: 30.sp,
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}





