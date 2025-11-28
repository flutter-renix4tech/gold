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
        pageBuilder: (context, animation, secondaryAnimation) {
          return GestureDetector(
            onTap: onDismiss,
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
                    child: Material(
                      color: Colors.transparent,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.darkCard,
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(
                            color: Colors.grey[700]!,
                            width: 1,
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: items.map((item) {
                            final isSelected = item == selectedItem;
                            return InkWell(
                              onTap: () {
                                Navigator.of(context).pop();
                                onItemSelected(item);
                              },
                              child: Container(
                                width: double.infinity,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 12.w,
                                  vertical: 8.h,
                                ),
                                color: isSelected
                                    ? AppColors.darkInput
                                    : Colors.transparent,
                                child: Row(
                                  children: [
                                    if (icon != null) ...[
                                      Icon(
                                        icon,
                                        color: AppColors.whiteColor,
                                        size: 16.sp,
                                      ),
                                      SizedBox(width: 8.w),
                                    ],
                                    Expanded(
                                      child: Text(
                                        getDisplayText(item),
                                        style: AppTextStyles
                                            .dynamiccairoGoogleFont(
                                          fontSize: 12.sp,
                                          color: AppColors.whiteColor,
                                          fontWeight: isSelected
                                              ? FontWeight.bold
                                              : FontWeight.normal,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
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
    ).then((_) => onDismiss());
  }
}





