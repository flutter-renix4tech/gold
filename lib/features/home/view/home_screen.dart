import 'package:aspire_tech/core/utils/app_colors/app_color.dart';
import 'package:aspire_tech/core/utils/app_images/app_images.dart';
import 'package:aspire_tech/core/utils/app_text_styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Tab selection
  int selectedTab = 1; // 0: Gold Coins, 1: Gold Bars (سبائك), 2: Gold (ذهب)

  // Buy/Sell selection
  bool isBuySelected = false; // false for Sell (as shown in image)

  // Scroll controller for continuous movement
  late ScrollController _scrollController;

  // Location dropdowns
  String selectedGovernorate = "المحافظه";
  String selectedBranch = "الفرع";
  String selectedMainBranch = "الفرع الرئيسي - الرياض";
  bool isGovernorateDropdownOpen = false;
  bool isBranchDropdownOpen = false;
  bool isMainBranchDropdownOpen = false;
  final GlobalKey _governorateDropdownKey = GlobalKey();
  final GlobalKey _branchDropdownKey = GlobalKey();
  final GlobalKey _mainBranchDropdownKey = GlobalKey();

  final List<String> governorates = [
    "المحافظه",
    "الرياض",
    "جدة",
    "الدمام",
  ];

  final List<String> branches = [
    "الفرع",
    "فرع الشمال",
    "فرع الجنوب",
  ];

  final List<String> mainBranches = [
    "الفرع الرئيسي - الرياض",
    "الفرع الرئيسي - جدة",
    "الفرع الرئيسي - الدمام",
  ];

  // Gold bar data from Figma design
  final List<Map<String, dynamic>> goldBars = [
    {"weight": "1g", "goldEra": 6297, "sam": 6257, "btc": 6372},
    {"weight": "2.5g", "goldEra": 15708, "sam": 15635, "btc": 15743},
    {"weight": "5g", "goldEra": 31266, "sam": 31236, "btc": 31361},
    {"weight": "10g", "goldEra": 62522, "sam": 62472, "btc": 62692},
    {"weight": "20g", "goldEra": 125023, "sam": 124863, "btc": 125323},
    {"weight": "31.1g", "goldEra": 194380, "sam": 194162, "btc": 194878},
    {"weight": "50g", "goldEra": 312408, "sam": 312158, "btc": 313208},
    {"weight": "100g", "goldEra": 624716, "sam": 624216, "btc": 626216},
  ];

  // Gold karat data for Gold tab - each karat has its own buy/sell prices
  final Map<String, Map<String, int>> goldKaratsData = {
    "24": {"buy": 543768, "sell": 543768},
    "21": {"buy": 543768, "sell": 543768},
    "18": {"buy": 543768, "sell": 543768},
    "14": {"buy": 543768, "sell": 543768},
  };

  // Price gap and update time
  String priceGap = "2.96";
  String lastUpdate = "١٢:٢٢:٠٧ م";
  int goldPoundPrice = 43789;
  double dollarSaga = 47.38;
  double ouncePrice = 4113.7;

  // Gold coins data for Gold Coins tab - similar structure to gold bars
  final List<Map<String, dynamic>> goldCoins = [
    {"weight": "1g", "goldEra": 6297, "sam": 6257, "btc": 6372},
    {"weight": "2.5g", "goldEra": 15708, "sam": 15635, "btc": 15743},
    {"weight": "5g", "goldEra": 31266, "sam": 31236, "btc": 31361},
    {"weight": "10g", "goldEra": 62522, "sam": 62472, "btc": 62692},
    {"weight": "20g", "goldEra": 125023, "sam": 124863, "btc": 125323},
    {"weight": "31.1g", "goldEra": 194380, "sam": 194162, "btc": 194878},
    {"weight": "50g", "goldEra": 312408, "sam": 312158, "btc": 313208},
    {"weight": "100g", "goldEra": 624716, "sam": 624216, "btc": 626216},
  ];

  // Quantities for gold bars (1g, 2.5g, 5g, 10g)
  final Map<String, int> barQuantities = {
    "1g": 0,
    "2.5g": 0,
    "5g": 0,
    "10g": 0,
  };

  // Commission
  double shopCommission = 0.0;
  late TextEditingController commissionController;

  @override
  void initState() {
    super.initState();
    commissionController = TextEditingController();
    commissionController.addListener(_onCommissionChanged);
    _scrollController = ScrollController();
    _startContinuousScroll();
  }

  @override
  void dispose() {
    commissionController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _startContinuousScroll() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController
            .animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(seconds: 20),
          curve: Curves.linear,
        )
            .then((_) {
          if (mounted) {
            _scrollController.jumpTo(0);
            _startContinuousScroll();
          }
        });
      } else {
        _startContinuousScroll();
      }
    });
  }

  void _onCommissionChanged() {
    final text = commissionController.text;
    if (text.isNotEmpty) {
      final value = double.tryParse(text);
      if (value != null && value >= 0) {
        setState(() {
          shopCommission = value;
        });
      }
    }
  }

  // Calculate total value of bars
  int get totalBarsValue {
    int total = 0;
    barQuantities.forEach((weight, quantity) {
      if (quantity > 0) {
        final bar = goldBars.firstWhere((b) => b["weight"] == weight);
        // Use SAM price as default (middle column)
        total += (bar["sam"] as int) * quantity;
      }
    });
    return total;
  }

  // Get commission value
  int get commissionValue => shopCommission.round();

  // Get final value
  int get finalValue => totalBarsValue - commissionValue;

  void updateBarQuantity(String weight, int delta) {
    setState(() {
      final current = barQuantities[weight] ?? 0;
      barQuantities[weight] = (current + delta).clamp(0, 99999);
    });
  }

  void _showGovernorateDropdown(BuildContext context) {
    setState(() {
      isGovernorateDropdownOpen = true;
    });

    final RenderBox? renderBox = _governorateDropdownKey.currentContext
        ?.findRenderObject() as RenderBox?;
    final size = renderBox?.size ?? Size.zero;
    final offset = renderBox?.localToGlobal(Offset.zero) ?? Offset.zero;

    Navigator.of(context)
        .push(
      PageRouteBuilder(
        opaque: false,
        barrierColor: Colors.black.withOpacity(0.3),
        pageBuilder: (context, animation, secondaryAnimation) {
          return GestureDetector(
            onTap: () {
              Navigator.of(context).pop();
              setState(() {
                isGovernorateDropdownOpen = false;
              });
            },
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
                          children: governorates.map((gov) {
                            final isSelected = gov == selectedGovernorate;
                            return InkWell(
                              onTap: () {
                                Navigator.of(context).pop();
                                setState(() {
                                  selectedGovernorate = gov;
                                  isGovernorateDropdownOpen = false;
                                });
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
                                child: Text(
                                  gov,
                                  style: AppTextStyles.dynamiccairoGoogleFont(
                                    fontSize: 12.sp,
                                    color: AppColors.whiteColor,
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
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
    )
        .then((_) {
      setState(() {
        isGovernorateDropdownOpen = false;
      });
    });
  }

  void _showBranchDropdown(BuildContext context) {
    setState(() {
      isBranchDropdownOpen = true;
    });

    final RenderBox? renderBox =
        _branchDropdownKey.currentContext?.findRenderObject() as RenderBox?;
    final size = renderBox?.size ?? Size.zero;
    final offset = renderBox?.localToGlobal(Offset.zero) ?? Offset.zero;

    Navigator.of(context)
        .push(
      PageRouteBuilder(
        opaque: false,
        barrierColor: Colors.black.withOpacity(0.3),
        pageBuilder: (context, animation, secondaryAnimation) {
          return GestureDetector(
            onTap: () {
              Navigator.of(context).pop();
              setState(() {
                isBranchDropdownOpen = false;
              });
            },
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
                          children: branches.map((branch) {
                            final isSelected = branch == selectedBranch;
                            return InkWell(
                              onTap: () {
                                Navigator.of(context).pop();
                                setState(() {
                                  selectedBranch = branch;
                                  isBranchDropdownOpen = false;
                                });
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
                                child: Text(
                                  branch,
                                  style: AppTextStyles.dynamiccairoGoogleFont(
                                    fontSize: 12.sp,
                                    color: AppColors.whiteColor,
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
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
    )
        .then((_) {
      setState(() {
        isBranchDropdownOpen = false;
      });
    });
  }

  void _showMainBranchDropdown(BuildContext context) {
    setState(() {
      isMainBranchDropdownOpen = true;
    });

    final RenderBox? renderBox =
        _mainBranchDropdownKey.currentContext?.findRenderObject() as RenderBox?;
    final size = renderBox?.size ?? Size.zero;
    final offset = renderBox?.localToGlobal(Offset.zero) ?? Offset.zero;

    Navigator.of(context)
        .push(
      PageRouteBuilder(
        opaque: false,
        barrierColor: Colors.black.withOpacity(0.3),
        pageBuilder: (context, animation, secondaryAnimation) {
          return GestureDetector(
            onTap: () {
              Navigator.of(context).pop();
              setState(() {
                isMainBranchDropdownOpen = false;
              });
            },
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
                          children: mainBranches.map((branch) {
                            final isSelected = branch == selectedMainBranch;
                            return InkWell(
                              onTap: () {
                                Navigator.of(context).pop();
                                setState(() {
                                  selectedMainBranch = branch;
                                  isMainBranchDropdownOpen = false;
                                });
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
                                    Icon(
                                      Icons.store_outlined,
                                      color: AppColors.whiteColor,
                                      size: 16.sp,
                                    ),
                                    SizedBox(width: 8.w),
                                    Expanded(
                                      child: Text(
                                        branch,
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
    )
        .then((_) {
      setState(() {
        isMainBranchDropdownOpen = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: Column(
        children: [
          // Header Section (contains SafeArea)
          _buildHeader(),

          // Navigation Tabs
          _buildNavigationTabs(),

          // Content based on selected tab
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  if (selectedTab == 0 ||
                      selectedTab == 1 ||
                      selectedTab ==
                          2) // Gold tab (0), Gold Bars tab (1), or Gold Coins tab (2)
                    ..._buildGoldBarsContent(),
                  // Add other tabs content here if needed
                ],
              ),
            ),
          ),

          // Footer with company logos
          _buildFooter(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color.fromARGB(255, 241, 199, 116),
            const Color(0xFF998151).withOpacity(0.0), // Transparent at bottom
          ],
          // stops: [0.4, 9.0],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.only(left: 10.w, top: 30.h),
          child: Column(
            children: [
              // Main content row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Right side (in Arabic layout): App icon, name, and date
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            // Vault icon

                            Image.asset(
                              AppImages.OpenlockerIcon,
                              width: 20.w,
                              height: 24.h,
                            ),

                            SizedBox(width: 4.w),
                            // App name
                            Text(
                              "ارض الذهب",
                              style: AppTextStyles.dynamiccairoGoogleFont(
                                fontSize: 10.sp,
                                color: AppColors.whiteColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 4.h),
                        // Date and time
                        Text(
                          "20/06/2017 2:15 PM",
                          style: AppTextStyles.dynamiccairoGoogleFont(
                            fontSize: 7.sp,
                            color: Colors.grey[300],
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(width: 16.w),

                  // Left side (in Arabic layout): Dropdowns
                  Row(
                    children: [
                      // المحافظه dropdown
                      Builder(
                        builder: (context) {
                          return InkWell(
                            key: _governorateDropdownKey,
                            onTap: () {
                              if (isGovernorateDropdownOpen) {
                                Navigator.of(context).pop();
                                setState(() {
                                  isGovernorateDropdownOpen = false;
                                });
                              } else {
                                _showGovernorateDropdown(context);
                              }
                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 10.w,
                                vertical: 6.h,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    selectedGovernorate,
                                    style: AppTextStyles.dynamiccairoGoogleFont(
                                      fontSize: 7.sp,
                                      color: AppColors.whiteColor,
                                    ),
                                  ),
                                  SizedBox(width: 4.w),
                                  Icon(
                                    isGovernorateDropdownOpen
                                        ? Icons.keyboard_arrow_up
                                        : Icons.keyboard_arrow_down,
                                    color: AppColors.whiteColor,
                                    size: 18.sp,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),

                      SizedBox(height: 8.h),

                      // الفرع dropdown
                      Builder(
                        builder: (context) {
                          return InkWell(
                            key: _branchDropdownKey,
                            onTap: () {
                              if (isBranchDropdownOpen) {
                                Navigator.of(context).pop();
                                setState(() {
                                  isBranchDropdownOpen = false;
                                });
                              } else {
                                _showBranchDropdown(context);
                              }
                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 10.w,
                                vertical: 6.h,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    selectedBranch,
                                    style: AppTextStyles.dynamiccairoGoogleFont(
                                      fontSize: 7.sp,
                                      color: AppColors.whiteColor,
                                    ),
                                  ),
                                  SizedBox(width: 4.w),
                                  Icon(
                                    isBranchDropdownOpen
                                        ? Icons.keyboard_arrow_up
                                        : Icons.keyboard_arrow_down,
                                    color: AppColors.whiteColor,
                                    size: 18.sp,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),

                      SizedBox(height: 8.h),

                      // الفرع الرئيسي - الرياض dropdown with shop icon
                      Builder(
                        builder: (context) {
                          return InkWell(
                            key: _mainBranchDropdownKey,
                            onTap: () {
                              if (isMainBranchDropdownOpen) {
                                Navigator.of(context).pop();
                                setState(() {
                                  isMainBranchDropdownOpen = false;
                                });
                              } else {
                                _showMainBranchDropdown(context);
                              }
                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 10.w,
                                vertical: 6.h,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // Shop icon
                                  Icon(
                                    Icons.store_outlined,
                                    color: AppColors.whiteColor,
                                    size: 16.sp,
                                  ),
                                  SizedBox(width: 6.w),
                                  Text(
                                    selectedMainBranch,
                                    style: AppTextStyles.dynamiccairoGoogleFont(
                                      fontSize: 7.sp,
                                      color: AppColors.whiteColor,
                                    ),
                                  ),
                                  SizedBox(width: 4.w),
                                  Icon(
                                    isMainBranchDropdownOpen
                                        ? Icons.keyboard_arrow_up
                                        : Icons.keyboard_arrow_down,
                                    color: AppColors.whiteColor,
                                    size: 18.sp,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavigationTabs() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(
            color: AppColors.goldYellow,
            width: 1,
          ),
          // gradient: LinearGradient(
          //   begin: Alignment.topRight,
          //   end: Alignment.bottomRight,
          //   colors: [
          //     const Color(0xFFE4B75E), // Lighter golden at top
          //     const Color(0xFF998151), // Darker golden at bottom
          //   ],
          // ),
          borderRadius: BorderRadius.circular(50.r),
        ),
        padding: EdgeInsets.all(1.w), // Border width
        child: Container(
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(50.r),
          ),
          child: Row(
            children: [
              _buildTab("ذهب", 0),
              _buildTab("سبائك", 1),
              _buildTab("العملات الذهبية", 2),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTab(String title, int index) {
    final isSelected = selectedTab == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => selectedTab = index),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 8.h),
          decoration: BoxDecoration(
            border: Border.all(
              color: isSelected ? AppColors.goldYellow : Colors.transparent,
              width: 1,
            ),
            gradient: isSelected
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      const Color(0xFFE4B75E),
                      const Color.fromARGB(
                          255, 82, 63, 26), // Darker golden at bottom
                    ],
                  )
                : null,
            color: isSelected ? null : Colors.transparent,
            borderRadius: BorderRadius.circular(50.r),
          ),
          child: Center(
            child: Text(
              title,
              style: AppTextStyles.dynamiccairoGoogleFont(
                fontSize: 10.sp,
                color: AppColors.whiteColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildGoldBarsContent() {
    return [
      // Gold bars price table
      if (selectedTab == 0) // Gold tab
        _buildGoldTable()
      else if (selectedTab == 1) // Gold Coins tab
        _buildGoldCoinsTable()
      else // Gold Bars tab
        _buildGoldBarsTable(),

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
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row: Price gap and Karat 24
          Row(
            children: [
              // Price gap card

              Expanded(
                flex: 4,
                child: _buildKarat24Card(),
              ),
              SizedBox(width: 12.w),

              Expanded(
                flex: 3,
                child: _buildPriceGapCard(),
              ),
              // Karat 24 card
            ],
          ),
          SizedBox(height: 12.h),
          // Middle row: Karats 14, 18, 21
          Row(
            children: [
              Expanded(
                child: _buildKaratCard("14"),
              ),
              SizedBox(width: 6.w),
              Expanded(
                child: _buildKaratCard("18"),
              ),
              SizedBox(width: 6.w),
              Expanded(
                child: _buildKaratCard("21"),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          // Bottom row: Gold pound price and Dollar/Ounce
          Row(
            children: [
              Expanded(
                flex: 4,
                child: _buildDollarOunceCard(),
              ),
              SizedBox(width: 8.w),
              Expanded(
                flex: 3,
                child: _buildGoldPoundCard(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPriceGapCard() {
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
                // mainAxisSize: MainAxisSize.,
                children: [
                  Icon(
                    Icons.trending_down,
                    color: const Color(0xFFF75A65),
                    size: 12.54.sp,
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    "$priceGap -",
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

  Widget _buildKarat24Card() {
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
              Icon(
                Icons.refresh,
                color: AppColors.goldYellow,
                size: 16.5.sp,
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
                    // decoration: BoxDecoration(
                    //   color: const Color(0xFF7F8846),
                    //   borderRadius: BorderRadius.circular(4.r),
                    // ),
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
                    "${_formatNumber(goldKaratsData["24"]!["sell"]!)} جنيه",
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
                    // decoration: BoxDecoration(
                    //   color: const Color(0xFFF75A65),
                    //   borderRadius: BorderRadius.circular(4.r),
                    // ),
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
                    "${_formatNumber(goldKaratsData["24"]!["buy"]!)} جنيه",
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

  Widget _buildKaratCard(String karat) {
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
                "${_formatNumber(goldKaratsData[karat]!["sell"]!)} جنيه",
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
                "${_formatNumber(goldKaratsData[karat]!["buy"]!)} جنيه",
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

  Widget _buildGoldPoundCard() {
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
              // fontWeight: FontWeight.w400,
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
            "$goldPoundPrice جنيه",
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

  Widget _buildDollarOunceCard() {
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
                "$dollarSaga جنيه",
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
                "$ouncePrice جنيه",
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
                      ...goldBars.map((bar) {
                        final isLast =
                            goldBars.indexOf(bar) == goldBars.length - 1;
                        return IntrinsicHeight(
                          child: Container(
                            padding: EdgeInsets.symmetric(
                                vertical: 8.h, horizontal: 8.w),
                            decoration: BoxDecoration(
                              border: isLast
                                  ? null
                                  : Border(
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
                                    bar["weight"],
                                    textAlign: TextAlign.center,
                                    style: AppTextStyles.dynamiccairoGoogleFont(
                                      fontSize: 8.sp,
                                      color: AppColors.whiteColor,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                // BTC - Second column
                                Expanded(
                                  child: Text(
                                    _formatNumber(bar["btc"]),
                                    textAlign: TextAlign.center,
                                    style: AppTextStyles.dynamiccairoGoogleFont(
                                      fontSize: 8.sp,
                                      color: AppColors.whiteColor,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                // SAM - Third column
                                Expanded(
                                  child: Text(
                                    _formatNumber(bar["sam"]),
                                    textAlign: TextAlign.center,
                                    style: AppTextStyles.dynamiccairoGoogleFont(
                                      fontSize: 8.sp,
                                      color: AppColors.whiteColor,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                // Gold Era - Fourth column (leftmost)
                                Expanded(
                                  child: Text(
                                    _formatNumber(bar["goldEra"]),
                                    textAlign: TextAlign.center,
                                    style: AppTextStyles.dynamiccairoGoogleFont(
                                      fontSize: 8.sp,
                                      color: AppColors.whiteColor,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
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
                      ...goldBars.map((bar) {
                        final isLast =
                            goldBars.indexOf(bar) == goldBars.length - 1;
                        return IntrinsicHeight(
                          child: Container(
                            padding: EdgeInsets.symmetric(
                                vertical: 8.h, horizontal: 8.w),
                            decoration: BoxDecoration(
                              border: isLast
                                  ? null
                                  : Border(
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
                                    bar["weight"],
                                    textAlign: TextAlign.center,
                                    style: AppTextStyles.dynamiccairoGoogleFont(
                                      fontSize: 8.sp,
                                      color: AppColors.whiteColor,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                // BTC - Second column
                                Expanded(
                                  child: Text(
                                    _formatNumber(bar["btc"]),
                                    textAlign: TextAlign.center,
                                    style: AppTextStyles.dynamiccairoGoogleFont(
                                      fontSize: 8.sp,
                                      color: AppColors.whiteColor,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                // SAM - Third column
                                Expanded(
                                  child: Text(
                                    _formatNumber(bar["sam"]),
                                    textAlign: TextAlign.center,
                                    style: AppTextStyles.dynamiccairoGoogleFont(
                                      fontSize: 8.sp,
                                      color: AppColors.whiteColor,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                // Gold Era - Fourth column (leftmost)
                                Expanded(
                                  child: Text(
                                    _formatNumber(bar["goldEra"]),
                                    textAlign: TextAlign.center,
                                    style: AppTextStyles.dynamiccairoGoogleFont(
                                      fontSize: 8.sp,
                                      color: AppColors.whiteColor,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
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
              onTap: () => setState(() => isBuySelected = false),
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 10.h),
                decoration: BoxDecoration(
                  gradient: isBuySelected
                      ? null
                      : LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            const Color(0xFF998151),
                            const Color(0xFF332B1B),
                          ],
                        ),
                  color: isBuySelected ? Colors.transparent : null,
                  borderRadius: BorderRadius.circular(10.r),
                  border: isBuySelected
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
              onTap: () => setState(() => isBuySelected = true),
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 10.h),
                decoration: BoxDecoration(
                  gradient: isBuySelected
                      ? LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            const Color(0xFF998151),
                            const Color(0xFF332B1B),
                          ],
                        )
                      : null,
                  color: isBuySelected ? null : Colors.transparent,
                  borderRadius: BorderRadius.circular(10.r),
                  border: isBuySelected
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
                              "${barQuantities[weight] ?? 0}",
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
                              onTap: () => updateBarQuantity(weight, 1),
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
                                          onTap: () =>
                                              updateBarQuantity(weight, -1),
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
                    controller: commissionController,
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
                _buildSummaryRow("قيمه السبائك", totalBarsValue),
                SizedBox(height: 10.h),
                // عمولة المحل
                _buildSummaryRow("عموله المحل", commissionValue),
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
                        "${_formatNumber(finalValue)} ر.س",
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
            "${_formatNumber(value)} ر.س",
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

  Widget _buildFooter() {
    // Duplicate items for seamless loop
    final items = List.generate(8, (index) => index % 4);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFFE4B75E),
            const Color.fromARGB(255, 79, 62, 28),
          ],
        ),
        // border: Border(
        //   top: BorderSide(
        //     color: const Color(0xFF847048),
        //     width: 10.h,
        //   ),
        // ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(8.r),
          bottomRight: Radius.circular(8.r),
        ),
      ),
      padding: EdgeInsets.only(top: 4.h, bottom: 16.h),
      height: 70.h,
      child: ListView.builder(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(), // Disable manual scroll
        itemCount: items.length,
        itemBuilder: (context, index) {
          return Container(
            width: 60.w,
            margin: EdgeInsets.symmetric(horizontal: 9.w),
            child: ClipOval(
              child: Image.asset(
                'assets/images/company.png',
                fit: BoxFit.cover,
                width: 60.w,
                height: 50.w,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 60.w,
                    height: 40.w,
                    decoration: BoxDecoration(
                      color: AppColors.goldYellow.withOpacity(0.3),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.business,
                      color: AppColors.goldYellow,
                      size: 30.sp,
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }

  String _formatNumber(int number) {
    return number.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );
  }
}
