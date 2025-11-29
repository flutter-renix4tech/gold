import 'package:aspire_tech/core/utils/app_colors/app_color.dart';
import 'package:aspire_tech/core/utils/app_images/app_images.dart';
import 'package:aspire_tech/core/utils/app_text_styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Header widget with app name, date, and location dropdowns
class HeaderWidget extends StatelessWidget {
  final String selectedGovernorate;
  final String selectedBranch;
  final String selectedMainBranch;
  final bool isGovernorateDropdownOpen;
  final bool isBranchDropdownOpen;
  final bool isMainBranchDropdownOpen;
  final GlobalKey governorateDropdownKey;
  final GlobalKey branchDropdownKey;
  final GlobalKey mainBranchDropdownKey;
  final DateTime? lastUpdateTime;
  final VoidCallback onGovernorateTap;
  final VoidCallback onBranchTap;
  final VoidCallback onMainBranchTap;

  const HeaderWidget({
    super.key,
    required this.selectedGovernorate,
    required this.selectedBranch,
    required this.selectedMainBranch,
    required this.isGovernorateDropdownOpen,
    required this.isBranchDropdownOpen,
    required this.isMainBranchDropdownOpen,
    required this.governorateDropdownKey,
    required this.branchDropdownKey,
    required this.mainBranchDropdownKey,
    this.lastUpdateTime,
    required this.onGovernorateTap,
    required this.onBranchTap,
    required this.onMainBranchTap,
  });

  /// Format date and time in Arabic format
  String _formatDateTime(DateTime dateTime) {
    final day = dateTime.day.toString().padLeft(2, '0');
    final month = dateTime.month.toString().padLeft(2, '0');
    final year = dateTime.year;
    final hour = dateTime.hour;
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'م' : 'ص';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);

    return '$day/$month/$year $displayHour:$minute $period';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color.fromARGB(255, 241, 199, 116), // ذهبي فاتح
            const Color(0xFF998151), // ذهبي متوسط
            const Color(0xFF998151).withOpacity(0.5), // ذهبي شفاف
            const Color(0xFF998151).withOpacity(0.0), // شفاف تماماً
          ],
          stops: const [0.0, 0.3, 0.7, 1.0],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.only(left: 0.w, top: 25.h, right: 10.w),
          child: Column(
            children: [
              // Main content row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            // Vault icon
                            Image.asset(
                              // AppImages.OpenlockerIcon,
                              AppImages.splashImage,

                              width: 24.w,
                              height: 24.h,
                            ),
                            SizedBox(width: 4.w),
                            // App name
                            Text(
                              "ارض الذهب",
                              style: AppTextStyles.dynamiccairoGoogleFont(
                                fontSize: 10.sp,
                                color: AppColors.whiteColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        // SizedBox(height: 4.h),
                        // Date and time - show last update time
                        Text(
                          lastUpdateTime != null
                              ? _formatDateTime(lastUpdateTime!)
                              : _formatDateTime(DateTime.now()),
                          style: AppTextStyles.dynamiccairoGoogleFont(
                            fontSize: 7.sp,
                            color: Colors.grey[300],
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 4.w),
                  // Left side (in Arabic layout): Dropdowns
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // المحافظه dropdown
                      Builder(
                        builder: (context) {
                          return InkWell(
                            key: governorateDropdownKey,
                            onTap: onGovernorateTap,
                            child: SizedBox(
                              width: 65.w,
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 6.w,
                                  vertical: 6.h,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        selectedGovernorate,
                                        style: AppTextStyles
                                            .dynamiccairoGoogleFont(
                                          fontSize: 7.sp,
                                          color: AppColors.whiteColor,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 1,
                                      ),
                                    ),
                                    SizedBox(width: 2.w),
                                    Icon(
                                      isGovernorateDropdownOpen
                                          ? Icons.keyboard_arrow_up
                                          : Icons.keyboard_arrow_down,
                                      color: AppColors.whiteColor,
                                      size: 16.sp,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      SizedBox(width: 3.w),
                      // الفرع dropdown
                      Builder(
                        builder: (context) {
                          return InkWell(
                            key: branchDropdownKey,
                            onTap: onBranchTap,
                            child: SizedBox(
                              width: 90.w,
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 6.w,
                                  vertical: 6.h,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        selectedBranch,
                                        style: AppTextStyles
                                            .dynamiccairoGoogleFont(
                                          fontSize: 7.sp,
                                          color: AppColors.whiteColor,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 1,
                                      ),
                                    ),
                                    SizedBox(width: 2.w),
                                    Icon(
                                      isBranchDropdownOpen
                                          ? Icons.keyboard_arrow_up
                                          : Icons.keyboard_arrow_down,
                                      color: AppColors.whiteColor,
                                      size: 16.sp,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      // SizedBox(width: 5.w),
                      // الفرع الرئيسي - الرياض dropdown with shop icon
                      Builder(
                        builder: (context) {
                          return InkWell(
                            key: mainBranchDropdownKey,
                            onTap: onMainBranchTap,
                            child: SizedBox(
                              width: 90.w,
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 6.w,
                                  vertical: 6.h,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // Shop iconمم
                                    Image.asset(
                                      "assets/images/iconoirshop.png",
                                      width: 14.w,
                                      height: 14.h,
                                    ),
                                    // Icon(
                                    //   Icons.store_outlined,
                                    //   color: AppColors.whiteColor,
                                    //   size: 16.sp,
                                    // ),
                                    SizedBox(width: 4.w),
                                    Expanded(
                                      child: Text(
                                        selectedMainBranch,
                                        style: AppTextStyles
                                            .dynamiccairoGoogleFont(
                                          fontSize: 7.sp,
                                          color: AppColors.whiteColor,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 1,
                                      ),
                                    ),
                                    SizedBox(width: 2.w),
                                    Icon(
                                      isMainBranchDropdownOpen
                                          ? Icons.keyboard_arrow_up
                                          : Icons.keyboard_arrow_down,
                                      color: AppColors.whiteColor,
                                      size: 16.sp,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
