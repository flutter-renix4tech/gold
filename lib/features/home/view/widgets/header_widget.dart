import 'package:aspire_tech/core/utils/app_colors/app_color.dart';
import 'package:aspire_tech/core/utils/app_images/app_images.dart';
import 'package:aspire_tech/core/utils/app_text_styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HeaderWidget extends StatefulWidget {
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

  @override
  State<HeaderWidget> createState() => _HeaderWidgetState();
}

class _HeaderWidgetState extends State<HeaderWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _blinkController;
  late Animation<double> _blinkAnimation;

  @override
  void initState() {
    super.initState();
    _blinkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
    _blinkAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _blinkController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _blinkController.dispose();
    super.dispose();
  }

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
            const Color.fromARGB(255, 241, 199, 116),
            const Color(0xFF998151),
            const Color(0xFF998151).withOpacity(0.5),
            const Color(0xFF998151).withOpacity(0.0),
          ],
          stops: const [0.0, 0.3, 0.7, 1.0],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Padding(
              padding: EdgeInsets.only(left: 0.w, top: 22.h, right: 20.w),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Image.asset(
                                  AppImages.splashImage,
                                  width: 24.w,
                                  height: 24.h,
                                ),
                                SizedBox(width: 4.w),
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
                            Text(
                              widget.lastUpdateTime != null
                                  ? _formatDateTime(widget.lastUpdateTime!)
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
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Builder(
                            builder: (context) {
                              return InkWell(
                                key: widget.governorateDropdownKey,
                                onTap: widget.onGovernorateTap,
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
                                            widget.selectedGovernorate,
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
                                          widget.isGovernorateDropdownOpen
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
                          Builder(
                            builder: (context) {
                              return InkWell(
                                key: widget.branchDropdownKey,
                                onTap: widget.onBranchTap,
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
                                            widget.selectedBranch,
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
                                          widget.isBranchDropdownOpen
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
                          Builder(
                            builder: (context) {
                              return InkWell(
                                key: widget.mainBranchDropdownKey,
                                onTap: widget.onMainBranchTap,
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
                                        Image.asset(
                                          "assets/images/iconoirshop.png",
                                          width: 14.w,
                                          height: 14.h,
                                        ),
                                        SizedBox(width: 4.w),
                                        Expanded(
                                          child: Text(
                                            widget.selectedMainBranch,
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
                                          widget.isMainBranchDropdownOpen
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
            Positioned(
              top: 8.h,
              left: 8.w,
              child: AnimatedBuilder(
                animation: _blinkAnimation,
                builder: (context, child) {
                  return Opacity(
                    opacity: _blinkAnimation.value,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 6.w,
                        vertical: 2.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(8.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.red.withOpacity(0.5),
                            blurRadius: 4,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6.w,
                            height: 6.w,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            "LIVE",
                            style: AppTextStyles.dynamiccairoGoogleFont(
                              fontSize: 8.sp,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
