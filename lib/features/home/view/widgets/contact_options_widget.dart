import 'package:aspire_tech/core/utils/app_colors/app_color.dart';
import 'package:aspire_tech/core/utils/app_images/app_images.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';

class ContactOptionsWidget {
  /// Show contact options bottom sheet
  static void showContactOptionsBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A1A),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20.r),
              topRight: Radius.circular(20.r),
            ),
          ),
          padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Container(
                width: 40.w,
                height: 2.h,
                decoration: BoxDecoration(
                  color: AppColors.goldYellow,
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
              SizedBox(height: 16.h),
              // Icons in a row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Phone call option
                  InkWell(
                    onTap: () {
                      Navigator.pop(context);
                      _makePhoneCall("+201066622401");
                    },
                    child: Container(
                      width: 70.w,
                      height: 70.h,
                      decoration: BoxDecoration(
                        color: AppColors.goldYellow.withOpacity(0.1),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.goldYellow,
                          width: 2,
                        ),
                      ),
                      child: Icon(
                        Icons.phone,
                        color: AppColors.goldYellow,
                        size: 32.sp,
                      ),
                    ),
                  ),
                  // WhatsApp option
                  InkWell(
                    onTap: () {
                      Navigator.pop(context);
                      _openWhatsApp("+201066622401");
                    },
                    child: Container(
                      width: 70.w,
                      height: 70.h,
                      decoration: BoxDecoration(
                        color: const Color(0xFF25D366).withOpacity(0.1),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFF25D366),
                          width: 2,
                        ),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(16.w),
                        child: Image.asset(
                          AppImages.whatsappIcon,
                          width: 38.w,
                          height: 38.h,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
            ],
          ),
        );
      },
    );
  }

  /// Make a phone call
  static Future<void> _makePhoneCall(String phoneNumber) async {
    try {
      final cleanNumber = phoneNumber.replaceAll(' ', '');
      final uri = Uri.parse('tel:$cleanNumber');
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.platformDefault);
      } else {
        debugPrint('Could not launch phone call: $phoneNumber');
      }
    } catch (e) {
      debugPrint('Error making phone call: $e');
    }
  }

  /// Open WhatsApp
  static Future<void> _openWhatsApp(String phoneNumber) async {
    try {
      String cleanNumber = phoneNumber.replaceAll(RegExp(r'[^\d]'), '');

      if (phoneNumber.trim().startsWith('+')) {
        // Number already has country code
      } else if (phoneNumber.trim().startsWith('00')) {
        cleanNumber = cleanNumber.substring(2);
      } else if (cleanNumber.startsWith('0')) {
        cleanNumber = '20${cleanNumber.substring(1)}';
      } else if (!cleanNumber.startsWith('20') &&
          !cleanNumber.startsWith('966')) {
        cleanNumber = '20$cleanNumber';
      }

      debugPrint(
          'Opening WhatsApp with number: $cleanNumber (original: $phoneNumber)');

      try {
        final whatsappUri = Uri.parse('whatsapp://send?phone=$cleanNumber');
        await launchUrl(whatsappUri, mode: LaunchMode.externalApplication);
        debugPrint('Launched WhatsApp with whatsapp:// scheme');
        return;
      } catch (e) {
        debugPrint('Error with whatsapp://: $e');
      }

      try {
        final webUri = Uri.parse('https://wa.me/$cleanNumber');
        await launchUrl(webUri, mode: LaunchMode.externalApplication);
        debugPrint('Launched WhatsApp with wa.me URL');
        return;
      } catch (e) {
        debugPrint('Error with wa.me: $e');
      }

      try {
        final altUri =
            Uri.parse('https://api.whatsapp.com/send?phone=$cleanNumber');
        await launchUrl(altUri, mode: LaunchMode.externalApplication);
        debugPrint('Launched WhatsApp with api.whatsapp.com URL');
        return;
      } catch (e) {
        debugPrint('Error with api.whatsapp.com: $e');
      }

      debugPrint(
          'Could not launch WhatsApp: $phoneNumber (cleaned: $cleanNumber)');
    } catch (e) {
      debugPrint('Error opening WhatsApp: $e');
    }
  }
}




