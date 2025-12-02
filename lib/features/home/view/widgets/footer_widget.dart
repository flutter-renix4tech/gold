import 'package:aspire_tech/core/utils/app_colors/app_color.dart';
import 'package:aspire_tech/features/home/model/banner.dart' as banner_model;
import 'package:aspire_tech/features/home/view_model/cubit/banners_cubit.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer_animation/shimmer_animation.dart';
import 'package:url_launcher/url_launcher.dart';

class FooterWidget extends StatelessWidget {
  final ScrollController scrollController;
  final dynamic scrollService;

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

      // If link doesn't start with http/https, add base URL
      String fullUrl = url;
      if (!url.startsWith('http://') && !url.startsWith('https://')) {
        fullUrl = 'https://gold.renix4tech.com$url';
        debugPrint('   📝 تم إضافة base URL');
      }

      debugPrint('   Full URL: $fullUrl');

      final uri = Uri.parse(fullUrl);
      debugPrint('   Parsed URI: $uri');

      try {
        final launched = await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );
        if (launched) {
          debugPrint('   ✅ تم فتح الرابط بنجاح');
        } else {
          debugPrint('   ⚠️  فشل فتح الرابط (returned false)');
          await launchUrl(uri, mode: LaunchMode.platformDefault);
          debugPrint('   ✅ تم فتح الرابط باستخدام platformDefault');
        }
      } catch (launchError) {
        debugPrint('   ⚠️  خطأ في launchUrl: $launchError');
        try {
          await launchUrl(uri, mode: LaunchMode.platformDefault);
          debugPrint('   ✅ تم فتح الرابط باستخدام platformDefault (fallback)');
        } catch (e) {
          debugPrint('   ❌ فشل فتح الرابط بجميع الطرق: $e');
        }
      }

      debugPrint('═══════════════════════════════════════════════════════');
    } catch (e, stackTrace) {
      debugPrint('═══════════════════════════════════════════════════════');
      debugPrint('❌ FooterWidget: خطأ في فتح الرابط');
      debugPrint('   Error: $e');
      debugPrint('   StackTrace: $stackTrace');
      debugPrint('═══════════════════════════════════════════════════════');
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
            padding: EdgeInsets.only(top: 4.h, bottom: 16.h),
            height: 100.h,
            child: state is BannersLoading
                ? ListView.builder(
                    scrollDirection: Axis.horizontal,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: 3,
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

        return Container(
          padding: EdgeInsets.only(top: 4.h, bottom: 16.h),
          child: CarouselSlider.builder(
            itemCount: banners.length,
            itemBuilder: (context, index, realIndex) {
              final banner = banners[index];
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
                child: Container(
                  width: 280.w,
                  margin: EdgeInsets.symmetric(horizontal: 4.w),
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
                ),
              );
            },
            options: CarouselOptions(
              height: 80.h,
              viewportFraction: 0.75,
              initialPage: 0,
              enableInfiniteScroll: true,
              autoPlay: true,
              autoPlayInterval: const Duration(seconds: 3),
              autoPlayAnimationDuration: const Duration(milliseconds: 800),
              autoPlayCurve: Curves.fastOutSlowIn,
              enlargeCenterPage: true,
              enlargeFactor: 0.2,
              scrollDirection: Axis.horizontal,
            ),
          ),
        );
      },
    );
  }
}
