import 'package:aspire_tech/core/utils/app_colors/app_color.dart';
import 'package:aspire_tech/core/utils/app_text_styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Helper class for showing dropdown menus
class DropdownHelper {
  /// Show a dropdown menu at a specific position with generic type support
  static void showDropdown<T>({
    required BuildContext context,
    required GlobalKey key,
    required List<T> items,
    required T? selectedItem,
    required String Function(T) getDisplayText,
    required ValueChanged<T> onItemSelected,
    required VoidCallback onDismiss,
    IconData? icon,
  }) {
    final RenderBox? renderBox =
        key.currentContext?.findRenderObject() as RenderBox?;
    final size = renderBox?.size ?? Size.zero;
    final offset = renderBox?.localToGlobal(Offset.zero) ?? Offset.zero;

    Navigator.of(context)
        .push(
          PageRouteBuilder(
            opaque: false,
            barrierColor: Colors.black.withOpacity(0.3),
            barrierDismissible: true,
            pageBuilder: (context, animation, secondaryAnimation) {
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  Navigator.of(context).pop();
                },
                child: Container(
                  color: Colors.transparent,
                  child: Stack(
                    children: [
                      Positioned(
                        top: offset.dy + size.height + 4,
                        right: MediaQuery.of(context).size.width -
                            offset.dx -
                            size.width,
                        width: size.width,
                        child: GestureDetector(
                          onTap: () {}, // Absorb taps on dropdown content
                          child: Material(
                            color: Colors.transparent,
                            child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  const Color(0xFF3D2817), // dark brown
                                  const Color(0xFF6B4E37), // golden-brown
                                  const Color(0xFF6B4E37), // golden-brown
                                ],
                              ),
                              border: Border.all(
                                color: AppColors.goldYellow,
                                width: 1,
                              ),
                              borderRadius: BorderRadius.circular(0.r),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: items.asMap().entries.map((entry) {
                                final index = entry.key;
                                final item = entry.value;
                                final isSelected = item == selectedItem;
                                final isLast = index == items.length - 1;

                                return Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    InkWell(
                                      onTap: () {
                                        Navigator.of(context).pop();
                                        onItemSelected(item);
                                      },
                                      borderRadius: BorderRadius.circular(0.r),
                                      child: Container(
                                        width: double.infinity,
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 8.w,
                                          vertical: 10.h,
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons.location_on,
                                              color: AppColors.whiteColor,
                                              size: 9.sp,
                                            ),
                                            Expanded(
                                              child: Text(
                                                getDisplayText(item),
                                                textAlign: TextAlign.center,
                                                style: AppTextStyles
                                                    .dynamiccairoGoogleFont(
                                                  fontSize: 8.sp,
                                                  color: AppColors.whiteColor,
                                                  fontWeight: isSelected
                                                      ? FontWeight.bold
                                                      : FontWeight.normal,
                                                ),
                                              ),
                                            ),
                                            // Location pin icon on the right
                                          ],
                                        ),
                                      ),
                                    ),
                                    // Golden divider line (except for last item)
                                    if (!isLast)
                                      Container(
                                        height: 1.h,
                                        margin: EdgeInsets.symmetric(
                                            horizontal: 8.w),
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.centerLeft,
                                            end: Alignment.centerRight,
                                            colors: [
                                              Colors.transparent,
                                              AppColors.goldYellow
                                                  .withOpacity(0.6),
                                              Colors.transparent,
                                            ],
                                          ),
                                        ),
                                      ),
                                  ],
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                      ),
                    ),
                    ],
                  ),
                ),
              );
            },
          ),
        )
        .then((_) => onDismiss());
  }
}
