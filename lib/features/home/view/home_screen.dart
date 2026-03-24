import 'package:aspire_tech/core/utils/app_colors/app_color.dart';
import 'package:aspire_tech/core/utils/app_text_styles/app_text_styles.dart';
import 'package:aspire_tech/features/home/controller/home_screen_controller.dart';
import 'package:aspire_tech/features/home/view/widgets/account_summary_widget.dart';
import 'package:aspire_tech/features/home/view/widgets/branch_details_card.dart';
import 'package:aspire_tech/features/home/view/widgets/branch_details_dialog.dart';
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
import 'package:aspire_tech/features/home/view/widgets/news_widget.dart';
import 'package:aspire_tech/features/home/view/widgets/quantity_inputs_widget.dart';
import 'package:aspire_tech/features/home/view_model/cubit/banners_cubit.dart';
import 'package:aspire_tech/features/home/view_model/cubit/blogs_cubit.dart';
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

  void _ensureBannersLoaded() {
    final state = widget.bannersCubit.state;
    if (state is BannersInitial || state is BannersError) {
      widget.bannersCubit.fetchBanners();
    } else if (state is BannersLoading) {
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
        BlocProvider(create: (_) => BlogsCubit()),
      ],
      child: Scaffold(
        backgroundColor: AppColors.darkBackground,
        body: Column(
          children: [
            RepaintBoundary(
              child: BlocBuilder<GoldPricesCubit, GoldPricesState>(
                bloc: _screenController.goldPricesCubit,
                buildWhen: (previous, current) {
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
                      final mainBranch = _screenController
                          .homeController.locationData.mainBranch;
                      if (mainBranch != null) {
                        BranchDetailsDialog.show(context, mainBranch);
                      }
                    },
                  );
                },
              ),
            ),
            RepaintBoundary(
              child: NavigationTabsWidget(
                selectedTab: _screenController.homeController.selectedTab,
                onTabChanged: (index) =>
                    _screenController.homeController.setSelectedTab(index),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _screenController.pageController,
                physics: const PageScrollPhysics(),
                onPageChanged: (index) {
                  _screenController.homeController.setSelectedTab(index);
                },
                children: [
                  _buildPageContent(0),
                  _buildPageContent(1),
                  _buildPageContent(2),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPageContent(int tabIndex) {
    return RefreshIndicator(
      onRefresh: () => _screenController.refreshAll(),
      color: AppColors.goldYellow,
      backgroundColor: AppColors.darkBackground,
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification is ScrollStartNotification) {
            _screenController.scrollService.stopContinuousScroll();
          } else if (notification is ScrollEndNotification) {
            Future.delayed(const Duration(milliseconds: 300), () {
              if (mounted) {
                _screenController.scrollService.resumeContinuousScroll();
              }
            });
          }
          return false;
        },
        child: SingleChildScrollView(
          controller: _screenController.verticalScrollController,
          physics: const ClampingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          child: Column(
            children: [
              if (tabIndex == 2)
                // News Tab Content
                NewsWidget()
              else
                // Gold Tabs Content
                ..._buildGoldBarsContent(tabIndex),
              if (tabIndex != 2)
                RepaintBoundary(
                    child: Column(
                  children: [
                    SizedBox(height: 10.h),
                    FooterWidget(
                      scrollController:
                          _screenController.scrollService.scrollController,
                      scrollService: _screenController.scrollService,
                    ),
                  ],
                )),
              RepaintBoundary(
                child: Container(
                  padding:
                      EdgeInsets.symmetric(vertical: 0.h, horizontal: 16.w),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      InkWell(
                        onTap: () =>
                            ContactOptionsWidget.showContactOptionsBottomSheet(
                                context),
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
                        onTap: () =>
                            ContactOptionsWidget.showContactOptionsBottomSheet(
                                context),
                        child: Row(children: [
                          Text(
                            "01066622401",
                            style: AppTextStyles.dynamiccairoGoogleFont(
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
    );
  }

  List<Widget> _buildGoldBarsContent(int tabIndex) {
    return [
      if (tabIndex == 0)
        // First Tab: Gold (remains as is)
        GoldTableWidget(
          goldPricesCubit: _screenController.goldPricesCubit,
          latestPricesCubit: _screenController.latestPricesCubit,
        )
      else if (tabIndex == 1)
        // Second Tab: Bars and Coins
        Column(
          children: [
            // Label for Gold Bars with Buy/Sell Radio Buttons
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Row(
                children: [
                  Icon(
                    Icons.rectangle_outlined,
                    color: AppColors.goldYellow,
                    size: 20.sp,
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    " السبائك",
                    style: AppTextStyles.dynamiccairoGoogleFont(
                      fontSize: 16.sp,
                      color: AppColors.goldYellow,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Spacer(),
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        _screenController.homeController
                            .setBarsCoinsBuySell(true);
                        print(
                            '═══════════════════════════════════════════════════════');
                        print('🔄 تغيير نوع العملية: شراء');
                        print(
                            '═══════════════════════════════════════════════════════');
                      },
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Radio<bool>(
                            value: true,
                            groupValue: _screenController
                                .homeController.isBarsCoinsBuySelected,
                            onChanged: (value) {
                              if (value != null) {
                                _screenController.homeController
                                    .setBarsCoinsBuySell(value);
                                print(
                                    '═══════════════════════════════════════════════════════');
                                print('🔄 تغيير نوع العملية: شراء');
                                print(
                                    '═══════════════════════════════════════════════════════');
                              }
                            },
                            activeColor: AppColors.goldYellow,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            "شراء",
                            style: AppTextStyles.dynamiccairoGoogleFont(
                              fontSize: 12.sp,
                              color: AppColors.whiteColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        _screenController.homeController
                            .setBarsCoinsBuySell(false);
                        print(
                            '═══════════════════════════════════════════════════════');
                        print('🔄 تغيير نوع العملية: بيع');
                        print(
                            '═══════════════════════════════════════════════════════');
                      },
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Radio<bool>(
                            value: false,
                            groupValue: _screenController
                                .homeController.isBarsCoinsBuySelected,
                            onChanged: (value) {
                              if (value != null) {
                                _screenController.homeController
                                    .setBarsCoinsBuySell(value);
                                print(
                                    '═══════════════════════════════════════════════════════');
                                print('🔄 تغيير نوع العملية: بيع');
                                print(
                                    '═══════════════════════════════════════════════════════');
                              }
                            },
                            activeColor: AppColors.goldYellow,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            "بيع",
                            style: AppTextStyles.dynamiccairoGoogleFont(
                              fontSize: 12.sp,
                              color: AppColors.whiteColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 12.h),
            GoldBarsTableWidget(
              goldPricesCubit: _screenController.goldPricesCubit,
              homeController: _screenController.homeController,
            ),
            SizedBox(height: 24.h),
            // Label for Gold Coins
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Row(
                children: [
                  Icon(
                    Icons.monetization_on_outlined,
                    color: AppColors.goldYellow,
                    size: 20.sp,
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    "العملات الذهبية",
                    style: AppTextStyles.dynamiccairoGoogleFont(
                      fontSize: 16.sp,
                      color: AppColors.goldYellow,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 12.h),
            GoldCoinsTableWidget(
              goldPricesCubit: _screenController.goldPricesCubit,
              homeController: _screenController.homeController,
            ),
          ],
        ),
      if (tabIndex == 0) ...[
        SizedBox(height: 16.h),
        RepaintBoundary(
          child: BranchDetailsCard(
            branch: _screenController.homeController.locationData.branch,
          ),
        ),
        SizedBox(height: 16.h),
        RepaintBoundary(
          child: BuySellButtonsWidget(
            homeController: _screenController.homeController,
          ),
        ),
        SizedBox(height: 16.h),
        RepaintBoundary(
          child: QuantityInputsWidget(
            goldPricesCubit: _screenController.goldPricesCubit,
            homeController: _screenController.homeController,
            karatControllers: _screenController.karatControllers,
          ),
        ),
        SizedBox(height: 16.h),
        RepaintBoundary(
          child: CommissionSectionWidget(
            commissionController: _screenController.commissionController,
            homeController: _screenController.homeController,
          ),
        ),
        SizedBox(height: 16.h),
        AccountSummaryWidget(
          goldPricesCubit: _screenController.goldPricesCubit,
          homeController: _screenController.homeController,
        ),
        SizedBox(height: 16.h),
      ],
    ];
  }
}
