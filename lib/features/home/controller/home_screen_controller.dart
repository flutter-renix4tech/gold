import 'dart:async';

import 'package:aspire_tech/features/home/controller/home_controller.dart';
import 'package:aspire_tech/features/home/service/scroll_service.dart';
import 'package:aspire_tech/features/home/view_model/cubit/banners_cubit.dart';
import 'package:aspire_tech/features/home/view_model/cubit/gold_prices_cubit.dart';
import 'package:aspire_tech/features/home/view_model/cubit/latest_prices_cubit.dart';
import 'package:aspire_tech/features/home/view_model/cubit/provinces_cubit.dart';
import 'package:flutter/material.dart';

class HomeScreenController {
  late final HomeController homeController;
  late final ScrollService scrollService;
  late final ScrollController verticalScrollController;
  late final PageController pageController;
  late final TextEditingController commissionController;
  final Map<String, TextEditingController> karatControllers = {};

  final GoldPricesCubit goldPricesCubit;
  final LatestPricesCubit latestPricesCubit;
  final ProvincesCubit provincesCubit;
  final BannersCubit bannersCubit;

  Timer? autoRefreshTimer;
  Timer? scrollDebounceTimer;
  Timer? scrollResumeTimer;

  DateTime? lastUpdateTime;
  bool showFooter = false;
  bool _isUpdatingPage = false;

  final GlobalKey governorateDropdownKey = GlobalKey();
  final GlobalKey branchDropdownKey = GlobalKey();
  final GlobalKey mainBranchDropdownKey = GlobalKey();

  VoidCallback? onControllerChanged;
  VoidCallback? onVerticalScroll;

  HomeScreenController({
    required this.goldPricesCubit,
    required this.latestPricesCubit,
    required this.provincesCubit,
    required this.bannersCubit,
  }) {
    homeController = HomeController();
    scrollService = ScrollService(
      scrollController: ScrollController(),
    );
    verticalScrollController = ScrollController();
    pageController = PageController(initialPage: homeController.selectedTab);
    commissionController = TextEditingController(text: '');

    final karats = ["14", "18", "21", "24"];
    for (final karat in karats) {
      final quantity = homeController.karatQuantities[karat]?.quantity ?? 0;
      final controller = TextEditingController(
        text: quantity > 0 ? quantity.toString() : '',
      );
      karatControllers[karat] = controller;
    }

    goldPricesCubit.stream.listen((state) {
      if (state is GoldPricesSuccess) {
        lastUpdateTime = state.lastUpdateTime;
      }
    });
  }

  void initialize({
    required VoidCallback onControllerChanged,
    required VoidCallback onVerticalScroll,
  }) {
    this.onControllerChanged = onControllerChanged;
    this.onVerticalScroll = onVerticalScroll;

    scrollService.startContinuousScroll();
    homeController.addListener(() {
      if (!_isUpdatingPage && 
          pageController.hasClients && 
          pageController.page?.round() != homeController.selectedTab) {
        _isUpdatingPage = true;
        pageController.animateToPage(
          homeController.selectedTab,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
        ).then((_) {
          _isUpdatingPage = false;
        });
      }
      onControllerChanged();
    });
    verticalScrollController.addListener(() {
      onVerticalScroll();
    });
    commissionController.addListener(_onCommissionChanged);

    _startAutoRefreshTimer();
  }

  void _onCommissionChanged() {
    final text = commissionController.text;
    if (text.isNotEmpty) {
      final value = double.tryParse(text);
      if (value != null && value >= 0) {
        homeController.setCommission(value);
      }
    }
  }

  void _startAutoRefreshTimer() {
    autoRefreshTimer?.cancel();
    autoRefreshTimer = Timer.periodic(const Duration(minutes: 1), (timer) {
      if (lastUpdateTime != null) {
        final now = DateTime.now();
        final difference = now.difference(lastUpdateTime!);

        if (difference.inMinutes >= 10) {
          goldPricesCubit.fetchGoldPrices();
          latestPricesCubit.fetchLatestPrices();
        }
      }
    });
  }

  Future<void> refreshAll() async {
    await Future.wait([
      goldPricesCubit.fetchGoldPrices(),
      latestPricesCubit.fetchLatestPrices(),
      provincesCubit.fetchProvinces(),
      bannersCubit.fetchBanners(),
    ]);
  }

  void updateVerticalScroll() {
    if (!verticalScrollController.hasClients) return;

    scrollService.stopContinuousScroll();
    scrollResumeTimer?.cancel();
    scrollDebounceTimer?.cancel();
    scrollDebounceTimer = Timer(const Duration(milliseconds: 200), () {
      if (!verticalScrollController.hasClients) return;

      final position = verticalScrollController.position;
      final maxScroll = position.maxScrollExtent;
      final currentScroll = position.pixels;

      final shouldShow = currentScroll >= maxScroll - 100;
      if (shouldShow != showFooter) {
        showFooter = shouldShow;
        onControllerChanged?.call();
      }

      if (shouldShow) {
        scrollResumeTimer?.cancel();
        scrollResumeTimer = Timer(const Duration(milliseconds: 1500), () {
          if (verticalScrollController.hasClients && showFooter) {
            final currentPosition = verticalScrollController.position;
            if (!currentPosition.isScrollingNotifier.value) {
              scrollService.resumeContinuousScroll();
            }
          }
        });
      }
    });
  }

  void updateKaratControllers() {
    for (final entry in karatControllers.entries) {
      final karat = entry.key;
      final controller = entry.value;
      final quantity = homeController.karatQuantities[karat]?.quantity ?? 0;
      final newText = quantity > 0 ? quantity.toString() : '';
      if (controller.text != newText) {
        controller.text = newText;
      }
    }
  }

  void dispose() {
    autoRefreshTimer?.cancel();
    scrollDebounceTimer?.cancel();
    scrollResumeTimer?.cancel();
    homeController.removeListener(() {});
    verticalScrollController.removeListener(() {});
    verticalScrollController.dispose();
    pageController.dispose();
    homeController.dispose();
    scrollService.dispose();
    commissionController.dispose();
    for (final controller in karatControllers.values) {
      controller.dispose();
    }
    karatControllers.clear();
  }
}

