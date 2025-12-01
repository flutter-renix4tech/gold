import 'package:aspire_tech/core/utils/app_colors/app_color.dart';
import 'package:aspire_tech/features/home/model/banner.dart' as banner_model;
import 'package:aspire_tech/features/home/view_model/cubit/banners_cubit.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer_animation/shimmer_animation.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:aspire_tech/features/home/service/scroll_service.dart';

/// Footer widget with continuously scrolling company logos
class FooterWidget extends StatelessWidget {
  final ScrollController scrollController;
  final ScrollService? scrollService;

  const FooterWidget({
    super.key,
    required this.scrollController,
    this.scrollService,
  });

  Future<void> _launchUrl(String url) async {
    try {
      debugPrint('═══════════════════════════════════════════════════════');
      debugPrint('🔗 FooterWidget: بدء فتح الرابط');
      debugPrint('   Original URL: $url');

      // Stop scrolling when user taps on a banner
      scrollService?.stopContinuousScroll();
      debugPrint('   ✅ تم إيقاف الـ scroll');

      // If link doesn't start with http/https, add base URL
      String fullUrl = url;
      if (!url.startsWith('http://') && !url.startsWith('https://')) {
        fullUrl = 'https://gold.renix4tech.com$url';
        debugPrint('   📝 تم إضافة base URL');
      }

      debugPrint('   Full URL: $fullUrl');

      final uri = Uri.parse(fullUrl);
      debugPrint('   Parsed URI: $uri');

      // Try to launch URL directly without checking canLaunchUrl first
      // because canLaunchUrl may return false even for valid URLs
      try {
        final launched = await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );
        if (launched) {
          debugPrint('   ✅ تم فتح الرابط بنجاح');
        } else {
          debugPrint('   ⚠️  فشل فتح الرابط (returned false)');
          // Try with platform default mode as fallback
          await launchUrl(uri, mode: LaunchMode.platformDefault);
          debugPrint('   ✅ تم فتح الرابط باستخدام platformDefault');
        }
      } catch (launchError) {
        debugPrint('   ⚠️  خطأ في launchUrl: $launchError');
        // Try alternative launch mode
        try {
          await launchUrl(uri, mode: LaunchMode.platformDefault);
          debugPrint('   ✅ تم فتح الرابط باستخدام platformDefault (fallback)');
        } catch (e) {
          debugPrint('   ❌ فشل فتح الرابط بجميع الطرق: $e');
        }
      }

      // Resume scrolling after a delay
      Future.delayed(const Duration(seconds: 2), () {
        scrollService?.resumeContinuousScroll();
        debugPrint('   ✅ تم استئناف الـ scroll');
      });

      debugPrint('═══════════════════════════════════════════════════════');
    } catch (e, stackTrace) {
      // Handle error with detailed logging
      debugPrint('═══════════════════════════════════════════════════════');
      debugPrint('❌ FooterWidget: خطأ في فتح الرابط');
      debugPrint('   Error: $e');
      debugPrint('   StackTrace: $stackTrace');
      debugPrint('═══════════════════════════════════════════════════════');

      // Resume scrolling even if there's an error
      Future.delayed(const Duration(seconds: 1), () {
        scrollService?.resumeContinuousScroll();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BannersCubit, BannersState>(
      buildWhen: (previous, current) => previous != current,
      builder: (context, state) {
        List<banner_model.Banner> banners = [];

        if (state is BannersSuccess) {
          banners = state.banners;
        }

        if (banners.isEmpty) {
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
            height: 100.h,
            child: state is BannersLoading
                ? ListView.builder(
                    controller: scrollController,
                    scrollDirection: Axis.horizontal,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: 4,
                    itemBuilder: (context, index) {
                      return Container(
                        width: 280.w,
                        height: 80.h,
                        margin: EdgeInsets.symmetric(horizontal: 8.w),
                        child: Shimmer(
                          duration: const Duration(seconds: 2),
                          color: AppColors.goldYellow.withOpacity(0.3),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8.r),
                            child: Container(
                              width: 280.w,
                              height: 80.h,
                              decoration: BoxDecoration(
                                color: AppColors.goldYellow.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  )
                : const SizedBox.shrink(),
          );
        }

        // Duplicate items for seamless loop (multiply by 2 for better scrolling effect)
        final items = List.generate(
            banners.length * 2, (index) => banners[index % banners.length]);

        return Container(
          // decoration: BoxDecoration(
          //   gradient: LinearGradient(
          //     begin: Alignment.topCenter,
          //     end: Alignment.bottomCenter,
          //     colors: [
          //       const Color(0xFFE4B75E),
          //       const Color.fromARGB(255, 79, 62, 28),
          //     ],
          //   ),
          //   borderRadius: BorderRadius.only(
          //     bottomLeft: Radius.circular(8.r),
          //     bottomRight: Radius.circular(8.r),
          //   ),
          // ),
          padding: EdgeInsets.only(top: 4.h, bottom: 16.h),
          height: 100.h,
          child: Stack(
            children: [
              // ListView for displaying images
              ListView.builder(
                controller: scrollController,
                scrollDirection: Axis.horizontal,
                physics:
                    const NeverScrollableScrollPhysics(), // Disable manual scroll
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final banner = items[index];
                  return Container(
                    width: 280.w,
                    height: 80.h,
                    margin: EdgeInsets.symmetric(horizontal: 8.w),
                    alignment: Alignment.center,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8.r),
                      child: CachedNetworkImage(
                        imageUrl: banner.image,
                        fit: BoxFit.cover,
                        width: 280.w,
                        height: 80.h,
                        placeholder: (context, url) => Shimmer(
                          duration: const Duration(seconds: 2),
                          color: AppColors.goldYellow.withOpacity(0.3),
                          child: Container(
                            width: 280.w,
                            height: 80.h,
                            decoration: BoxDecoration(
                              color: AppColors.goldYellow.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                          ),
                        ),
                        errorWidget: (context, url, error) {
                          return Container(
                            width: 280.w,
                            height: 80.h,
                            decoration: BoxDecoration(
                              color: AppColors.goldYellow.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: Icon(
                              Icons.image_not_supported,
                              color: AppColors.goldYellow,
                              size: 40.sp,
                            ),
                          );
                        },
                      ),
                    ),
                  );
                },
              ),
              // Overlay GestureDetector to capture taps
              Positioned.fill(
                child: IgnorePointer(
                  ignoring: false,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final banner = items[index];
                      return GestureDetector(
                        onTap: () {
                          debugPrint(
                              '═══════════════════════════════════════════════════════');
                          debugPrint('👆 FooterWidget: تم الضغط على بانر');
                          debugPrint('   Banner ID: ${banner.id}');
                          debugPrint('   Banner Title: ${banner.title}');
                          debugPrint('   Banner Link: ${banner.link}');
                          debugPrint(
                              '═══════════════════════════════════════════════════════');
                          _launchUrl(banner.link);
                        },
                        behavior: HitTestBehavior.translucent,
                        child: Container(
                          width: 280.w,
                          height: 80.h,
                          margin: EdgeInsets.symmetric(horizontal: 8.w),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
