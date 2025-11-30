import 'dart:async';

import 'package:aspire_tech/features/home/controller/home_controller.dart';
import 'package:aspire_tech/features/home/service/scroll_service.dart';
import 'package:aspire_tech/features/home/view_model/cubit/banners_cubit.dart';
import 'package:aspire_tech/features/home/view_model/cubit/gold_prices_cubit.dart';
import 'package:aspire_tech/features/home/view_model/cubit/latest_prices_cubit.dart';
import 'package:aspire_tech/features/home/view_model/cubit/provinces_cubit.dart';
import 'package:flutter/material.dart';

/// Controller for managing HomeScreen state and lifecycle
class HomeScreenController {
  // Core controllers
  late final HomeController homeController;
  late final ScrollService scrollService;
  late final ScrollController verticalScrollController;
  late final TextEditingController commissionController;
  final Map<String, TextEditingController> karatControllers = {};

  // Cubits - now passed from outside
  final GoldPricesCubit goldPricesCubit;
  final LatestPricesCubit latestPricesCubit;
  final ProvincesCubit provincesCubit;
  final BannersCubit bannersCubit;

  // Timers
  Timer? autoRefreshTimer;
  Timer? scrollDebounceTimer;
  Timer? scrollResumeTimer;

  // State
  DateTime? lastUpdateTime;
  bool showFooter = false;

  // Global keys for dropdowns
  final GlobalKey governorateDropdownKey = GlobalKey();
  final GlobalKey branchDropdownKey = GlobalKey();
  final GlobalKey mainBranchDropdownKey = GlobalKey();

  // Callbacks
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
    commissionController = TextEditingController(text: '');

    // Initialize karat quantity controllers
    final karats = ["14", "18", "21", "24"];
    for (final karat in karats) {
      final quantity = homeController.karatQuantities[karat]?.quantity ?? 0;
      final controller = TextEditingController(
        text: quantity > 0 ? quantity.toString() : '',
      );
      karatControllers[karat] = controller;
    }

    // Listen to cubit state changes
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

        // If 10 minutes have passed without update, refresh automatically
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

    // Stop banner scrolling when user is scrolling the main page
    scrollService.stopContinuousScroll();
    
    // Cancel any pending resume timer
    scrollResumeTimer?.cancel();

    // Cancel previous timer to debounce scroll events
    scrollDebounceTimer?.cancel();

    // Debounce scroll events (update every 200ms instead of every frame for better performance)
    scrollDebounceTimer = Timer(const Duration(milliseconds: 200), () {
      if (!verticalScrollController.hasClients) return;

      final position = verticalScrollController.position;
      final maxScroll = position.maxScrollExtent;
      final currentScroll = position.pixels;

      // Show footer when user is near the bottom (within 100 pixels)
      final shouldShow = currentScroll >= maxScroll - 100;

      // Only update if state actually changed to avoid unnecessary rebuilds
      if (shouldShow != showFooter) {
        showFooter = shouldShow;
        onControllerChanged?.call();
      }

      // Resume banner scrolling only when user stops scrolling for 1.5 seconds
      // and footer is visible (reduced from 2 seconds for better responsiveness)
      if (shouldShow) {
        scrollResumeTimer?.cancel();
        scrollResumeTimer = Timer(const Duration(milliseconds: 1500), () {
          if (verticalScrollController.hasClients && showFooter) {
            final currentPosition = verticalScrollController.position;
            // Only resume if user is not actively scrolling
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
    homeController.dispose();
    scrollService.dispose();
    commissionController.dispose();
    for (final controller in karatControllers.values) {
      controller.dispose();
    }
    karatControllers.clear();
    // Note: Cubits are not disposed here as they are managed externally
  }
}

