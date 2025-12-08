import 'package:aspire_tech/core/utils/app_colors/app_color.dart';
import 'package:aspire_tech/core/utils/app_text_styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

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
    return GestureDetector(
      onHorizontalDragEnd: (details) {
        if (details.primaryVelocity != null) {
          if (details.primaryVelocity! > 0) {
            if (selectedTab > 0) {
              onTabChanged(selectedTab - 1);
            }
          } else if (details.primaryVelocity! < 0) {
            if (selectedTab < 3) {
              onTabChanged(selectedTab + 1);
            }
          }
        }
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(
              color: AppColors.goldYellow,
              width: 1,
            ),
            borderRadius: BorderRadius.circular(50.r),
          ),
          padding: EdgeInsets.all(1.w),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(50.r),
            ),
            child: Row(
              children: [
                _buildTab("ذهب", 0),
                _buildTab("السبائك والعملات", 1),
                _buildTab("الأخبار", 2),
              ],
            ),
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
                fontSize: title.length > 20 ? 10.sp : 12.sp,
                color: AppColors.whiteColor,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
    );
  }
}
