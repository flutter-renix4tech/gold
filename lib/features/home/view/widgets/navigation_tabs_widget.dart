import 'package:aspire_tech/core/utils/app_colors/app_color.dart';
import 'package:aspire_tech/core/utils/app_text_styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Navigation tabs widget for switching between Gold, Gold Bars, and Gold Coins
class NavigationTabsWidget extends StatelessWidget {
  final int selectedTab;
  final ValueChanged<int> onTabChanged;

  const NavigationTabsWidget({
    super.key,
    required this.selectedTab,
    required this.onTabChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(
            color: AppColors.goldYellow,
            width: 1,
          ),
          borderRadius: BorderRadius.circular(50.r),
        ),
        padding: EdgeInsets.all(1.w), // Border width
        child: Container(
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(50.r),
          ),
          child: Row(
            children: [
              _buildTab("ذهب", 0),
              _buildTab("سبائك", 1),
              _buildTab("العملات الذهبية", 2),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTab(String title, int index) {
    final isSelected = selectedTab == index;
    return Expanded(
      child: InkWell(
        onTap: () => onTabChanged(index),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 8.h),
          decoration: BoxDecoration(
            border: Border.all(
              color: isSelected ? AppColors.goldYellow : Colors.transparent,
              width: 1,
            ),
            gradient: isSelected
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      const Color(0xFFE4B75E),
                      const Color.fromARGB(255, 82, 63, 26),
                    ],
                  )
                : null,
            color: isSelected ? null : Colors.transparent,
            borderRadius: BorderRadius.circular(50.r),
          ),
          child: Center(
            child: Text(
              title,
              style: AppTextStyles.dynamiccairoGoogleFont(
                fontSize: 10.sp,
                color: AppColors.whiteColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}













