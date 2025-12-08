import 'package:aspire_tech/core/utils/app_colors/app_color.dart';
import 'package:aspire_tech/core/utils/app_text_styles/app_text_styles.dart';
import 'package:aspire_tech/features/home/model/branch.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Modern card widget to display branch details
class BranchDetailsCard extends StatelessWidget {
  final Branch? branch;

  const BranchDetailsCard({
    super.key,
    required this.branch,
  });

  @override
  Widget build(BuildContext context) {
    // If no branch is selected, show placeholder
    if (branch == null) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF1A1A1A),
            const Color(0xFF252525),
            const Color(0xFF1A1A1A),
          ],
        ),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: AppColors.goldYellow.withOpacity(0.4),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.goldYellow.withOpacity(0.15),
            blurRadius: 25,
            spreadRadius: 3,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 15,
            spreadRadius: 1,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20.r),
        child: Container(
          padding: EdgeInsets.all(20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with branch name
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Branch icon with gradient background
                  Container(
                    padding: EdgeInsets.all(10.w),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.goldYellow.withOpacity(0.2),
                          AppColors.goldYellow.withOpacity(0.1),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(
                        color: AppColors.goldYellow.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: Icon(
                      Icons.store_rounded,
                      color: AppColors.goldYellow,
                      size: 26.sp,
                    ),
                  ),
                  // Branch name
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12.w),
                      child: Text(
                        branch!.name,
                        textAlign: TextAlign.right,
                        style: AppTextStyles.dynamiccairoGoogleFont(
                          fontSize: 19.sp,
                          color: AppColors.whiteColor,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 18.h),
              // Elegant divider
              Container(
                height: 1.5.h,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Colors.transparent,
                      AppColors.goldYellow.withOpacity(0.3),
                      AppColors.goldYellow.withOpacity(0.6),
                      AppColors.goldYellow.withOpacity(0.3),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
              SizedBox(height: 18.h),
              // Address section
              _buildDetailItem(
                icon: Icons.location_on_rounded,
                title: "العنوان",
                value: branch!.address,
              ),
              SizedBox(height: 14.h),
              // Phone section
              _buildDetailItem(
                icon: Icons.phone_rounded,
                title: "الهاتف",
                value: branch!.phone,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailItem({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Icon with modern design
        Container(
          padding: EdgeInsets.all(8.w),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.darkCard,
                AppColors.darkCard.withOpacity(0.8),
              ],
            ),
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(
              color: AppColors.goldYellow.withOpacity(0.25),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.goldYellow.withOpacity(0.1),
                blurRadius: 8,
                spreadRadius: 0,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Icon(
            icon,
            color: AppColors.goldYellow,
            size: 20.sp,
          ),
        ),
        SizedBox(width: 14.w),
        // Content
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                textAlign: TextAlign.right,
                style: AppTextStyles.dynamiccairoGoogleFont(
                  fontSize: 12.sp,
                  color: AppColors.goldYellow.withOpacity(0.9),
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                value,
                textAlign: TextAlign.right,
                style: AppTextStyles.dynamiccairoGoogleFont(
                  fontSize: 15.sp,
                  color: AppColors.whiteColor.withOpacity(0.95),
                  fontWeight: FontWeight.w400,
                  height: 1.4,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
