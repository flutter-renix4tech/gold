import 'dart:async';

import 'package:aspire_tech/core/utils/app_colors/app_color.dart';
import 'package:aspire_tech/core/utils/app_images/app_images.dart';
import 'package:aspire_tech/core/utils/app_text_styles/app_text_styles.dart';
import 'package:aspire_tech/features/home/controller/home_controller.dart';
import 'package:aspire_tech/features/home/model/gold_prices_response.dart';
import 'package:aspire_tech/features/home/model/manufacturing_costs.dart';
import 'package:aspire_tech/features/home/service/scroll_service.dart';
import 'package:aspire_tech/features/home/utils/home_utils.dart';
import 'package:aspire_tech/features/home/view/widgets/branch_details_dialog.dart';
import 'package:aspire_tech/features/home/view/widgets/dropdown_helper.dart';
import 'package:aspire_tech/features/home/view/widgets/footer_widget.dart';
import 'package:aspire_tech/features/home/view/widgets/header_widget.dart';
import 'package:aspire_tech/features/home/view/widgets/navigation_tabs_widget.dart';
import 'package:aspire_tech/features/home/model/branch.dart';
import 'package:aspire_tech/features/home/model/province.dart';
import 'package:aspire_tech/features/home/view_model/cubit/banners_cubit.dart';
import 'package:aspire_tech/features/home/view_model/cubit/gold_prices_cubit.dart';
import 'package:aspire_tech/features/home/view_model/cubit/latest_prices_cubit.dart';
import 'package:aspire_tech/features/home/view_model/cubit/provinces_cubit.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer_animation/shimmer_animation.dart';
import 'package:url_launcher/url_launcher.dart';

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
  late final LatestPricesCubit _latestPricesCubit;
  late final ProvincesCubit _provincesCubit;
  late final BannersCubit _bannersCubit;
  Timer? _autoRefreshTimer;
  Timer? _scrollDebounceTimer;
  DateTime? _lastUpdateTime;
  late final ScrollController _verticalScrollController;
  bool _showFooter = false;
  final Map<String, TextEditingController> _karatControllers = {};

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
    _verticalScrollController = ScrollController();
    _verticalScrollController.addListener(_onVerticalScroll);
    _commissionController = TextEditingController();
    _commissionController.addListener(_onCommissionChanged);

    // Initialize karat quantity controllers with empty text
    final karats = ["14", "18", "21", "24"];
    for (final karat in karats) {
      final quantity = _controller.karatQuantities[karat]?.quantity ?? 0;
      final controller = TextEditingController(
        text: quantity > 0 ? quantity.toString() : '',
      );
      _karatControllers[karat] = controller;
    }

    _scrollService.startContinuousScroll();
    _controller.addListener(_onControllerChanged);
    _goldPricesCubit = GoldPricesCubit()..fetchGoldPrices();
    _latestPricesCubit = LatestPricesCubit()..fetchLatestPrices();
    _provincesCubit = ProvincesCubit()..fetchProvinces();
    _bannersCubit = BannersCubit()..fetchBanners();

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

  void _onVerticalScroll() {
    if (!_verticalScrollController.hasClients) return;

    // Cancel previous timer to debounce scroll events
    _scrollDebounceTimer?.cancel();

    // Debounce scroll events (update every 100ms instead of every frame)
    _scrollDebounceTimer = Timer(const Duration(milliseconds: 100), () {
      if (!_verticalScrollController.hasClients || !mounted) return;

      final position = _verticalScrollController.position;
      final maxScroll = position.maxScrollExtent;
      final currentScroll = position.pixels;

      // Show footer when user is near the bottom (within 100 pixels)
      final shouldShow = currentScroll >= maxScroll - 100;

      if (shouldShow != _showFooter) {
        setState(() {
          _showFooter = shouldShow;
        });
      }
    });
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
          _latestPricesCubit.fetchLatestPrices();
        }
      }
    });
  }

  @override
  void dispose() {
    _autoRefreshTimer?.cancel();
    _scrollDebounceTimer?.cancel();
    _controller.removeListener(_onControllerChanged);
    _verticalScrollController.removeListener(_onVerticalScroll);
    _verticalScrollController.dispose();
    _controller.dispose();
    _scrollService.dispose();
    _commissionController.dispose();
    // Dispose karat controllers
    for (final controller in _karatControllers.values) {
      controller.dispose();
    }
    _karatControllers.clear();
    _goldPricesCubit.close();
    _latestPricesCubit.close();
    _provincesCubit.close();
    _bannersCubit.close();
    super.dispose();
  }

  void _onControllerChanged() {
    if (mounted) {
      // Update karat controllers when values change
      for (final entry in _karatControllers.entries) {
        final karat = entry.key;
        final controller = entry.value;
        final quantity = _controller.karatQuantities[karat]?.quantity ?? 0;
        final newText = quantity > 0 ? quantity.toString() : '';
        if (controller.text != newText) {
          controller.text = newText;
        }
      }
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

  /// Refresh all data when user pulls down
  Future<void> _onRefresh() async {
    // Fetch all data in parallel
    await Future.wait([
      _goldPricesCubit.fetchGoldPrices(),
      _latestPricesCubit.fetchLatestPrices(),
      _provincesCubit.fetchProvinces(),
      _bannersCubit.fetchBanners(),
    ]);
  }

  /// Make a phone call
  Future<void> _makePhoneCall(String phoneNumber) async {
    try {
      // Remove spaces from phone number for tel: URI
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
  Future<void> _openWhatsApp(String phoneNumber) async {
    try {
      // Remove all non-digit characters including spaces and +
      String cleanNumber = phoneNumber.replaceAll(RegExp(r'[^\d]'), '');

      // Handle numbers with country code
      if (phoneNumber.trim().startsWith('+')) {
        // Number already has country code, keep as is (already cleaned)
        // cleanNumber already has country code
      } else if (phoneNumber.trim().startsWith('00')) {
        // Remove 00 prefix
        cleanNumber = cleanNumber.substring(2);
      } else if (cleanNumber.startsWith('0')) {
        // Remove leading zero and add Egypt country code (20)
        cleanNumber = '20${cleanNumber.substring(1)}';
      } else if (!cleanNumber.startsWith('20') &&
          !cleanNumber.startsWith('966')) {
        // If no country code, add Egypt country code (20)
        cleanNumber = '20$cleanNumber';
      }

      debugPrint(
          'Opening WhatsApp with number: $cleanNumber (original: $phoneNumber)');

      // Try WhatsApp direct scheme first (more reliable on Android)
      // Don't check canLaunchUrl as it may return false even when WhatsApp is installed
      try {
        final whatsappUri = Uri.parse('whatsapp://send?phone=$cleanNumber');
        await launchUrl(whatsappUri, mode: LaunchMode.externalApplication);
        debugPrint('Launched WhatsApp with whatsapp:// scheme');
        return;
      } catch (e) {
        debugPrint('Error with whatsapp://: $e');
      }

      // Try WhatsApp web URL
      try {
        final webUri = Uri.parse('https://wa.me/$cleanNumber');
        await launchUrl(webUri, mode: LaunchMode.externalApplication);
        debugPrint('Launched WhatsApp with wa.me URL');
        return;
      } catch (e) {
        debugPrint('Error with wa.me: $e');
      }

      // Try alternative format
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

  /// Show contact options bottom sheet
  void _showContactOptionsBottomSheet(BuildContext context) {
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
          padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 16.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: Colors.grey[600],
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
              SizedBox(height: 20.h),
              Text(
                "اختر طريقة التواصل",
                style: AppTextStyles.dynamiccairoGoogleFont(
                  fontSize: 16.sp,
                  color: AppColors.whiteColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 24.h),
              // Phone call option
              InkWell(
                onTap: () {
                  Navigator.pop(context);
                  _makePhoneCall("+20 10 66622401");
                },
                child: Container(
                  padding:
                      EdgeInsets.symmetric(vertical: 16.h, horizontal: 16.w),
                  decoration: BoxDecoration(
                    color: AppColors.goldYellow.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: AppColors.goldYellow,
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.phone,
                        color: AppColors.goldYellow,
                        size: 28.sp,
                      ),
                      SizedBox(width: 12.w),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            "اتصال",
                            style: AppTextStyles.dynamiccairoGoogleFont(
                              fontSize: 14.sp,
                              color: AppColors.whiteColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            "+20 10 66622401",
                            style: AppTextStyles.dynamiccairoGoogleFont(
                              fontSize: 12.sp,
                              color: AppColors.goldYellow,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              // WhatsApp Egypt
              InkWell(
                onTap: () {
                  Navigator.pop(context);
                  _openWhatsApp("+20 10 66622401");
                },
                child: Container(
                  padding:
                      EdgeInsets.symmetric(vertical: 16.h, horizontal: 16.w),
                  decoration: BoxDecoration(
                    color: const Color(0xFF25D366).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: const Color(0xFF25D366),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Padding(
                        padding: EdgeInsets.all(8.w),
                        child: Image.asset(
                          AppImages.whatsappIcon,
                          width: 32.w,
                          height: 32.h,
                          fit: BoxFit.contain,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            "واتساب",
                            style: AppTextStyles.dynamiccairoGoogleFont(
                              fontSize: 14.sp,
                              color: AppColors.whiteColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            "+20 10 66622401",
                            style: AppTextStyles.dynamiccairoGoogleFont(
                              fontSize: 12.sp,
                              color: const Color(0xFF25D366),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 20.h),
            ],
          ),
        );
      },
    );
  }

  void _showGovernorateDropdown(BuildContext context) {
    final state = _provincesCubit.state;
    if (state is! ProvincesSuccess) {
      return;
    }

    _controller.setGovernorateDropdownOpen(true);

    DropdownHelper.showDropdown<Province>(
      context: context,
      key: _governorateDropdownKey,
      items: state.provinces,
      selectedItem: _controller.locationData.province,
      getDisplayText: (province) => province.name,
      onItemSelected: (province) {
        _controller.updateProvince(province);
        _controller.setGovernorateDropdownOpen(false);
      },
      onDismiss: () {
        _controller.setGovernorateDropdownOpen(false);
      },
    );
  }

  void _showBranchDropdown(BuildContext context) {
    final state = _provincesCubit.state;
    if (state is! ProvincesSuccess) {
      return;
    }

    final selectedProvince = _controller.locationData.province;
    if (selectedProvince == null) {
      return;
    }

    _controller.setBranchDropdownOpen(true);

    DropdownHelper.showDropdown<Branch>(
      context: context,
      key: _branchDropdownKey,
      items: selectedProvince.branches,
      selectedItem: _controller.locationData.branch,
      getDisplayText: (branch) => branch.name,
      onItemSelected: (branch) {
        _controller.updateBranch(branch);
        _controller.setBranchDropdownOpen(false);
      },
      onDismiss: () {
        _controller.setBranchDropdownOpen(false);
      },
    );
  }

  void _showMainBranchDropdown(BuildContext context) {
    final state = _provincesCubit.state;
    if (state is! ProvincesSuccess) {
      return;
    }

    // Collect all branches from all provinces for main branch selection
    final allBranches = <Branch>[];
    for (final province in state.provinces) {
      allBranches.addAll(province.branches);
    }

    _controller.setMainBranchDropdownOpen(true);

    DropdownHelper.showDropdown<Branch>(
      context: context,
      key: _mainBranchDropdownKey,
      items: allBranches,
      selectedItem: _controller.locationData.mainBranch,
      getDisplayText: (branch) => branch.name,
      icon: Icons.store_outlined,
      onItemSelected: (branch) {
        _controller.updateMainBranch(branch);
        _controller.setMainBranchDropdownOpen(false);
        // Show branch details dialog
        BranchDetailsDialog.show(context, branch);
      },
      onDismiss: () {
        _controller.setMainBranchDropdownOpen(false);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _goldPricesCubit),
        BlocProvider.value(value: _latestPricesCubit),
        BlocProvider.value(value: _provincesCubit),
        BlocProvider.value(value: _bannersCubit),
      ],
      child: Scaffold(
        backgroundColor: AppColors.darkBackground,
        body: Column(
          children: [
            // Header Section (contains SafeArea)
            BlocBuilder<GoldPricesCubit, GoldPricesState>(
              bloc: _goldPricesCubit,
              buildWhen: (previous, current) => previous != current,
              builder: (context, state) {
                DateTime? lastUpdate;
                if (state is GoldPricesSuccess) {
                  lastUpdate = state.lastUpdateTime;
                } else if (_lastUpdateTime != null) {
                  lastUpdate = _lastUpdateTime;
                }

                return HeaderWidget(
                  selectedGovernorate: _controller.locationData.governorateName,
                  selectedBranch: _controller.locationData.branchName,
                  selectedMainBranch: _controller.locationData.mainBranchName,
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
              child: RefreshIndicator(
                onRefresh: _onRefresh,
                color: AppColors.goldYellow,
                backgroundColor: AppColors.darkBackground,
                child: SingleChildScrollView(
                  controller: _verticalScrollController,
                  physics: const ClampingScrollPhysics(),
                  child: Column(
                    children: [
                      if (_controller.selectedTab == 0 ||
                          _controller.selectedTab == 1 ||
                          _controller.selectedTab ==
                              2) // Gold tab (0), Gold Bars tab (1), or Gold Coins tab (2)
                        ..._buildGoldBarsContent(),
                      // Add other tabs content here if needed

                      // Contact support label

                      // Footer with company logos - only show when scrolled to bottom
                      if (_showFooter)
                        FooterWidget(
                          scrollController: _scrollService.scrollController,
                          scrollService: _scrollService,
                        ),
                      Container(
                        padding: EdgeInsets.symmetric(
                            vertical: 0.h, horizontal: 16.w),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            InkWell(
                              onTap: () =>
                                  _showContactOptionsBottomSheet(context),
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
                                  _showContactOptionsBottomSheet(context),
                              child: Row(children: [
                                Text(
                                  "01145209670",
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
                    ],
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
    return RepaintBoundary(
      child: BlocBuilder<GoldPricesCubit, GoldPricesState>(
        bloc: _goldPricesCubit,
        buildWhen: (previous, current) => previous != current,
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
      ),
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
    return BlocBuilder<LatestPricesCubit, LatestPricesState>(
      bloc: _latestPricesCubit,
      buildWhen: (previous, current) => previous != current,
      builder: (context, state) {
        double priceGap = 0.0;
        bool isPositive = false;
        DateTime? lastUpdateTime;

        // Debug prints disabled for better performance
        // Uncomment and set _debugMode = true to enable
        // _debugPrint('🔍 _buildPriceGapCard - State Check: ${state.runtimeType}');

        if (state is LatestPricesSuccess) {
          // Get price gap from ask - bid (NO PARSING until calculation)
          final askString = state.data.ask;
          final bidString = state.data.bid;

          // Debug prints disabled for better performance
          if (askString != null && bidString != null) {
            // Parse ONLY when needed for calculation
            final askValue = double.tryParse(askString);
            final bidValue = double.tryParse(bidString);

            if (askValue != null && bidValue != null) {
              priceGap = askValue - bidValue;
              isPositive = priceGap >= 0;
            }
          }

          lastUpdateTime = state.lastUpdateTime;
        } else {
          // Fallback to default
          priceGap = double.tryParse(_controller.priceGap) ?? 0.0;
          isPositive = priceGap >= 0;
          lastUpdateTime = _lastUpdateTime ?? DateTime.now();
        }

        // Debug prints disabled for better performance

        final lastUpdate =
            '${lastUpdateTime.hour.toString().padLeft(2, '0')}:${lastUpdateTime.minute.toString().padLeft(2, '0')}:${lastUpdateTime.second.toString().padLeft(2, '0')}';

        // Determine color and icon based on sign
        final gapColor = isPositive
            ? const Color(0xFF7F8846) // Green for positive
            : const Color(0xFFF75A65); // Red for negative
        final gapIcon = isPositive ? Icons.trending_up : Icons.trending_down;
        final gapSign = isPositive ? '+' : '-';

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
                        gapIcon,
                        color: gapColor,
                        size: 12.54.sp,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        "${priceGap.toStringAsFixed(2)} $gapSign",
                        style: AppTextStyles.dynamiccairoGoogleFont(
                          fontSize: 9.936.sp,
                          color: gapColor,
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
      },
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
                child: SizedBox(
                  width: 22.w,
                  height: 22.h,
                  child: Image.asset(
                    "assets/images/iconsrefresh.png",
                    fit: BoxFit.contain,
                  ),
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
    // Get gold_pound from API
    final goldPoundPrice = data != null
        ? data.goldPound.toDouble()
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
            margin: EdgeInsets.symmetric(vertical: 8.h, horizontal: 10.w),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  const Color(0xFFE4B75E),
                  const Color.fromARGB(255, 104, 86, 51),
                  const Color(0xFFE4B75E),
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
    // Get ounce and sagha_dollar from API
    final ouncePrice =
        data != null ? data.ounce.toDouble() : _controller.ouncePrice;

    // Get sagha_dollar from API
    final dollarSaga =
        data != null ? data.saghaDollar.toDouble() : _controller.dollarSaga;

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
    return RepaintBoundary(
      child: BlocBuilder<GoldPricesCubit, GoldPricesState>(
        bloc: _goldPricesCubit,
        buildWhen: (previous, current) => previous != current,
        builder: (context, state) {
          GoldPricesData? goldPricesData;
          if (state is GoldPricesSuccess) {
            goldPricesData = state.data;

            // Debug prints disabled for better performance
          }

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
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    // الوزن (Weight) - First column from right
                                    Expanded(
                                      child: Text(
                                        "الوزن",
                                        textAlign: TextAlign.center,
                                        style: AppTextStyles
                                            .dynamiccairoGoogleFont(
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
                                        style: AppTextStyles
                                            .dynamiccairoGoogleFont(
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
                                        style: AppTextStyles
                                            .dynamiccairoGoogleFont(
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
                                        style: AppTextStyles
                                            .dynamiccairoGoogleFont(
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
                            ..._controller.goldBars
                                .asMap()
                                .entries
                                .map((entry) {
                              final index = entry.key;
                              final bar = entry.value;
                              final isLast =
                                  index == _controller.goldBars.length - 1;

                              // Calculate values: (24K price * weight) + (manufacturing cost per gram * weight)
                              // Get original String value from API - NO PARSING until calculation
                              final price24KString =
                                  goldPricesData?.getSellPriceString('24');
                              // Debug prints disabled for better performance

                              // Parse ONLY when needed for calculation - single point of conversion
                              final weightInGrams =
                                  ManufacturingCosts.parseWeight(bar.weight);
                              final price24K = price24KString != null
                                  ? double.tryParse(price24KString) ?? 0.0
                                  : 0.0;
                              final basePrice = price24K * weightInGrams;

                              // Manufacturing cost is per gram, so multiply by weight
                              final btcManufacturingPerGram =
                                  ManufacturingCosts.getBarManufacturingCost(
                                          bar.weight, "BTC") ??
                                      0;
                              final samManufacturingPerGram =
                                  ManufacturingCosts.getBarManufacturingCost(
                                          bar.weight, "SAM") ??
                                      0;
                              final goldEraManufacturingPerGram =
                                  ManufacturingCosts.getBarManufacturingCost(
                                          bar.weight, "Gold Era") ??
                                      0;

                              final btcManufacturing =
                                  btcManufacturingPerGram * weightInGrams;
                              final samManufacturing =
                                  samManufacturingPerGram * weightInGrams;
                              final goldEraManufacturing =
                                  goldEraManufacturingPerGram * weightInGrams;

                              final btcValue =
                                  (basePrice + btcManufacturing).toInt();
                              final samValue =
                                  (basePrice + samManufacturing).toInt();
                              final goldEraValue =
                                  (basePrice + goldEraManufacturing).toInt();

                              // Debug prints disabled for better performance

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
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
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
                                              HomeUtils.formatNumber(btcValue),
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
                                              HomeUtils.formatNumber(samValue),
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
                                              HomeUtils.formatNumber(
                                                  goldEraValue),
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
        },
      ),
    );
  }

  Widget _buildGoldCoinsTable() {
    return RepaintBoundary(
      child: BlocBuilder<GoldPricesCubit, GoldPricesState>(
        bloc: _goldPricesCubit,
        buildWhen: (previous, current) => previous != current,
        builder: (context, state) {
          GoldPricesData? goldPricesData;
          if (state is GoldPricesSuccess) {
            goldPricesData = state.data;
          }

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
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    // الوزن (Weight) - First column from right
                                    Expanded(
                                      child: Text(
                                        "الوزن",
                                        textAlign: TextAlign.center,
                                        style: AppTextStyles
                                            .dynamiccairoGoogleFont(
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
                                        style: AppTextStyles
                                            .dynamiccairoGoogleFont(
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
                                        style: AppTextStyles
                                            .dynamiccairoGoogleFont(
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
                                        style: AppTextStyles
                                            .dynamiccairoGoogleFont(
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
                            ..._controller.goldCoins
                                .asMap()
                                .entries
                                .map((entry) {
                              final index = entry.key;
                              final coin = entry.value;
                              final isLast =
                                  index == _controller.goldCoins.length - 1;

                              // Calculate values: (21K price * weight) + (manufacturing cost per gram * weight)
                              // Get original String value from API - NO PARSING until calculation
                              final price21KString =
                                  goldPricesData?.getSellPriceString('21');
                              // Debug prints disabled for better performance

                              // Parse ONLY when needed for calculation - single point of conversion
                              final weightInGrams =
                                  ManufacturingCosts.parseCoinWeight(
                                      coin.weight);
                              final price21K = price21KString != null
                                  ? double.tryParse(price21KString) ?? 0.0
                                  : 0.0;
                              final basePrice = price21K * weightInGrams;

                              // Manufacturing cost is per gram, so multiply by weight
                              final btcManufacturingPerGram =
                                  ManufacturingCosts.getCoinManufacturingCost(
                                          coin.weight, "BTC") ??
                                      0;
                              final samManufacturingPerGram =
                                  ManufacturingCosts.getCoinManufacturingCost(
                                          coin.weight, "SAM") ??
                                      0;
                              final goldEraManufacturingPerGram =
                                  ManufacturingCosts.getCoinManufacturingCost(
                                          coin.weight, "Gold Era") ??
                                      0;

                              final btcManufacturing =
                                  btcManufacturingPerGram * weightInGrams;
                              final samManufacturing =
                                  samManufacturingPerGram * weightInGrams;
                              final goldEraManufacturing =
                                  goldEraManufacturingPerGram * weightInGrams;

                              final btcValue =
                                  (basePrice + btcManufacturing).toInt();
                              final samValue =
                                  (basePrice + samManufacturing).toInt();
                              final goldEraValue =
                                  (basePrice + goldEraManufacturing).toInt();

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
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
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
                                              HomeUtils.formatNumber(btcValue),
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
                                              HomeUtils.formatNumber(samValue),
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
                                              HomeUtils.formatNumber(
                                                  goldEraValue),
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
        },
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
    final karats = ["14", "18", "21", "24"];
    return BlocBuilder<GoldPricesCubit, GoldPricesState>(
      bloc: _goldPricesCubit,
      buildWhen: (previous, current) => previous != current,
      builder: (context, state) {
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
                ...karats.map((karat) {
                  final textController = _karatControllers[karat]!;

                  return Padding(
                    padding: EdgeInsets.only(bottom: 14.h),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Text on the right
                        Text(
                          "عيار $karat",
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
                            borderRadius: BorderRadius.circular(5.r),
                            border: Border.all(
                              color: const Color(0xFF332B1B),
                              width: 0.5,
                            ),
                          ),
                          child: Row(
                            children: [
                              // TextField for direct input
                              Expanded(
                                child: TextField(
                                  key: ValueKey('karat_$karat'),
                                  controller: textController,
                                  textAlign: TextAlign.center,
                                  keyboardType: TextInputType.number,
                                  style: AppTextStyles.dynamiccairoGoogleFont(
                                    fontSize: 10.sp,
                                    color: AppColors.whiteColor,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  decoration: InputDecoration(
                                    border: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    focusedBorder: InputBorder.none,
                                    disabledBorder: InputBorder.none,
                                    filled: false,
                                    fillColor: Colors.transparent,
                                    contentPadding: EdgeInsets.zero,
                                    isDense: true,
                                  ),
                                  onChanged: (value) {
                                    // Allow empty string for better UX
                                    if (value.isEmpty) {
                                      _controller.setKaratQuantity(karat, 0);
                                      return;
                                    }

                                    // Accept unlimited numbers
                                    final intValue = int.tryParse(value);
                                    if (intValue != null && intValue >= 0) {
                                      _controller.setKaratQuantity(
                                          karat, intValue);
                                    }
                                  },
                                  onSubmitted: (value) {
                                    // Accept unlimited numbers without clamping
                                    final intValue = int.tryParse(value) ?? 0;
                                    _controller.setKaratQuantity(
                                        karat, intValue);
                                    // Update controller text if needed
                                    if (intValue > 0 &&
                                        textController.text !=
                                            intValue.toString()) {
                                      textController.text = intValue.toString();
                                      textController.selection =
                                          TextSelection.fromPosition(
                                        TextPosition(
                                            offset: textController.text.length),
                                      );
                                    } else if (intValue == 0 &&
                                        textController.text.isNotEmpty) {
                                      textController.text = '';
                                    }
                                  },
                                ),
                              ),

                              // Spinner icon on the left
                              Padding(
                                padding: EdgeInsets.only(left: 6.w),
                                child: InkWell(
                                  onTap: () {
                                    _controller.updateKaratQuantity(karat, 1);
                                    final quantity = _controller
                                            .karatQuantities[karat]?.quantity ??
                                        0;
                                    textController.text =
                                        quantity > 0 ? quantity.toString() : '';
                                    textController.selection =
                                        TextSelection.fromPosition(
                                      TextPosition(
                                          offset: textController.text.length),
                                    );
                                  },
                                  child: SizedBox(
                                    width: 12.w,
                                    height: 15.h,
                                    child: OverflowBox(
                                      maxHeight: 15.h,
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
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
                                              onTap: () {
                                                _controller.updateKaratQuantity(
                                                    karat, -1);
                                                final quantity = _controller
                                                        .karatQuantities[karat]
                                                        ?.quantity ??
                                                    0;
                                                textController.text =
                                                    quantity > 0
                                                        ? quantity.toString()
                                                        : '';
                                                textController.selection =
                                                    TextSelection.fromPosition(
                                                  TextPosition(
                                                      offset: textController
                                                          .text.length),
                                                );
                                              },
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
      },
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
                  "عموله المحل",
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
                    keyboardType: TextInputType.number,
                    style: AppTextStyles.dynamiccairoGoogleFont(
                      fontSize: 10.sp,
                      color: AppColors.whiteColor,
                      fontWeight: FontWeight.w500,
                    ),
                    cursorHeight: 12.sp,
                    cursorColor: AppColors.goldYellow,
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      filled: false,
                      fillColor: Colors.transparent,
                      contentPadding: EdgeInsets.zero,
                      isDense: true,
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
    return RepaintBoundary(
      child: Padding(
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
              child: BlocBuilder<GoldPricesCubit, GoldPricesState>(
                bloc: _goldPricesCubit,
                builder: (context, goldState) {
                  GoldPricesData? goldPricesData;
                  if (goldState is GoldPricesSuccess) {
                    goldPricesData = goldState.data;
                  }

                  final totalValue = goldPricesData != null
                      ? _controller.calculateTotalValue(
                          goldPricesData,
                          _controller.isBuySelected,
                        )
                      : 0;
                  final finalValue = goldPricesData != null
                      ? _controller.calculateFinalValue(
                          goldPricesData,
                          _controller.isBuySelected,
                        )
                      : 0;

                  return Column(
                    children: [
                      // قيمة السبائك
                      _buildSummaryRow("قيمه السبائك", totalValue),
                      SizedBox(height: 10.h),
                      // عمولة المحل
                      _buildSummaryRow(
                          "عموله المحل", _controller.commissionValue),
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
                              "${HomeUtils.formatNumber(finalValue)} ر.س",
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
                  );
                },
              ),
            ),
          ],
        ),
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
