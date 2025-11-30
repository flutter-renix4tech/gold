// ignore_for_file: use_build_context_synchronously
import 'package:aspire_tech/core/utils/app_colors/app_color.dart';
import 'package:aspire_tech/core/utils/app_functions/app_functions.dart';
import 'package:aspire_tech/core/utils/app_images/app_images.dart';
import 'package:aspire_tech/features/home/view/home_screen.dart';
import 'package:aspire_tech/features/home/view_model/cubit/banners_cubit.dart';
import 'package:aspire_tech/features/home/view_model/cubit/gold_prices_cubit.dart';
import 'package:aspire_tech/features/home/view_model/cubit/latest_prices_cubit.dart';
import 'package:aspire_tech/features/home/view_model/cubit/provinces_cubit.dart';
import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _zoomController;
  late AnimationController _fadeController;

  late Animation<double> _zoomAnimation;
  late Animation<double> _fadeAnimation;

  // Cubits - created here and passed to HomeScreen
  late final GoldPricesCubit _goldPricesCubit;
  late final LatestPricesCubit _latestPricesCubit;
  late final ProvincesCubit _provincesCubit;
  late final BannersCubit _bannersCubit;

  @override
  void initState() {
    super.initState();

    // Initialize cubits and start fetching data immediately
    _goldPricesCubit = GoldPricesCubit()..fetchGoldPrices();
    _latestPricesCubit = LatestPricesCubit()..fetchLatestPrices();
    _provincesCubit = ProvincesCubit()..fetchProvinces();
    _bannersCubit = BannersCubit()..fetchBanners();

    // Zoom animation controller - مدة أطول لتدرج أكثر سلاسة
    _zoomController = AnimationController(
      duration: const Duration(milliseconds: 2500),
      vsync: this,
    );

    // Fade animation controller - مزامنة مع Zoom
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 2500),
      vsync: this,
    );

    // Zoom animation: من حجم صغير جداً جداً إلى الحجم الكامل بتدرج سلس جداً
    _zoomAnimation = Tween<double>(begin: 0.05, end: 3.0).animate(
      CurvedAnimation(
        parent: _zoomController,
        curve: Curves.easeOutQuart, // منحنى أكثر سلاسة
      ),
    );

    // Fade animation: ظهور تدريجي وسلس
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _fadeController,
        curve: Curves.easeInOut, // منحنى سلس للظهور
      ),
    );

    // Start animations بشكل متزامن
    _zoomController.forward();
    _fadeController.forward();

    // Navigate after animations complete
    goto();
  }

  goto() async {
    Future.delayed(
      const Duration(seconds: 3),
      () {
        if (mounted) {
          AppFunctions.navigateToAndRemoveRoutes(
            context: context,
            navigatedScreen: HomeScreen(
              goldPricesCubit: _goldPricesCubit,
              latestPricesCubit: _latestPricesCubit,
              provincesCubit: _provincesCubit,
              bannersCubit: _bannersCubit,
            ),
          );
        }
      },
    );
  }

  @override
  void dispose() {
    _zoomController.dispose();
    _fadeController.dispose();
    // Note: Cubits are not disposed here as they are passed to HomeScreen
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.blackColor,
      body: Center(
        child: AnimatedBuilder(
          animation: Listenable.merge([
            _zoomAnimation,
            _fadeAnimation,
          ]),
          builder: (context, child) {
            return Transform.scale(
              scale: _zoomAnimation.value,
              child: Opacity(
                opacity: _fadeAnimation.value,
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.blackColor,
                        blurRadius: 30 * _zoomAnimation.value,
                        spreadRadius: 10 * _zoomAnimation.value,
                      ),
                    ],
                  ),
                  child: Image.asset(
                    AppImages.splashImage,
                    width: 120,
                    height: 120,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
