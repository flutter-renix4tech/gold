import 'dart:async';

import 'package:aspire_tech/core/utils/app_colors/app_color.dart';
import 'package:aspire_tech/core/utils/app_text_styles/app_text_styles.dart';
import 'package:aspire_tech/features/home/controller/home_controller.dart';
import 'package:aspire_tech/features/home/model/gold_prices_response.dart';
import 'package:aspire_tech/features/home/model/home_data.dart';
import 'package:aspire_tech/features/home/service/scroll_service.dart';
import 'package:aspire_tech/features/home/utils/home_utils.dart';
import 'package:aspire_tech/features/home/view/widgets/dropdown_helper.dart';
import 'package:aspire_tech/features/home/view/widgets/footer_widget.dart';
import 'package:aspire_tech/features/home/view/widgets/header_widget.dart';
import 'package:aspire_tech/features/home/view/widgets/navigation_tabs_widget.dart';
import 'package:aspire_tech/features/home/view_model/cubit/gold_prices_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer_animation/shimmer_animation.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final HomeController _controller;
  late final ScrollService _scrollService;
  late final TextEditingController _commissionController;
  late final GoldPricesCubit _goldPricesCubit;
  Timer? _autoRefreshTimer;
  DateTime? _lastUpdateTime;

  final GlobalKey _governorateDropdownKey = GlobalKey();
  final GlobalKey _branchDropdownKey = GlobalKey();
  final GlobalKey _mainBranchDropdownKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _controller = HomeController();
    _scrollService = ScrollService(
      scrollController: ScrollController(),
    );
    _commissionController = TextEditingController();
    _commissionController.addListener(_onCommissionChanged);
    _scrollService.startContinuousScroll();
    _controller.addListener(_onControllerChanged);
    _goldPricesCubit = GoldPricesCubit()..fetchGoldPrices();

    // Listen to cubit state changes to update lastUpdateTime
    _goldPricesCubit.stream.listen((state) {
      if (state is GoldPricesSuccess) {
        setState(() {
          _lastUpdateTime = state.lastUpdateTime;
        });
      }
    });

    // Start auto-refresh timer (check every minute)
    _startAutoRefreshTimer();
  }

  void _startAutoRefreshTimer() {
    _autoRefreshTimer?.cancel();
    _autoRefreshTimer = Timer.periodic(const Duration(minutes: 1), (timer) {
      if (_lastUpdateTime != null) {
        final now = DateTime.now();
        final difference = now.difference(_lastUpdateTime!);

        // If 10 minutes have passed without update, refresh automatically
        if (difference.inMinutes >= 10) {
          _goldPricesCubit.fetchGoldPrices();
        }
      }
    });
  }

  @override
  void dispose() {
    _autoRefreshTimer?.cancel();
    _controller.removeListener(_onControllerChanged);
    _controller.dispose();
    _scrollService.dispose();
    _commissionController.dispose();
    _goldPricesCubit.close();
    super.dispose();
  }

  /// Format date and time in Arabic format
  String _formatDateTime(DateTime dateTime) {
    final day = dateTime.day.toString().padLeft(2, '0');
    final month = dateTime.month.toString().padLeft(2, '0');
    final year = dateTime.year;
    final hour = dateTime.hour;
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'م' : 'ص';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);

    return '$day/$month/$year $displayHour:$minute $period';
  }

  void _onControllerChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _onCommissionChanged() {
    final text = _commissionController.text;
    if (text.isNotEmpty) {
      final value = double.tryParse(text);
      if (value != null && value >= 0) {
        _controller.setCommission(value);
      }
    }
  }

  void _showGovernorateDropdown(BuildContext context) {
    _controller.setGovernorateDropdownOpen(true);

    DropdownHelper.showDropdown(
      context: context,
      key: _governorateDropdownKey,
      items: HomeData.governorates,
      selectedItem: _controller.locationData.governorate,
      onItemSelected: (item) {
        _controller.updateGovernorate(item);
        _controller.setGovernorateDropdownOpen(false);
      },
      onDismiss: () {
        _controller.setGovernorateDropdownOpen(false);
      },
    );
  }

  void _showBranchDropdown(BuildContext context) {
    _controller.setBranchDropdownOpen(true);

    DropdownHelper.showDropdown(
      context: context,
      key: _branchDropdownKey,
      items: HomeData.branches,
      selectedItem: _controller.locationData.branch,
      onItemSelected: (item) {
        _controller.updateBranch(item);
        _controller.setBranchDropdownOpen(false);
      },
      onDismiss: () {
        _controller.setBranchDropdownOpen(false);
      },
    );
  }

  void _showMainBranchDropdown(BuildContext context) {
    _controller.setMainBranchDropdownOpen(true);

    DropdownHelper.showDropdown(
      context: context,
      key: _mainBranchDropdownKey,
      items: HomeData.mainBranches,
      selectedItem: _controller.locationData.mainBranch,
      icon: Icons.store_outlined,
      onItemSelected: (item) {
        _controller.updateMainBranch(item);
        _controller.setMainBranchDropdownOpen(false);
      },
      onDismiss: () {
        _controller.setMainBranchDropdownOpen(false);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _goldPricesCubit,
      child: Scaffold(
        backgroundColor: AppColors.darkBackground,
        body: Column(
          children: [
            // Header Section (contains SafeArea)
            BlocBuilder<GoldPricesCubit, GoldPricesState>(
              bloc: _goldPricesCubit,
              builder: (context, state) {
                DateTime? lastUpdate;
                if (state is GoldPricesSuccess) {
                  lastUpdate = state.lastUpdateTime;
                } else if (_lastUpdateTime != null) {
                  lastUpdate = _lastUpdateTime;
                }

                return HeaderWidget(
                  selectedGovernorate: _controller.locationData.governorate,
                  selectedBranch: _controller.locationData.branch,
                  selectedMainBranch: _controller.locationData.mainBranch,
                  isGovernorateDropdownOpen:
                      _controller.isGovernorateDropdownOpen,
                  isBranchDropdownOpen: _controller.isBranchDropdownOpen,
                  isMainBranchDropdownOpen:
                      _controller.isMainBranchDropdownOpen,
                  governorateDropdownKey: _governorateDropdownKey,
                  branchDropdownKey: _branchDropdownKey,
                  mainBranchDropdownKey: _mainBranchDropdownKey,
                  lastUpdateTime: lastUpdate,
                  onGovernorateTap: () {
                    if (_controller.isGovernorateDropdownOpen) {
                      Navigator.of(context).pop();
                      _controller.setGovernorateDropdownOpen(false);
                    } else {
                      _showGovernorateDropdown(context);
                    }
                  },
                  onBranchTap: () {
                    if (_controller.isBranchDropdownOpen) {
                      Navigator.of(context).pop();
                      _controller.setBranchDropdownOpen(false);
                    } else {
                      _showBranchDropdown(context);
                    }
                  },
                  onMainBranchTap: () {
                    if (_controller.isMainBranchDropdownOpen) {
                      Navigator.of(context).pop();
                      _controller.setMainBranchDropdownOpen(false);
                    } else {
                      _showMainBranchDropdown(context);
                    }
                  },
                );
              },
            ),

            // Navigation Tabs
            NavigationTabsWidget(
              selectedTab: _controller.selectedTab,
              onTabChanged: (index) => _controller.setSelectedTab(index),
            ),

            // Content based on selected tab
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    if (_controller.selectedTab == 0 ||
                        _controller.selectedTab == 1 ||
                        _controller.selectedTab ==
                            2) // Gold tab (0), Gold Bars tab (1), or Gold Coins tab (2)
                      ..._buildGoldBarsContent(),
                    // Add other tabs content here if needed
                  ],
                ),
              ),
            ),

            // Footer with company logos
            FooterWidget(scrollController: _scrollService.scrollController),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildGoldBarsContent() {
    return [
      // Gold bars price table
      if (_controller.selectedTab == 0) // Gold tab (ذهب)
        _buildGoldTable()
      else if (_controller.selectedTab == 1) // Gold Bars tab (سبائك)
        _buildGoldBarsTable()
      else if (_controller.selectedTab == 2) // Gold Coins tab (العملات الذهبية)
        _buildGoldCoinsTable(),

      SizedBox(height: 16.h),

      // Buy/Sell Buttons
      _buildBuySellButtons(),

      SizedBox(height: 16.h),

      // Quantity input fields
      _buildQuantityInputs(),

      SizedBox(height: 16.h),

      // Commission section
      _buildCommissionSection(),

      SizedBox(height: 16.h),

      // Account summary
      _buildAccountSummary(),

      SizedBox(height: 16.h),
    ];
  }

  Widget _buildGoldTable() {
    return BlocBuilder<GoldPricesCubit, GoldPricesState>(
      builder: (context, state) {
        if (state is GoldPricesLoading) {
          return _buildGoldTableShimmer();
        } else if (state is GoldPricesError) {
          return _buildGoldTableError(state.message);
        } else if (state is GoldPricesSuccess) {
          return _buildGoldTableContent(state.data);
        }
        return _buildGoldTableShimmer();
      },
    );
  }

  Widget _buildGoldTableContent(GoldPricesData data) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row: Price gap and Karat 24
          Row(
            children: [
              Expanded(
                flex: 4,
                child: _buildKarat24Card(data: data),
              ),
              SizedBox(width: 12.w),
              Expanded(
                flex: 3,
                child: _buildPriceGapCard(data: data),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          // Middle row: Karats 14, 18, 21
          Row(
            children: [
              Expanded(
                child: _buildKaratCard("14", data: data),
              ),
              SizedBox(width: 6.w),
              Expanded(
                child: _buildKaratCard("18", data: data),
              ),
              SizedBox(width: 6.w),
              Expanded(
                child: _buildKaratCard("21", data: data),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          // Bottom row: Gold pound price and Dollar/Ounce
          Row(
            children: [
              Expanded(
                flex: 4,
                child: _buildDollarOunceCard(data: data),
              ),
              SizedBox(width: 8.w),
              Expanded(
                flex: 3,
                child: _buildGoldPoundCard(data: data),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGoldTableShimmer() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row: Price gap and Karat 24
          Row(
            children: [
              Expanded(
                flex: 4,
                child: _buildShimmerCard(height: 61.h),
              ),
              SizedBox(width: 12.w),
              Expanded(
                flex: 3,
                child: _buildShimmerCard(height: 61.h),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          // Middle row: Karats 14, 18, 21
          Row(
            children: [
              Expanded(
                child: _buildShimmerCard(height: 75.h),
              ),
              SizedBox(width: 6.w),
              Expanded(
                child: _buildShimmerCard(height: 75.h),
              ),
              SizedBox(width: 6.w),
              Expanded(
                child: _buildShimmerCard(height: 75.h),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          // Bottom row: Gold pound price and Dollar/Ounce
          Row(
            children: [
              Expanded(
                flex: 4,
                child: _buildShimmerCard(height: 61.h),
              ),
              SizedBox(width: 8.w),
              Expanded(
                flex: 3,
                child: _buildShimmerCard(height: 61.h),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildShimmerCard({required double height}) {
    return Shimmer(
      duration: const Duration(seconds: 2),
      color: AppColors.goldYellow.withOpacity(0.3),
      child: Container(
        height: height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF3F3F46).withOpacity(0.1),
              Colors.black.withOpacity(0.1),
            ],
          ),
          borderRadius: BorderRadius.circular(15.r),
          border: Border.all(
            color: AppColors.goldYellow.withOpacity(0.3),
            width: 1.w,
          ),
        ),
      ),
    );
  }

  Widget _buildGoldTableError(String message) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Colors.red.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: Colors.red, width: 1),
        ),
        child: Column(
          children: [
            Icon(Icons.error_outline, color: Colors.red, size: 32.sp),
            SizedBox(height: 8.h),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.dynamiccairoGoogleFont(
                fontSize: 12.sp,
                color: Colors.red,
              ),
            ),
            SizedBox(height: 8.h),
            ElevatedButton(
              onPressed: () {
                _goldPricesCubit.fetchGoldPrices();
              },
              child: Text('إعادة المحاولة'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceGapCard({GoldPricesData? data}) {
    // Calculate price gap from 24K buy and sell prices
    final priceGap = data != null
        ? (data.getSellPrice('24') ?? 0) - (data.getBuyPrice('24') ?? 0)
        : double.tryParse(_controller.priceGap) ?? 0.0;

    // Get last update time from state or use current time
    final lastUpdateTime = _lastUpdateTime ?? DateTime.now();
    final lastUpdate =
        '${lastUpdateTime.hour.toString().padLeft(2, '0')}:${lastUpdateTime.minute.toString().padLeft(2, '0')}:${lastUpdateTime.second.toString().padLeft(2, '0')}';

    return Container(
      height: 61.h,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF3F3F46).withOpacity(0.1),
            Colors.black.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(12.42.r),
        border: Border.all(
          color: AppColors.goldYellow,
          width: 0.828.w,
        ),
      ),
      padding: EdgeInsets.all(10.76.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "الفجوه السعريه",
                style: AppTextStyles.dynamiccairoGoogleFont(
                  fontSize: 9.sp,
                  color: AppColors.whiteColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 2.h),
              Row(
                children: [
                  Icon(
                    Icons.trending_down,
                    color: const Color(0xFFF75A65),
                    size: 12.54.sp,
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    "${priceGap.toStringAsFixed(2)} -",
                    style: AppTextStyles.dynamiccairoGoogleFont(
                      fontSize: 9.936.sp,
                      color: const Color(0xFFF75A65),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(width: 9.108.w),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                "اخر تحديث",
                style: AppTextStyles.dynamiccairoGoogleFont(
                  fontSize: 6.624.sp,
                  color: const Color(0xFF9B9B9C),
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                lastUpdate,
                style: AppTextStyles.dynamiccairoGoogleFont(
                  fontSize: 8.28.sp,
                  color: AppColors.goldYellow,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildKarat24Card({GoldPricesData? data}) {
    final sellPrice = data?.getSellPrice('24') ?? 0.0;
    final buyPrice = data?.getBuyPrice('24') ?? 0.0;

    return Container(
      height: 61.h,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF3F3F46).withOpacity(0.1),
            Colors.black.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(13.75.r),
        border: Border.all(
          color: AppColors.goldYellow,
          width: 0.917.w,
        ),
      ),
      padding: EdgeInsets.all(12.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "عيار 24",
                style: AppTextStyles.dynamiccairoGoogleFont(
                  fontSize: 12.833.sp,
                  color: AppColors.goldYellow,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(width: 10.083.w),
              InkWell(
                onTap: () {
                  _goldPricesCubit.refreshGoldPrices();
                },
                child: Icon(
                  Icons.refresh,
                  color: AppColors.goldYellow,
                  size: 16.5.sp,
                ),
              ),
            ],
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                    child: Text(
                      "بيع",
                      style: AppTextStyles.dynamiccairoGoogleFont(
                        fontSize: 8.sp,
                        color: const Color(0xFF7F8846),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    "${HomeUtils.formatNumber(sellPrice.toInt())} جنيه",
                    style: AppTextStyles.dynamiccairoGoogleFont(
                      fontSize: 10.sp,
                      color: AppColors.whiteColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 5.h),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                    child: Text(
                      "شراء",
                      style: AppTextStyles.dynamiccairoGoogleFont(
                        fontSize: 8.sp,
                        color: const Color(0xFFF75A65),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    "${HomeUtils.formatNumber(buyPrice.toInt())} جنيه",
                    style: AppTextStyles.dynamiccairoGoogleFont(
                      fontSize: 10.sp,
                      color: AppColors.whiteColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildKaratCard(String karat, {GoldPricesData? data}) {
    final sellPrice = data?.getSellPrice(karat) ?? 0.0;
    final buyPrice = data?.getBuyPrice(karat) ?? 0.0;

    return Container(
      height: 75.h,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF3F3F46).withOpacity(0.1),
            Colors.black.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(15.r),
        border: Border.all(
          color: AppColors.goldYellow,
          width: 1.w,
        ),
      ),
      padding: EdgeInsets.all(10.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            "عيار $karat",
            style: AppTextStyles.dynamiccairoGoogleFont(
              fontSize: 12.sp,
              color: AppColors.goldYellow,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 2.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "بيع",
                style: AppTextStyles.dynamiccairoGoogleFont(
                  fontSize: 7.sp,
                  color: AppColors.whiteColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(width: 4.w),
              Text(
                "${HomeUtils.formatNumber(sellPrice.toInt())} جنيه",
                style: AppTextStyles.dynamiccairoGoogleFont(
                  fontSize: 10.sp,
                  color: AppColors.whiteColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          SizedBox(height: 5.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "شراء",
                style: AppTextStyles.dynamiccairoGoogleFont(
                  fontSize: 7.sp,
                  color: AppColors.whiteColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(width: 4.w),
              Text(
                "${HomeUtils.formatNumber(buyPrice.toInt())} جنيه",
                style: AppTextStyles.dynamiccairoGoogleFont(
                  fontSize: 10.sp,
                  color: AppColors.whiteColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGoldPoundCard({GoldPricesData? data}) {
    // Gold pound price can be calculated from per gram price * 8 (standard gold pound weight)
    final goldPoundPrice = data != null
        ? (double.tryParse(data.perGram) ?? 0.0) * 8
        : _controller.goldPoundPrice.toDouble();

    return Container(
      height: 61.h,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF3F3F46).withOpacity(0.1),
            Colors.black.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(15.r),
        border: Border.all(
          color: AppColors.goldYellow,
          width: 1.w,
        ),
      ),
      padding: EdgeInsets.all(10.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            "سعر جنية الذهب",
            style: AppTextStyles.dynamiccairoGoogleFont(
              fontSize: 10.sp,
              color: AppColors.goldYellow,
            ),
          ),
          Container(
            height: 1.h,
            width: double.infinity,
            margin: EdgeInsets.symmetric(vertical: 8.h),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  const Color(0xFFE4B75E),
                  const Color(0xFF998151),
                ],
              ),
            ),
          ),
          Text(
            "${HomeUtils.formatNumber(goldPoundPrice.toInt())} جنيه",
            style: AppTextStyles.dynamiccairoGoogleFont(
              fontSize: 10.sp,
              color: AppColors.whiteColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDollarOunceCard({GoldPricesData? data}) {
    // Calculate ounce price from per gram price * 31.1 (standard ounce weight in grams)
    final ouncePrice = data != null
        ? (double.tryParse(data.perGram) ?? 0.0) * 31.1
        : _controller.ouncePrice;

    // Dollar saga can be calculated or use default
    final dollarSaga = data != null
        ? (double.tryParse(data.perGram) ?? 0.0) / 100 // Approximate conversion
        : _controller.dollarSaga;

    return Container(
      height: 61.h,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF3F3F46).withOpacity(0.1),
            Colors.black.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(
          color: AppColors.goldYellow,
          width: 0.828.w,
        ),
      ),
      padding: EdgeInsets.all(12.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "دولار الصاغة",
                style: AppTextStyles.dynamiccairoGoogleFont(
                  fontSize: 10.sp,
                  color: AppColors.goldYellow,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                "${dollarSaga.toStringAsFixed(2)} جنيه",
                style: AppTextStyles.dynamiccairoGoogleFont(
                  fontSize: 10.sp,
                  color: AppColors.whiteColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "الاونصه",
                style: AppTextStyles.dynamiccairoGoogleFont(
                  fontSize: 10.sp,
                  color: AppColors.goldYellow,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                "${HomeUtils.formatNumber(ouncePrice.toInt())} جنيه",
                style: AppTextStyles.dynamiccairoGoogleFont(
                  fontSize: 10.sp,
                  color: AppColors.whiteColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGoldBarsTable() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(
            color: AppColors.goldYellow,
            width: 1,
          ),
          borderRadius: BorderRadius.circular(24.r),
        ),
        padding: EdgeInsets.all(0.5.w), // Border width
        child: Container(
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(24.r),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Stack(
                children: [
                  // Vertical gradient lines (continuous) - 3 lines dividing 4 columns
                  Positioned(
                    left: constraints.maxWidth / 4,
                    top: 0,
                    bottom: 0,
                    child: Container(
                      width: 1.w,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            const Color(0xFFE4B75E),
                            const Color(0xFF998151),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: constraints.maxWidth / 2,
                    top: 0,
                    bottom: 0,
                    child: Container(
                      width: 1.w,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            const Color(0xFFE4B75E),
                            const Color(0xFF998151),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 3 * constraints.maxWidth / 4,
                    top: 0,
                    bottom: 0,
                    child: Container(
                      width: 1.w,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            const Color(0xFFE4B75E),
                            const Color(0xFF998151),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Table content
                  Column(
                    children: [
                      // Table header
                      IntrinsicHeight(
                        child: Container(
                          padding: EdgeInsets.symmetric(
                              vertical: 9.4.h, horizontal: 8.w),
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color: AppColors.goldYellow,
                                width: 1,
                              ),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // الوزن (Weight) - First column from right
                              Expanded(
                                child: Text(
                                  "الوزن",
                                  textAlign: TextAlign.center,
                                  style: AppTextStyles.dynamiccairoGoogleFont(
                                    fontSize: 10.sp,
                                    color: AppColors.whiteColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              // BTC - Second column
                              Expanded(
                                child: Text(
                                  "BTC",
                                  textAlign: TextAlign.center,
                                  style: AppTextStyles.dynamiccairoGoogleFont(
                                    fontSize: 10.sp,
                                    color: AppColors.whiteColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              // SAM - Third column
                              Expanded(
                                child: Text(
                                  "SAM",
                                  textAlign: TextAlign.center,
                                  style: AppTextStyles.dynamiccairoGoogleFont(
                                    fontSize: 10.sp,
                                    color: AppColors.whiteColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              // Gold Era - Fourth column (leftmost)
                              Expanded(
                                child: Text(
                                  "Gold Era",
                                  textAlign: TextAlign.center,
                                  style: AppTextStyles.dynamiccairoGoogleFont(
                                    fontSize: 10.sp,
                                    color: AppColors.whiteColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Table rows
                      ..._controller.goldBars.map((bar) {
                        final isLast = _controller.goldBars.indexOf(bar) ==
                            _controller.goldBars.length - 1;
                        return IntrinsicHeight(
                          child: Stack(
                            children: [
                              // Horizontal gradient line at bottom (except last row)
                              if (!isLast)
                                Positioned(
                                  left: 0,
                                  right: 0,
                                  bottom: 0,
                                  child: Container(
                                    height: 1.h,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.centerLeft,
                                        end: Alignment.centerRight,
                                        colors: [
                                          const Color(0xFFE4B75E),
                                          const Color(0xFF998151),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              Container(
                                padding: EdgeInsets.symmetric(
                                    vertical: 8.h, horizontal: 8.w),
                                child: Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    // الوزن (Weight) - First column from right
                                    Expanded(
                                      child: Text(
                                        bar.weight,
                                        textAlign: TextAlign.center,
                                        style: AppTextStyles
                                            .dynamiccairoGoogleFont(
                                          fontSize: 8.sp,
                                          color: AppColors.whiteColor,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                    // BTC - Second column
                                    Expanded(
                                      child: Text(
                                        HomeUtils.formatNumber(bar.btc),
                                        textAlign: TextAlign.center,
                                        style: AppTextStyles
                                            .dynamiccairoGoogleFont(
                                          fontSize: 8.sp,
                                          color: AppColors.whiteColor,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                    // SAM - Third column
                                    Expanded(
                                      child: Text(
                                        HomeUtils.formatNumber(bar.sam),
                                        textAlign: TextAlign.center,
                                        style: AppTextStyles
                                            .dynamiccairoGoogleFont(
                                          fontSize: 8.sp,
                                          color: AppColors.whiteColor,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                    // Gold Era - Fourth column (leftmost)
                                    Expanded(
                                      child: Text(
                                        HomeUtils.formatNumber(bar.goldEra),
                                        textAlign: TextAlign.center,
                                        style: AppTextStyles
                                            .dynamiccairoGoogleFont(
                                          fontSize: 8.sp,
                                          color: AppColors.whiteColor,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildGoldCoinsTable() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(
            color: AppColors.goldYellow,
            width: 1,
          ),
          borderRadius: BorderRadius.circular(24.r),
        ),
        padding: EdgeInsets.all(0.5.w), // Border width
        child: Container(
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(24.r),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Stack(
                children: [
                  // Vertical gradient lines (continuous) - 3 lines dividing 4 columns
                  Positioned(
                    left: constraints.maxWidth / 4,
                    top: 0,
                    bottom: 0,
                    child: Container(
                      width: 1.w,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            const Color(0xFFE4B75E),
                            const Color(0xFF998151),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: constraints.maxWidth / 2,
                    top: 0,
                    bottom: 0,
                    child: Container(
                      width: 1.w,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            const Color(0xFFE4B75E),
                            const Color(0xFF998151),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 3 * constraints.maxWidth / 4,
                    top: 0,
                    bottom: 0,
                    child: Container(
                      width: 1.w,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            const Color(0xFFE4B75E),
                            const Color(0xFF998151),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Table content
                  Column(
                    children: [
                      // Table header
                      IntrinsicHeight(
                        child: Container(
                          padding: EdgeInsets.symmetric(
                              vertical: 9.4.h, horizontal: 8.w),
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color: AppColors.goldYellow,
                                width: 1,
                              ),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // الوزن (Weight) - First column from right
                              Expanded(
                                child: Text(
                                  "الوزن",
                                  textAlign: TextAlign.center,
                                  style: AppTextStyles.dynamiccairoGoogleFont(
                                    fontSize: 10.sp,
                                    color: AppColors.whiteColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              // BTC - Second column
                              Expanded(
                                child: Text(
                                  "BTC",
                                  textAlign: TextAlign.center,
                                  style: AppTextStyles.dynamiccairoGoogleFont(
                                    fontSize: 10.sp,
                                    color: AppColors.whiteColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              // SAM - Third column
                              Expanded(
                                child: Text(
                                  "SAM",
                                  textAlign: TextAlign.center,
                                  style: AppTextStyles.dynamiccairoGoogleFont(
                                    fontSize: 10.sp,
                                    color: AppColors.whiteColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              // Gold Era - Fourth column (leftmost)
                              Expanded(
                                child: Text(
                                  "Gold Era",
                                  textAlign: TextAlign.center,
                                  style: AppTextStyles.dynamiccairoGoogleFont(
                                    fontSize: 10.sp,
                                    color: AppColors.whiteColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Table rows
                      ..._controller.goldCoins.map((coin) {
                        final isLast = _controller.goldCoins.indexOf(coin) ==
                            _controller.goldCoins.length - 1;
                        return IntrinsicHeight(
                          child: Stack(
                            children: [
                              // Horizontal gradient line at bottom (except last row)
                              if (!isLast)
                                Positioned(
                                  left: 0,
                                  right: 0,
                                  bottom: 0,
                                  child: Container(
                                    height: 1.h,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.centerLeft,
                                        end: Alignment.centerRight,
                                        colors: [
                                          const Color(0xFFE4B75E),
                                          const Color(0xFF998151),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              Container(
                                padding: EdgeInsets.symmetric(
                                    vertical: 8.h, horizontal: 8.w),
                                child: Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    // الوزن (Weight) - First column from right
                                    Expanded(
                                      child: Text(
                                        coin.weight,
                                        textAlign: TextAlign.center,
                                        style: AppTextStyles
                                            .dynamiccairoGoogleFont(
                                          fontSize: 8.sp,
                                          color: AppColors.whiteColor,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                    // BTC - Second column
                                    Expanded(
                                      child: Text(
                                        HomeUtils.formatNumber(coin.btc),
                                        textAlign: TextAlign.center,
                                        style: AppTextStyles
                                            .dynamiccairoGoogleFont(
                                          fontSize: 8.sp,
                                          color: AppColors.whiteColor,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                    // SAM - Third column
                                    Expanded(
                                      child: Text(
                                        HomeUtils.formatNumber(coin.sam),
                                        textAlign: TextAlign.center,
                                        style: AppTextStyles
                                            .dynamiccairoGoogleFont(
                                          fontSize: 8.sp,
                                          color: AppColors.whiteColor,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                    // Gold Era - Fourth column (leftmost)
                                    Expanded(
                                      child: Text(
                                        HomeUtils.formatNumber(coin.goldEra),
                                        textAlign: TextAlign.center,
                                        style: AppTextStyles
                                            .dynamiccairoGoogleFont(
                                          fontSize: 8.sp,
                                          color: AppColors.whiteColor,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildBuySellButtons() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        children: [
          // Sell Button (highlighted in image)
          Expanded(
            child: InkWell(
              onTap: () => _controller.toggleBuySell(),
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 10.h),
                decoration: BoxDecoration(
                  gradient: _controller.isBuySelected
                      ? null
                      : LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            const Color(0xFF998151),
                            const Color(0xFF332B1B),
                          ],
                        ),
                  color: _controller.isBuySelected ? Colors.transparent : null,
                  borderRadius: BorderRadius.circular(10.r),
                  border: _controller.isBuySelected
                      ? Border.all(
                          color: AppColors.goldYellow,
                          width: 1,
                        )
                      : null,
                ),
                child: Center(
                  child: Text(
                    "بيع",
                    style: AppTextStyles.dynamiccairoGoogleFont(
                      fontSize: 13.sp,
                      color: AppColors.whiteColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: 17.w),
          // Buy Button
          Expanded(
            child: InkWell(
              onTap: () => _controller.toggleBuySell(),
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 10.h),
                decoration: BoxDecoration(
                  gradient: _controller.isBuySelected
                      ? LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            const Color(0xFF998151),
                            const Color(0xFF332B1B),
                          ],
                        )
                      : null,
                  color: _controller.isBuySelected ? null : Colors.transparent,
                  borderRadius: BorderRadius.circular(10.r),
                  border: _controller.isBuySelected
                      ? null
                      : Border.all(
                          color: AppColors.goldYellow,
                          width: 1,
                        ),
                ),
                child: Center(
                  child: Text(
                    "شراء",
                    style: AppTextStyles.dynamiccairoGoogleFont(
                      fontSize: 13.sp,
                      color: AppColors.whiteColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuantityInputs() {
    final inputWeights = ["1g", "2.5g", "5g", "10g"];
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF3F3F46).withOpacity(0.1),
              Colors.black.withOpacity(0.1),
            ],
          ),
          borderRadius: BorderRadius.circular(24.r),
          border: Border.all(
            color: AppColors.goldYellow,
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            ...inputWeights.map((weight) {
              return Padding(
                padding: EdgeInsets.only(bottom: 14.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Text on the right
                    Text(
                      "${weight.replaceAll('g', '')} جرام",
                      style: AppTextStyles.dynamiccairoGoogleFont(
                        fontSize: 11.sp,
                        color: AppColors.whiteColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(width: 10.w),
                    // Input field on the left
                    Container(
                      width: 250.w,
                      height: 21.h,
                      decoration: BoxDecoration(
                        // color: const Color(0xFF332B1B),
                        borderRadius: BorderRadius.circular(5.r),
                        border: Border.all(
                          color: const Color(0xFF332B1B),
                          width: 0.5,
                        ),
                      ),
                      child: Row(
                        children: [
                          // Value display
                          Expanded(
                            child: Text(
                              "${_controller.barQuantities[weight]?.quantity ?? 0}",
                              textAlign: TextAlign.center,
                              style: AppTextStyles.dynamiccairoGoogleFont(
                                fontSize: 10.sp,
                                color: AppColors.whiteColor,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),

                          // Spinner icon on the left
                          Padding(
                            padding: EdgeInsets.only(left: 6.w),
                            child: InkWell(
                              onTap: () =>
                                  _controller.updateBarQuantity(weight, 1),
                              child: SizedBox(
                                width: 12.w,
                                height: 15.h,
                                child: OverflowBox(
                                  maxHeight: 15.h,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.keyboard_arrow_up,
                                        color: AppColors.goldYellow,
                                        size: 8.2.sp,
                                      ),
                                      Transform.translate(
                                        offset: Offset(0, -3.h),
                                        child: InkWell(
                                          onTap: () => _controller
                                              .updateBarQuantity(weight, -1),
                                          child: Icon(
                                            Icons.keyboard_arrow_down,
                                            color: AppColors.goldYellow,
                                            size: 8.2.sp,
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
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildCommissionSection() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF3F3F46).withOpacity(0.1),
                  Colors.black.withOpacity(0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(24.r),
              border: Border.all(
                color: AppColors.goldYellow,
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "عموله المحل عند البيع",
                  style: AppTextStyles.dynamiccairoGoogleFont(
                    fontSize: 10.sp,
                    color: AppColors.whiteColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 8.h),
                Container(
                  height: 21.h,
                  decoration: BoxDecoration(
                    // color: const Color(0xFF332B1B),
                    borderRadius: BorderRadius.circular(5.sp),
                    border: Border.all(
                      color: const Color(0xFF332B1B),
                      width: 0.5,
                    ),
                  ),
                  child: TextField(
                    controller: _commissionController,
                    textAlign: TextAlign.center,
                    textAlignVertical: TextAlignVertical.center,
                    keyboardType: TextInputType.number,
                    style: AppTextStyles.dynamiccairoGoogleFont(
                      fontSize: 10.sp,
                      color: AppColors.whiteColor,
                    ),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      filled: true,
                      fillColor: Colors.transparent,
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 10.h,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountSummary() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title outside the container
          Text(
            "نتيجه الحساب",
            style: AppTextStyles.dynamiccairoGoogleFont(
              fontSize: 11.sp,
              color: AppColors.whiteColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 15.h),
          // Main container with golden border and gradient
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.1),
                  const Color(0xFF3F3F46).withOpacity(0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(24.r),
              border: Border.all(
                color: AppColors.goldYellow,
                width: 1,
              ),
            ),
            child: Column(
              children: [
                // قيمة السبائك
                _buildSummaryRow("قيمه السبائك", _controller.totalBarsValue),
                SizedBox(height: 10.h),
                // عمولة المحل
                _buildSummaryRow("عموله المحل", _controller.commissionValue),
                SizedBox(height: 25.h),
                // القيمة النهائية (highlighted with gradient)
                Container(
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        const Color(0xFF998151).withOpacity(0.3),
                        const Color(0xFF332B1B).withOpacity(0.3),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(10.r),
                    border: Border.all(
                      color: AppColors.goldYellow,
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "القيمه النهائيه",
                        style: AppTextStyles.dynamiccairoGoogleFont(
                          fontSize: 10.sp,
                          color: AppColors.whiteColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        "${HomeUtils.formatNumber(_controller.finalValue)} ر.س",
                        style: AppTextStyles.dynamiccairoGoogleFont(
                          fontSize: 10.sp,
                          color: AppColors.whiteColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, int value) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 2.5.h, horizontal: 12.w),
      height: 25.h,
      decoration: BoxDecoration(
        // color: const Color(0xFF332B1B),
        borderRadius: BorderRadius.circular(5.r),
        border: Border.all(
          color: const Color(0xFF332B1B),
          width: 0.5,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTextStyles.dynamiccairoGoogleFont(
              fontSize: 10.sp,
              color: AppColors.whiteColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            "${HomeUtils.formatNumber(value)} ر.س",
            style: AppTextStyles.dynamiccairoGoogleFont(
              fontSize: 10.sp,
              color: AppColors.whiteColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
