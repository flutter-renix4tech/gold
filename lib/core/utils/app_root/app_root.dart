import 'package:aspire_tech/core/helper/secure_storage/cached/cached_keys.dart';
import 'package:aspire_tech/core/helper/secure_storage/cached/cached_variables.dart';
import 'package:aspire_tech/core/helper/secure_storage/secure_storage.dart';
import 'package:aspire_tech/core/utils/app_colors/app_color.dart';
import 'package:aspire_tech/core/utils/app_root/internet_checker.dart';
import 'package:aspire_tech/features/splash/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:responsive_framework/responsive_framework.dart';

class AppRoot extends StatelessWidget {
  const AppRoot({super.key, required this.isConnected});
  final bool isConnected;

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF121212),
      systemNavigationBarIconBrightness: Brightness.light,
    ));
    return ScreenUtilInit(
      designSize: const Size(360, 690),
      minTextAdapt: true,
      splitScreenMode: true,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        builder: (context, child) => ResponsiveBreakpoints.builder(
          child: child!,
          breakpoints: [
            const Breakpoint(start: 0, end: 450, name: MOBILE),
            const Breakpoint(start: 451, end: 800, name: TABLET),
            const Breakpoint(start: 801, end: 1920, name: DESKTOP),
            const Breakpoint(start: 1921, end: double.infinity, name: '4K'),
          ],
        ),
        themeMode: ThemeMode.dark,
        localizationsDelegates: context.localizationDelegates,
        supportedLocales: context.supportedLocales,
        locale: context.locale,
        localeListResolutionCallback: (locales, supportedLocales) {
          // final locale = locales?.first.languageCode ?? 'ar';
          CachedVariables.lang = 'ar'; //locale;
          SecureStorage.saveData(key: CachedKeys.lang, value: 'ar');
          return null;
        },
        darkTheme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          scaffoldBackgroundColor: const Color(0xFF121212),
          primaryColor: AppColors.primaryColor,
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF1E1E1E),
            elevation: 0,
            scrolledUnderElevation: 0.0,
            iconTheme: IconThemeData(color: Colors.white),
            titleTextStyle: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
            systemOverlayStyle: SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness: Brightness.light,
            ),
          ),
          cardTheme: CardThemeData(
            color: const Color(0xFF1E1E1E),
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          dividerColor: Colors.grey[800],
          datePickerTheme: DatePickerThemeData(
            backgroundColor: const Color(0xFF1E1E1E),
            headerBackgroundColor: AppColors.primaryColor,
            headerForegroundColor: Colors.white,
            todayBackgroundColor: WidgetStateProperty.fromMap({
              WidgetState.selected: AppColors.primaryColor,
            }),
            dayBackgroundColor: WidgetStateProperty.fromMap({
              WidgetState.selected: AppColors.primaryColor,
            }),
            dayForegroundColor: WidgetStateProperty.all(Colors.white),
            cancelButtonStyle: ButtonStyle(
              foregroundColor: WidgetStatePropertyAll(Colors.white),
            ),
            confirmButtonStyle: ButtonStyle(
              foregroundColor: WidgetStatePropertyAll(AppColors.primaryColor),
            ),
          ),
          timePickerTheme: TimePickerThemeData(
            backgroundColor: const Color(0xFF1E1E1E),
            dialHandColor: AppColors.primaryColor,
            dayPeriodColor: AppColors.primaryColor.withAlpha(50),
            hourMinuteColor: const Color(0xFF2E2E2E),
            hourMinuteTextColor: Colors.white,
            dayPeriodTextColor: Colors.white,
            timeSelectorSeparatorColor:
                WidgetStatePropertyAll(AppColors.primaryColor),
            cancelButtonStyle: ButtonStyle(
              foregroundColor: WidgetStatePropertyAll(Colors.white),
            ),
            confirmButtonStyle: ButtonStyle(
              foregroundColor: WidgetStatePropertyAll(AppColors.primaryColor),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: const Color(0xFF2E2E2E),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[700]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[700]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.primaryColor, width: 2),
            ),
            labelStyle: TextStyle(color: Colors.grey[300]),
            hintStyle: TextStyle(color: Colors.grey[500]),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryColor,
              foregroundColor: Colors.white,
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          textTheme: const TextTheme(
            bodyLarge: TextStyle(color: Colors.white),
            bodyMedium: TextStyle(color: Colors.white),
            bodySmall: TextStyle(color: Colors.white70),
            titleLarge: TextStyle(color: Colors.white),
            titleMedium: TextStyle(color: Colors.white),
            titleSmall: TextStyle(color: Colors.white),
          ),
        ),
        theme: ThemeData.dark(),
        home: isConnected ? const SplashScreen() : const InternetCheckWidget(),
      ),
    );
  }
}
