import 'package:aspire_tech/core/utils/app_colors/app_color.dart';
import 'package:aspire_tech/core/utils/app_text_styles/app_text_styles.dart';
import 'package:aspire_tech/features/home/model/blog.dart';
import 'package:aspire_tech/features/home/view_model/cubit/blogs_cubit.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:html/parser.dart' as html_parser;
import 'package:shimmer_animation/shimmer_animation.dart';

class NewsWidget extends StatefulWidget {
  const NewsWidget({super.key});

  @override
  State<NewsWidget> createState() => _NewsWidgetState();
}

class _NewsWidgetState extends State<NewsWidget> {
  final Set<int> _expandedNews = {};

  @override
  void initState() {
    super.initState();
    // Fetch blogs when widget is initialized
    context.read<BlogsCubit>().fetchBlogs();
  }

  void _toggleNews(int index) {
    setState(() {
      if (_expandedNews.contains(index)) {
        _expandedNews.remove(index);
      } else {
        _expandedNews.add(index);
      }
    });
  }

  String _formatDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) {
      return 'تاريخ غير محدد';
    }
    try {
      final date = DateTime.parse(dateString);
      final now = DateTime.now();
      final difference = now.difference(date);

      if (difference.inDays > 0) {
        return 'منذ ${difference.inDays} ${difference.inDays == 1 ? 'يوم' : 'أيام'}';
      } else if (difference.inHours > 0) {
        return 'منذ ${difference.inHours} ${difference.inHours == 1 ? 'ساعة' : 'ساعات'}';
      } else if (difference.inMinutes > 0) {
        return 'منذ ${difference.inMinutes} ${difference.inMinutes == 1 ? 'دقيقة' : 'دقائق'}';
      } else {
        return 'الآن';
      }
    } catch (e) {
      return dateString;
    }
  }

  String _stripHtmlTags(String? htmlString) {
    if (htmlString == null || htmlString.isEmpty) {
      return '';
    }
    final document = html_parser.parse(htmlString);
    return document.body?.text ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 16.h),
          // Header
          Row(
            children: [
              Icon(
                Icons.newspaper,
                color: AppColors.goldYellow,
                size: 24.sp,
              ),
              SizedBox(width: 8.w),
              Text(
                "أحدث أخبار الذهب",
                style: AppTextStyles.dynamiccairoGoogleFont(
                  fontSize: 18.sp,
                  color: AppColors.whiteColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          // News List from API
          BlocBuilder<BlogsCubit, BlogsState>(
            builder: (context, state) {
              if (state is BlogsLoading) {
                return Column(
                  children: List.generate(3, (index) => _buildLoadingCard()),
                );
              } else if (state is BlogsSuccess) {
                if (state.blogs.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 32.h),
                      child: Text(
                        'لا توجد مقالات متاحة',
                        style: AppTextStyles.dynamiccairoGoogleFont(
                          fontSize: 14.sp,
                          color: Colors.grey[400],
                        ),
                      ),
                    ),
                  );
                }
                return Column(
                  children: state.blogs.asMap().entries.map((entry) {
                    final index = entry.key;
                    final blog = entry.value;
                    return _buildNewsCard(blog, index);
                  }).toList(),
                );
              } else if (state is BlogsError) {
                return Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 32.h),
                    child: Column(
                      children: [
                        Icon(
                          Icons.error_outline,
                          color: Colors.red,
                          size: 48.sp,
                        ),
                        SizedBox(height: 16.h),
                        Text(
                          state.message,
                          style: AppTextStyles.dynamiccairoGoogleFont(
                            fontSize: 14.sp,
                            color: Colors.red,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 16.h),
                        ElevatedButton(
                          onPressed: () {
                            context.read<BlogsCubit>().fetchBlogs();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.goldYellow,
                          ),
                          child: Text(
                            'إعادة المحاولة',
                            style: AppTextStyles.dynamiccairoGoogleFont(
                              fontSize: 14.sp,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
          SizedBox(height: 16.h),
        ],
      ),
    );
  }

  Widget _buildLoadingCard() {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF3F3F46).withOpacity(0.3),
            Colors.black.withOpacity(0.3),
          ],
        ),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: AppColors.goldYellow.withOpacity(0.5),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Shimmer(
            duration: const Duration(seconds: 2),
            color: AppColors.goldYellow.withOpacity(0.3),
            child: Container(
              height: 180.h,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.goldYellow.withOpacity(0.2),
                    AppColors.goldYellow.withOpacity(0.05),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Shimmer(
                  duration: const Duration(seconds: 2),
                  color: AppColors.goldYellow.withOpacity(0.3),
                  child: Container(
                    height: 20.h,
                    width: 80.w,
                    decoration: BoxDecoration(
                      color: Colors.grey[800],
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
                Shimmer(
                  duration: const Duration(seconds: 2),
                  color: AppColors.goldYellow.withOpacity(0.3),
                  child: Container(
                    height: 24.h,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.grey[800],
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                ),
                SizedBox(height: 8.h),
                Shimmer(
                  duration: const Duration(seconds: 2),
                  color: AppColors.goldYellow.withOpacity(0.3),
                  child: Container(
                    height: 16.h,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.grey[800],
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNewsCard(Blog blog, int index) {
    final isExpanded = _expandedNews.contains(index);
    final excerpt = _stripHtmlTags(blog.excerpt);
    final content = _stripHtmlTags(blog.content);

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF3F3F46).withOpacity(0.3),
            Colors.black.withOpacity(0.3),
          ],
        ),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: AppColors.goldYellow.withOpacity(0.5),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // News Image from Internet
          if (blog.image != null && blog.image!.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16.r),
                topRight: Radius.circular(16.r),
              ),
              child: CachedNetworkImage(
                imageUrl: blog.image!,
                height: 180.h,
                width: double.infinity,
                fit: BoxFit.cover,
                placeholder: (context, url) => Shimmer(
                  duration: const Duration(seconds: 2),
                  color: AppColors.goldYellow.withOpacity(0.3),
                  child: Container(
                    height: 180.h,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          AppColors.goldYellow.withOpacity(0.2),
                          AppColors.goldYellow.withOpacity(0.05),
                        ],
                      ),
                    ),
                  ),
                ),
                errorWidget: (context, url, error) => Container(
                  height: 180.h,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppColors.goldYellow.withOpacity(0.2),
                        AppColors.goldYellow.withOpacity(0.05),
                      ],
                    ),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.image_not_supported,
                      color: AppColors.goldYellow.withOpacity(0.5),
                      size: 48.sp,
                    ),
                  ),
                ),
              ),
            ),
          // News Content
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Category Badge
                if (blog.category != null && blog.category!.isNotEmpty)
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                    decoration: BoxDecoration(
                      color: AppColors.goldYellow.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8.r),
                      border: Border.all(
                        color: AppColors.goldYellow,
                        width: 1,
                      ),
                    ),
                    child: Text(
                      blog.category!,
                      style: AppTextStyles.dynamiccairoGoogleFont(
                        fontSize: 10.sp,
                        color: AppColors.goldYellow,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                if (blog.category != null && blog.category!.isNotEmpty)
                  SizedBox(height: 12.h),
                // Title
                Text(
                  blog.title,
                  style: AppTextStyles.dynamiccairoGoogleFont(
                    fontSize: 16.sp,
                    color: AppColors.whiteColor,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 8.h),
                // Description/Content
                AnimatedCrossFade(
                  firstChild: Text(
                    excerpt.isNotEmpty ? excerpt : content,
                    style: AppTextStyles.dynamiccairoGoogleFont(
                      fontSize: 12.sp,
                      color: Colors.grey[400],
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  secondChild: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (excerpt.isNotEmpty)
                        Text(
                          excerpt,
                          style: AppTextStyles.dynamiccairoGoogleFont(
                            fontSize: 12.sp,
                            color: Colors.grey[400],
                          ),
                        ),
                      if (content.isNotEmpty && content != excerpt) ...[
                        if (excerpt.isNotEmpty) SizedBox(height: 12.h),
                        Text(
                          content,
                          style: AppTextStyles.dynamiccairoGoogleFont(
                            fontSize: 12.sp,
                            color: Colors.grey[300],
                            height: 1.6,
                          ),
                        ),
                      ],
                    ],
                  ),
                  crossFadeState: isExpanded
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,
                  duration: const Duration(milliseconds: 300),
                ),
                SizedBox(height: 12.h),
                // Date and Read More
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          color: Colors.grey[500],
                          size: 14.sp,
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          _formatDate(blog.publishedAt ?? blog.createdAt),
                          style: AppTextStyles.dynamiccairoGoogleFont(
                            fontSize: 10.sp,
                            color: Colors.grey[500],
                          ),
                        ),
                        if (blog.readingTime > 0) ...[
                          SizedBox(width: 8.w),
                          Icon(
                            Icons.book,
                            color: Colors.grey[500],
                            size: 14.sp,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            '${blog.readingTime} دقائق',
                            style: AppTextStyles.dynamiccairoGoogleFont(
                              fontSize: 10.sp,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (content.isNotEmpty)
                      InkWell(
                        onTap: () => _toggleNews(index),
                        child: Row(
                          children: [
                            Text(
                              isExpanded ? 'اقرأ أقل' : 'اقرأ المزيد',
                              style: AppTextStyles.dynamiccairoGoogleFont(
                                fontSize: 12.sp,
                                color: AppColors.goldYellow,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(width: 4.w),
                            AnimatedRotation(
                              turns: isExpanded ? 0.5 : 0,
                              duration: const Duration(milliseconds: 300),
                              child: Icon(
                                Icons.keyboard_arrow_down,
                                color: AppColors.goldYellow,
                                size: 20.sp,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
