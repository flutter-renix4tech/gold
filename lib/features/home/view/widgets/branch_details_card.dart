import 'dart:ui';
import 'package:aspire_tech/core/utils/app_colors/app_color.dart';
import 'package:aspire_tech/core/utils/app_text_styles/app_text_styles.dart';
import 'package:aspire_tech/features/home/model/branch.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Modern card widget to display branch details - Inspired by luxury jewelry design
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
      height: 90.h,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF020202),
            const Color(0xFF080808),
            const Color(0xFF0F0F0F),
          ],
          stops: const [0.0, 0.5, 1.0],
        ),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: AppColors.goldYellow.withOpacity(0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.goldYellow.withOpacity(0.15),
            blurRadius: 20,
            spreadRadius: 2,
            offset: const Offset(0, 5),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.5),
            blurRadius: 15,
            spreadRadius: 2,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20.r),
        child: Stack(
          children: [
            // Sparkle dots overlay
            Positioned.fill(
              child: CustomPaint(
                painter: SparklePainter(),
              ),
            ),
            // Main content
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              child: Row(
                children: [
                  // Left side - Main content
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Branch name - "أرض الذهب"
                        Text(
                          "أرض الذهب",
                          textAlign: TextAlign.right,
                          style: AppTextStyles.dynamiccairoGoogleFont(
                            fontSize: 14.sp,
                            color: AppColors.whiteColor,
                            fontWeight: FontWeight.bold,
                            height: 1.2,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        // Address
                        Text(
                          branch!.address,
                          textAlign: TextAlign.right,
                          style: AppTextStyles.dynamiccairoGoogleFont(
                            fontSize: 11.sp,
                            color: AppColors.whiteColor.withOpacity(0.8),
                            fontWeight: FontWeight.w400,
                            height: 1.3,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 4.h),
                        // Phone
                        Text(
                          branch!.phone,
                          textAlign: TextAlign.right,
                          style: AppTextStyles.dynamiccairoGoogleFont(
                            fontSize: 13.sp,
                            color: AppColors.goldYellow,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 12.w),
                  // Right side - Circular emblem/seal
                  Container(
                    width: 70.w,
                    height: 70.w,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white,
                          const Color(0xFFFAFAFA),
                        ],
                      ),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.black,
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.goldYellow.withOpacity(0.4),
                          blurRadius: 15,
                          spreadRadius: 2,
                        ),
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 10.w),
                        child: Text(
                          branch!.name,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.dynamiccairoGoogleFont(
                            fontSize: 11.sp,
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            height: 1.2,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Custom painter for sparkle dots effect
class SparklePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Add sparkle dots distributed across the entire container
    final sparklePaint = Paint()
      ..color = AppColors.goldYellow.withOpacity(0.3)
      ..style = PaintingStyle.fill;

    final random = DateTime.now().millisecondsSinceEpoch;

    // Increase number of dots for better coverage
    final numberOfDots = 30;

    // Distribute dots more evenly across the container
    for (int i = 0; i < numberOfDots; i++) {
      // Use different patterns to ensure coverage
      double x, y;

      if (i % 3 == 0) {
        // Grid-like distribution
        final cols = 6;
        final rows = 5;
        final col = i % cols;
        final row = (i ~/ cols) % rows;
        x = (col * size.width / cols) +
            (random * (i + 1) * 3) % (size.width / cols);
        y = (row * size.height / rows) +
            (random * (i + 1) * 5) % (size.height / rows);
      } else if (i % 3 == 1) {
        // Random distribution
        x = (random * (i + 1) * 7) % size.width;
        y = (random * (i + 1) * 11) % size.height;
      } else {
        // Edge and corner distribution
        final edge = i % 4;
        switch (edge) {
          case 0: // Top edge
            x = (random * (i + 1) * 13) % size.width;
            y = (random * (i + 1) * 3) % (size.height * 0.2);
            break;
          case 1: // Right edge
            x = size.width - ((random * (i + 1) * 3) % (size.width * 0.2));
            y = (random * (i + 1) * 13) % size.height;
            break;
          case 2: // Bottom edge
            x = (random * (i + 1) * 13) % size.width;
            y = size.height - ((random * (i + 1) * 3) % (size.height * 0.2));
            break;
          default: // Left edge
            x = (random * (i + 1) * 3) % (size.width * 0.2);
            y = (random * (i + 1) * 13) % size.height;
            break;
        }
      }

      // Ensure dots are within bounds
      x = x.clamp(2.0, size.width - 2.0);
      y = y.clamp(2.0, size.height - 2.0);

      // Vary dot sizes slightly for more natural look
      final dotSize = 1.2 + ((random * (i + 1) * 0.3) % 0.6);

      canvas.drawCircle(
        Offset(x, y),
        dotSize,
        sparklePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
