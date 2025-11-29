import 'package:aspire_tech/core/utils/app_colors/app_color.dart';
import 'package:aspire_tech/core/utils/app_text_styles/app_text_styles.dart';
import 'package:aspire_tech/features/home/model/branch.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Dialog to display branch details
class BranchDetailsDialog extends StatelessWidget {
  final Branch branch;

  const BranchDetailsDialog({
    super.key,
    required this.branch,
  });

  static void show(BuildContext context, Branch branch) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.5),
      builder: (context) => BranchDetailsDialog(branch: branch),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF947d4f), // dark brown
              const Color(0xFF6B4E37), // golden-brown
              const Color(0xFF6B4E37), // golden-brown
            ],
          ),
          borderRadius: BorderRadius.circular(34.r),
          border: Border.all(
            color: AppColors.goldYellow,
            width: 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header section with edit icon and branch name
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Edit icon on the left (in RTL, this is the left side)

                  // Branch name on the right (in RTL, this is the right side)
                  Expanded(
                    child: Text(
                      branch.name,
                      textAlign: TextAlign.right,
                      style: AppTextStyles.dynamiccairoGoogleFont(
                        fontSize: 16.sp,
                        color: AppColors.whiteColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.edit,
                    color: AppColors.boldGreyColor,
                    size: 20.sp,
                  ),
                ],
              ),
            ),
            // Divider
            Container(
              height: 1.h,
              margin: EdgeInsets.symmetric(horizontal: 16.w),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    Colors.transparent,
                    AppColors.goldYellow.withOpacity(0.6),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            // Address section
            _buildDetailRow(
              text: branch.address,
              icon: Icons.location_on,
            ),
            // Divider
            Container(
              height: 1.h,
              margin: EdgeInsets.symmetric(horizontal: 16.w),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    Colors.transparent,
                    AppColors.goldYellow.withOpacity(0.6),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            // Phone section
            _buildDetailRow(
              text: branch.phone,
              icon: Icons.phone,
            ),
            // Divider
            Container(
              height: 1.h,
              margin: EdgeInsets.symmetric(horizontal: 16.w),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    Colors.transparent,
                    AppColors.goldYellow.withOpacity(0.6),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            // Operating hours section (default value since not in model)
            _buildDetailRow(
              text: "السبت - الخميس : 9 صباحاً - 10 مساءً",
              icon: Icons.access_time,
            ),
            SizedBox(height: 16.h),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow({
    required String text,
    required IconData icon,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: AppColors.whiteColor,
            size: 18.sp,
          ),
          SizedBox(width: 12.w),

          // Text on the left (in RTL, this is the left side)
          Expanded(
            child: Text(
              text,
              textAlign: TextAlign.right,
              style: AppTextStyles.dynamiccairoGoogleFont(
                fontSize: 12.sp,
                color: AppColors.whiteColor,
                fontWeight: FontWeight.normal,
              ),
            ),
          ),
          // Icon on the right (in RTL, this is the right side)
        ],
      ),
    );
  }
}
