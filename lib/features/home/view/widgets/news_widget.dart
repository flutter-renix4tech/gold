import 'package:aspire_tech/core/utils/app_colors/app_color.dart';
import 'package:aspire_tech/core/utils/app_text_styles/app_text_styles.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer_animation/shimmer_animation.dart';

class NewsWidget extends StatefulWidget {
  const NewsWidget({super.key});

  @override
  State<NewsWidget> createState() => _NewsWidgetState();
}

class _NewsWidgetState extends State<NewsWidget> {
  final Set<int> _expandedNews = {};

  void _toggleNews(int index) {
    setState(() {
      if (_expandedNews.contains(index)) {
        _expandedNews.remove(index);
      } else {
        _expandedNews.add(index);
      }
    });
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
          // News List
          ..._getStaticNews().asMap().entries.map((entry) {
            final index = entry.key;
            final news = entry.value;
            return _buildNewsCard(news, index);
          }),
          SizedBox(height: 16.h),
        ],
      ),
    );
  }

  Widget _buildNewsCard(Map<String, dynamic> news, int index) {
    final isExpanded = _expandedNews.contains(index);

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
          ClipRRect(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(16.r),
              topRight: Radius.circular(16.r),
            ),
            child: CachedNetworkImage(
              imageUrl: news['imageUrl'] ?? '',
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
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: AppColors.goldYellow.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(
                      color: AppColors.goldYellow,
                      width: 1,
                    ),
                  ),
                  child: Text(
                    news['category'] ?? 'أخبار الذهب',
                    style: AppTextStyles.dynamiccairoGoogleFont(
                      fontSize: 10.sp,
                      color: AppColors.goldYellow,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
                // Title
                Text(
                  news['title'] ?? '',
                  style: AppTextStyles.dynamiccairoGoogleFont(
                    fontSize: 16.sp,
                    color: AppColors.whiteColor,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 8.h),
                // Description
                AnimatedCrossFade(
                  firstChild: Text(
                    news['description'] ?? '',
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
                      Text(
                        news['description'] ?? '',
                        style: AppTextStyles.dynamiccairoGoogleFont(
                          fontSize: 12.sp,
                          color: Colors.grey[400],
                        ),
                      ),
                      if (news['fullContent'] != null) ...[
                        SizedBox(height: 12.h),
                        Text(
                          news['fullContent'] ?? '',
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
                          news['date'] ?? '',
                          style: AppTextStyles.dynamiccairoGoogleFont(
                            fontSize: 10.sp,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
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

  List<Map<String, dynamic>> _getStaticNews() {
    return [
      {
        'title': 'ارتفاع أسعار الذهب عالمياً بعد قرارات البنك المركزي',
        'description':
            'شهدت أسعار الذهب ارتفاعاً ملحوظاً في الأسواق العالمية اليوم بعد إعلان البنك المركزي عن قرارات جديدة تتعلق بأسعار الفائدة. وارتفع سعر الأونصة إلى مستويات قياسية جديدة.',
        'fullContent':
            'أعلن البنك المركزي اليوم عن قرارات جديدة تتعلق بأسعار الفائدة، مما أدى إلى ارتفاع ملحوظ في أسعار الذهب عالمياً. وصل سعر الأونصة إلى مستويات قياسية جديدة، حيث تجاوز حاجز 2100 دولار للأونصة الواحدة.\n\nيعزو المحللون هذا الارتفاع إلى عدة عوامل منها: التضخم المتزايد، عدم الاستقرار الاقتصادي في بعض المناطق، والطلب المتزايد على الذهب كملاذ آمن للاستثمار.\n\nمن المتوقع أن يستمر هذا الاتجاه في الفترة القادمة، خاصة مع تزايد المخاوف الاقتصادية العالمية والتقلبات في أسواق العملات.',
        'date': 'منذ ساعتين',
        'category': 'أخبار عالمية',
        'imageUrl':
            'https://images.unsplash.com/photo-1611974789855-9c2a0a7236a3?w=800&q=80',
      },
      {
        'title': 'توقعات بنمو الطلب على الذهب في الربع الأول من 2025',
        'description':
            'يتوقع خبراء السوق نمواً في الطلب على الذهب خلال الربع الأول من العام القادم، مدفوعاً بعوامل اقتصادية متعددة وتزايد الاستثمار في المعادن الثمينة كملاذ آمن.',
        'fullContent':
            'أصدرت مؤسسة تحليل السوق العالمية تقريراً مفصلاً يتوقع نمواً قوياً في الطلب على الذهب خلال الربع الأول من عام 2025. التقرير يشير إلى أن الطلب سيرتفع بنسبة تتراوح بين 8% إلى 12% مقارنة بالفترة نفسها من العام الحالي.\n\nالعوامل الرئيسية التي تساهم في هذا النمو تشمل:\n• تزايد الاستثمار المؤسسي في الذهب\n• ارتفاع الطلب من الأسواق الآسيوية\n• استخدام الذهب في الصناعات التكنولوجية\n• التقلبات الاقتصادية العالمية\n\nيوصي الخبراء المستثمرين بالاستعداد لهذا النمو من خلال تنويع محافظهم الاستثمارية.',
        'date': 'منذ 5 ساعات',
        'category': 'تحليل السوق',
        'imageUrl':
            'https://images.unsplash.com/photo-1579621970563-ebec7560ff3e?w=800&q=80',
      },
      {
        'title': 'مصر تسجل أعلى مستويات شراء للذهب في الشهر الماضي',
        'description':
            'سجلت السوق المصرية أعلى مستويات شراء للذهب خلال الشهر الماضي، حيث شهدت زيادة في الطلب على السبائك والعملات الذهبية بنسبة 15% مقارنة بالشهر السابق.',
        'fullContent':
            'أعلنت جمعية تجار الذهب في مصر عن تسجيل أعلى مستويات شراء للذهب خلال الشهر الماضي، حيث شهدت السوق المصرية زيادة في الطلب على السبائك والعملات الذهبية بنسبة 15% مقارنة بالشهر السابق.\n\nالزيادة شملت:\n• السبائك الذهبية: ارتفاع بنسبة 18%\n• العملات الذهبية: ارتفاع بنسبة 12%\n• المجوهرات: ارتفاع بنسبة 10%\n\nيعزو التجار هذا الارتفاع إلى عدة عوامل منها: الاستعداد للمناسبات القادمة، الاستثمار كملاذ آمن، والثقة المتزايدة في الذهب كأداة حفظ قيمة.\n\nمن المتوقع أن يستمر هذا الاتجاه خلال الأشهر القادمة، خاصة مع اقتراب مواسم الأعياد والمناسبات.',
        'date': 'منذ يوم',
        'category': 'أخبار محلية',
        'imageUrl':
            'https://images.unsplash.com/photo-1594736797933-d0c0d0b8a0b8?w=800&q=80',
      },
      {
        'title': 'تأثير التضخم على أسعار الذهب في المنطقة العربية',
        'description':
            'يستمر الذهب في لعب دور مهم كملاذ آمن في ظل التحديات الاقتصادية الحالية. يشهد السوق العربي استقراراً نسبياً في الأسعار مع توقعات بتقلبات محدودة خلال الفترة القادمة.',
        'fullContent':
            'أصدر مركز الدراسات الاقتصادية العربية تقريراً شاملاً حول تأثير التضخم على أسعار الذهب في المنطقة العربية. التقرير يشير إلى أن الذهب يستمر في لعب دور مهم كملاذ آمن في ظل التحديات الاقتصادية الحالية.\n\nالنتائج الرئيسية:\n• استقرار نسبي في أسعار الذهب في معظم الأسواق العربية\n• زيادة الطلب على الذهب كأداة حماية من التضخم\n• توقعات بتقلبات محدودة خلال الفترة القادمة\n\nالدول التي شهدت أعلى نمو في الطلب:\n1. مصر\n2. السعودية\n3. الإمارات العربية المتحدة\n4. الكويت\n\nيوصي التقرير المستثمرين بمراقبة مؤشرات التضخم واتخاذ قرارات استثمارية مدروسة.',
        'date': 'منذ يومين',
        'category': 'تحليل اقتصادي',
        'imageUrl':
            'https://images.unsplash.com/photo-1559827260-dc66d52bef19?w=800&q=80',
      },
      {
        'title': 'نصائح للمستثمرين: متى تشتري ومتى تبيع الذهب؟',
        'description':
            'يقدم خبراء الاستثمار نصائح مهمة للمستثمرين حول التوقيت الأمثل لشراء وبيع الذهب، مع التركيز على استراتيجيات طويلة الأمد وتجنب التقلبات قصيرة المدى.',
        'fullContent':
            'جمعنا آراء نخبة من خبراء الاستثمار لتقديم نصائح شاملة للمستثمرين حول التوقيت الأمثل لشراء وبيع الذهب.\n\nنصائح الشراء:\n• اشترِ الذهب عندما تكون الأسعار في انخفاض نسبي\n• استثمر جزءاً من محفظتك (5-10%) في الذهب\n• ركز على الاستثمار طويل الأمد (5 سنوات فأكثر)\n• اختر السبائك والعملات الذهبية للمستثمرين الجادين\n\nنصائح البيع:\n• لا تبيع في حالة الذعر أو التقلبات القصيرة\n• فكر في البيع عندما تحقق هدفك الاستثماري\n• استخدم استراتيجية الشراء التدريجي والبيع التدريجي\n• تجنب التداول اليومي إلا للمحترفين\n\nقواعد ذهبية:\n1. الذهب استثمار طويل الأمد، ليس للتداول اليومي\n2. التنويع هو المفتاح: لا تضع كل بيضك في سلة واحدة\n3. راقب السوق لكن لا تتفاعل مع كل تقلب\n4. استشر خبيراً قبل اتخاذ قرارات استثمارية كبيرة',
        'date': 'منذ 3 أيام',
        'category': 'نصائح استثمارية',
        'imageUrl':
            'https://images.unsplash.com/photo-1606166186600-4e0a4c4b0b5a?w=800&q=80',
      },
    ];
  }
}
