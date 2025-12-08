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
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
      height: 160.h,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF020202),
            const Color(0xFF080808),
            const Color(0xFF0F0F0F),
            const Color(0xFF080808),
            const Color(0xFF020202),
          ],
          stops: const [0.0, 0.25, 0.5, 0.75, 1.0],
        ),
        borderRadius: BorderRadius.circular(30.r),
        border: Border.all(
          color: AppColors.goldYellow.withOpacity(0.25),
          width: 1.5,
        ),
        boxShadow: [
          // Outer glow
          BoxShadow(
            color: AppColors.goldYellow.withOpacity(0.2),
            blurRadius: 45,
            spreadRadius: 5,
            offset: const Offset(0, 15),
          ),
          // Main shadow
          BoxShadow(
            color: Colors.black.withOpacity(0.8),
            blurRadius: 35,
            spreadRadius: 3,
            offset: const Offset(0, 8),
          ),
          // Inner shadow effect
          BoxShadow(
            color: AppColors.goldYellow.withOpacity(0.05),
            blurRadius: 20,
            spreadRadius: -5,
            offset: const Offset(0, 0),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30.r),
        child: Stack(
          children: [
            // Shimmer/Sparkle effect overlay
            Positioned.fill(
              child: CustomPaint(
                painter: ShimmerPainter(),
              ),
            ),
            // Subtle radial gradient overlay for depth
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment.topRight,
                    radius: 1.5,
                    colors: [
                      AppColors.goldYellow.withOpacity(0.03),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            // Main content
            Container(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
              child: Row(
                children: [
                  // Left side - Main content
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Branch name - "أرض الذهب" with smaller font
                        Container(
                          padding: EdgeInsets.only(bottom: 6.h),
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color: AppColors.goldYellow.withOpacity(0.4),
                                width: 2,
                              ),
                            ),
                          ),
                          child: Text(
                            "أرض الذهب",
                            textAlign: TextAlign.right,
                            style: AppTextStyles.dynamiccairoGoogleFont(
                              fontSize: 18.sp,
                              color: AppColors.whiteColor,
                              fontWeight: FontWeight.bold,
                              height: 1.2,
                            ),
                          ),
                        ),
                        SizedBox(height: 8.h),
                        // Address - Simple text without card
                        Text(
                          branch!.address,
                          textAlign: TextAlign.right,
                          style: AppTextStyles.dynamiccairoGoogleFont(
                            fontSize: 15.sp,
                            color: AppColors.whiteColor,
                            fontWeight: FontWeight.w500,
                            height: 1.4,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        // Phone - Full width without card
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                          child: Text(
                            branch!.phone,
                            textAlign: TextAlign.center,
                            style: AppTextStyles.dynamiccairoGoogleFont(
                              fontSize: 20.sp,
                              color: AppColors.goldYellow,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 22.w),
                  // Right side - Circular emblem/seal with branch name only
                  Container(
                    width: 125.w,
                    height: 125.w,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white,
                          const Color(0xFFFAFAFA),
                          Colors.white,
                        ],
                      ),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.black,
                        width: 3.5,
                      ),
                      boxShadow: [
                        // Outer gold glow
                        BoxShadow(
                          color: AppColors.goldYellow.withOpacity(0.6),
                          blurRadius: 30,
                          spreadRadius: 5,
                        ),
                        // Main shadow
                        BoxShadow(
                          color: Colors.black.withOpacity(0.4),
                          blurRadius: 20,
                          spreadRadius: 3,
                        ),
                        // Inner highlight
                        BoxShadow(
                          color: AppColors.goldYellow.withOpacity(0.1),
                          blurRadius: 15,
                          spreadRadius: -3,
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        // Decorative dots on sides - enhanced
                        Positioned(
                          left: 12.w,
                          top: 0,
                          bottom: 0,
                          child: Center(
                            child: Container(
                              width: 7.w,
                              height: 7.w,
                              decoration: BoxDecoration(
                                color: Colors.black,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.3),
                                    blurRadius: 4,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          right: 12.w,
                          top: 0,
                          bottom: 0,
                          child: Center(
                            child: Container(
                              width: 7.w,
                              height: 7.w,
                              decoration: BoxDecoration(
                                color: Colors.black,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.3),
                                    blurRadius: 4,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        // Center content - Branch name only with better styling
                        Center(
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 18.w),
                            child: Text(
                              branch!.name,
                              textAlign: TextAlign.center,
                              style: AppTextStyles.dynamiccairoGoogleFont(
                                fontSize: 14.sp,
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                                height: 1.35,
                              ),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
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

/// Custom painter for shimmer/sparkle effect
class ShimmerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.transparent,
          AppColors.goldYellow.withOpacity(0.05),
          Colors.transparent,
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    // Draw wave-like shimmer effect
    final path = Path();
    path.moveTo(0, size.height * 0.4);
    path.quadraticBezierTo(
      size.width * 0.3,
      size.height * 0.35,
      size.width * 0.6,
      size.height * 0.45,
    );
    path.quadraticBezierTo(
      size.width * 0.9,
      size.height * 0.5,
      size.width,
      size.height * 0.45,
    );
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    canvas.drawPath(path, paint);

    // Add sparkle dots
    final sparklePaint = Paint()
      ..color = AppColors.goldYellow.withOpacity(0.3)
      ..style = PaintingStyle.fill;

    final random = DateTime.now().millisecondsSinceEpoch;
    for (int i = 0; i < 15; i++) {
      final x = (random * (i + 1) * 7) % size.width;
      final y = (random * (i + 1) * 11) % size.height;
      canvas.drawCircle(
        Offset(x, y),
        1.5,
        sparklePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
