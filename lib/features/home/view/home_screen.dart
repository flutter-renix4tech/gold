import 'package:aspire_tech/core/utils/app_colors/app_color.dart';
import 'package:aspire_tech/core/utils/app_text_styles/app_text_styles.dart';
import 'package:aspire_tech/features/home/controller/home_screen_controller.dart';
import 'package:aspire_tech/features/home/view/widgets/account_summary_widget.dart';
import 'package:aspire_tech/features/home/view/widgets/buy_sell_buttons_widget.dart';
import 'package:aspire_tech/features/home/view/widgets/commission_section_widget.dart';
import 'package:aspire_tech/features/home/view/widgets/contact_options_widget.dart';
import 'package:aspire_tech/features/home/view/widgets/dropdown_handlers.dart';
import 'package:aspire_tech/features/home/view/widgets/footer_widget.dart';
import 'package:aspire_tech/features/home/view/widgets/gold_bars_table_widget.dart';
import 'package:aspire_tech/features/home/view/widgets/gold_coins_table_widget.dart';
import 'package:aspire_tech/features/home/view/widgets/gold_table_widget.dart';
import 'package:aspire_tech/features/home/view/widgets/header_widget.dart';
import 'package:aspire_tech/features/home/view/widgets/navigation_tabs_widget.dart';
import 'package:aspire_tech/features/home/view/widgets/quantity_inputs_widget.dart';
import 'package:aspire_tech/features/home/view_model/cubit/banners_cubit.dart';
import 'package:aspire_tech/features/home/view_model/cubit/gold_prices_cubit.dart';
import 'package:aspire_tech/features/home/view_model/cubit/latest_prices_cubit.dart';
import 'package:aspire_tech/features/home/view_model/cubit/provinces_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HomeScreen extends StatefulWidget {
  final GoldPricesCubit goldPricesCubit;
  final LatestPricesCubit latestPricesCubit;
  final ProvincesCubit provincesCubit;
  final BannersCubit bannersCubit;

  const HomeScreen({
    super.key,
    required this.goldPricesCubit,
    required this.latestPricesCubit,
    required this.provincesCubit,
    required this.bannersCubit,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final HomeScreenController _screenController;
  late final DropdownHandlers _dropdownHandlers;

  @override
  void initState() {
    super.initState();
    _screenController = HomeScreenController(
      goldPricesCubit: widget.goldPricesCubit,
      latestPricesCubit: widget.latestPricesCubit,
      provincesCubit: widget.provincesCubit,
      bannersCubit: widget.bannersCubit,
    );

    // جلب البانرات فوراً إذا لم تكن جاهزة
    _ensureBannersLoaded();

    _screenController.initialize(
      onControllerChanged: () {
        if (mounted) {
          _screenController.updateKaratControllers();
          setState(() {});
        }
      },
      onVerticalScroll: () {
        if (mounted) {
          _screenController.updateVerticalScroll();
        }
      },
    );

    _dropdownHandlers = DropdownHandlers(
      homeController: _screenController.homeController,
      provincesCubit: _screenController.provincesCubit,
      governorateDropdownKey: _screenController.governorateDropdownKey,
      branchDropdownKey: _screenController.branchDropdownKey,
      mainBranchDropdownKey: _screenController.mainBranchDropdownKey,
    );
  }

  /// التأكد من جلب البانرات فوراً عند فتح الشاشة
  void _ensureBannersLoaded() {
    final state = widget.bannersCubit.state;
    // جلب البانرات فوراً إذا لم تكن جاهزة أو في حالة خطأ
    // هذا يضمن أن البانرات يتم جلبها مباشرة عند فتح الشاشة وعرضها في مكانها
    if (state is BannersInitial || state is BannersError) {
      widget.bannersCubit.fetchBanners();
    }
    // إذا كانت البانرات في حالة loading، ننتظر قليلاً ثم نتحقق مرة أخرى
    // للتأكد من أنها لم تفشل في الجلب
    else if (state is BannersLoading) {
      // إذا استمرت حالة loading لأكثر من 3 ثوانٍ، قم بإعادة المحاولة
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) {
          final currentState = widget.bannersCubit.state;
          if (currentState is BannersLoading || currentState is BannersError) {
            widget.bannersCubit.fetchBanners();
          }
        }
      });
    }
  }

  @override
  void dispose() {
    _screenController.dispose();
    // Note: Cubits are not disposed here as they are managed externally
    // (either by NavigationBarCubit or SplashScreen)
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _screenController.goldPricesCubit),
        BlocProvider.value(value: _screenController.latestPricesCubit),
        BlocProvider.value(value: _screenController.provincesCubit),
        BlocProvider.value(value: _screenController.bannersCubit),
      ],
      child: Scaffold(
        backgroundColor: AppColors.darkBackground,
        body: Column(
          children: [
            // Header Section - wrapped in RepaintBoundary for performance
            RepaintBoundary(
              child: BlocBuilder<GoldPricesCubit, GoldPricesState>(
                bloc: _screenController.goldPricesCubit,
                buildWhen: (previous, current) {
                  // Only rebuild if state type changed or lastUpdateTime changed
                  if (previous.runtimeType != current.runtimeType) return true;
                  if (previous is GoldPricesSuccess &&
                      current is GoldPricesSuccess) {
                    return previous.lastUpdateTime != current.lastUpdateTime;
                  }
                  return false;
                },
                builder: (context, state) {
                  DateTime? lastUpdate;
                  if (state is GoldPricesSuccess) {
                    lastUpdate = state.lastUpdateTime;
                  } else if (_screenController.lastUpdateTime != null) {
                    lastUpdate = _screenController.lastUpdateTime;
                  }

                  return HeaderWidget(
                    selectedGovernorate: _screenController
                        .homeController.locationData.governorateName,
                    selectedBranch: _screenController
                        .homeController.locationData.branchName,
                    selectedMainBranch: _screenController
                        .homeController.locationData.mainBranchName,
                    isGovernorateDropdownOpen: _screenController
                        .homeController.isGovernorateDropdownOpen,
                    isBranchDropdownOpen:
                        _screenController.homeController.isBranchDropdownOpen,
                    isMainBranchDropdownOpen: _screenController
                        .homeController.isMainBranchDropdownOpen,
                    governorateDropdownKey:
                        _screenController.governorateDropdownKey,
                    branchDropdownKey: _screenController.branchDropdownKey,
                    mainBranchDropdownKey:
                        _screenController.mainBranchDropdownKey,
                    lastUpdateTime: lastUpdate,
                    onGovernorateTap: () {
                      if (_screenController
                          .homeController.isGovernorateDropdownOpen) {
                        Navigator.of(context).pop();
                        _screenController.homeController
                            .setGovernorateDropdownOpen(false);
                      } else {
                        _dropdownHandlers.showGovernorateDropdown(context);
                      }
                    },
                    onBranchTap: () {
                      if (_screenController
                          .homeController.isBranchDropdownOpen) {
                        Navigator.of(context).pop();
                        _screenController.homeController
                            .setBranchDropdownOpen(false);
                      } else {
                        _dropdownHandlers.showBranchDropdown(context);
                      }
                    },
                    onMainBranchTap: () {
                      if (_screenController
                          .homeController.isMainBranchDropdownOpen) {
                        Navigator.of(context).pop();
                        _screenController.homeController
                            .setMainBranchDropdownOpen(false);
                      } else {
                        _dropdownHandlers.showMainBranchDropdown(context);
                      }
                    },
                  );
                },
              ),
            ),

            // Navigation Tabs - wrapped in RepaintBoundary
            RepaintBoundary(
              child: NavigationTabsWidget(
                selectedTab: _screenController.homeController.selectedTab,
                onTabChanged: (index) =>
                    _screenController.homeController.setSelectedTab(index),
              ),
            ),

            // Content based on selected tab
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => _screenController.refreshAll(),
                color: AppColors.goldYellow,
                backgroundColor: AppColors.darkBackground,
                child: NotificationListener<ScrollNotification>(
                  onNotification: (notification) {
                    // Handle scroll events more efficiently
                    if (notification is ScrollStartNotification) {
                      _screenController.scrollService.stopContinuousScroll();
                    } else if (notification is ScrollEndNotification) {
                      // Resume banner scrolling after scroll ends
                      // البانرات الآن تظهر دائماً، لذا نستأنف التمرير بعد انتهاء التمرير العمودي
                      Future.delayed(const Duration(milliseconds: 300), () {
                        if (mounted) {
                          _screenController.scrollService
                              .resumeContinuousScroll();
                        }
                      });
                    }
                    return false;
                  },
                  child: SingleChildScrollView(
                    controller: _screenController.verticalScrollController,
                    physics: const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics(),
                    ), // Smoother scroll physics
                    child: Column(
                      children: [
                        if (_screenController.homeController.selectedTab == 0 ||
                            _screenController.homeController.selectedTab == 1 ||
                            _screenController.homeController.selectedTab == 2)
                          ..._buildGoldBarsContent(),

                        // Footer with company logos - always show when banners are loaded
                        RepaintBoundary(
                          child: FooterWidget(
                            scrollController: _screenController
                                .scrollService.scrollController,
                            scrollService: _screenController.scrollService,
                          ),
                        ),

                        // Contact support label - wrapped in RepaintBoundary
                        RepaintBoundary(
                          child: Container(
                            padding: EdgeInsets.symmetric(
                                vertical: 0.h, horizontal: 16.w),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                InkWell(
                                  onTap: () => ContactOptionsWidget
                                      .showContactOptionsBottomSheet(context),
                                  child: Text(
                                    "للتواصل والدعم اتصل على",
                                    style: AppTextStyles.dynamiccairoGoogleFont(
                                      fontSize: 12.sp,
                                      color: AppColors.whiteColor,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                InkWell(
                                  onTap: () => ContactOptionsWidget
                                      .showContactOptionsBottomSheet(context),
                                  child: Row(children: [
                                    Text(
                                      "01145209670",
                                      style:
                                          AppTextStyles.dynamiccairoGoogleFont(
                                        fontSize: 12.sp,
                                        color: AppColors.goldYellow,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ]),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildGoldBarsContent() {
    return [
      // Gold bars price table - already has RepaintBoundary
      if (_screenController.homeController.selectedTab == 0) // Gold tab
        GoldTableWidget(
          goldPricesCubit: _screenController.goldPricesCubit,
          latestPricesCubit: _screenController.latestPricesCubit,
        )
      else if (_screenController.homeController.selectedTab ==
          1) // Gold Bars tab
        GoldBarsTableWidget(
          goldPricesCubit: _screenController.goldPricesCubit,
          homeController: _screenController.homeController,
        )
      else if (_screenController.homeController.selectedTab ==
          2) // Gold Coins tab
        GoldCoinsTableWidget(
          goldPricesCubit: _screenController.goldPricesCubit,
          homeController: _screenController.homeController,
        ),

      SizedBox(height: 16.h),

      // Buy/Sell Buttons - wrapped in RepaintBoundary
      RepaintBoundary(
        child: BuySellButtonsWidget(
          homeController: _screenController.homeController,
        ),
      ),

      SizedBox(height: 16.h),

      // Quantity input fields - wrapped in RepaintBoundary
      RepaintBoundary(
        child: QuantityInputsWidget(
          goldPricesCubit: _screenController.goldPricesCubit,
          homeController: _screenController.homeController,
          karatControllers: _screenController.karatControllers,
        ),
      ),

      SizedBox(height: 16.h),

      // Commission section - wrapped in RepaintBoundary
      RepaintBoundary(
        child: CommissionSectionWidget(
          commissionController: _screenController.commissionController,
          homeController: _screenController.homeController,
        ),
      ),

      SizedBox(height: 16.h),

      // Account summary - already has RepaintBoundary
      AccountSummaryWidget(
        goldPricesCubit: _screenController.goldPricesCubit,
        homeController: _screenController.homeController,
      ),

      SizedBox(height: 16.h),
    ];
  }
}
