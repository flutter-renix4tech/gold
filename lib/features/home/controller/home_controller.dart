import 'package:aspire_tech/features/home/model/bar_quantity.dart';
import 'package:aspire_tech/features/home/model/branch.dart';
import 'package:aspire_tech/features/home/model/gold_bar.dart';
import 'package:aspire_tech/features/home/model/gold_coin.dart';
import 'package:aspire_tech/features/home/model/gold_karat.dart';
import 'package:aspire_tech/features/home/model/home_data.dart';
import 'package:aspire_tech/features/home/model/location_data.dart';
import 'package:aspire_tech/features/home/model/province.dart';
import 'package:flutter/material.dart';

/// Controller for managing home screen state and business logic
class HomeController extends ChangeNotifier {
  // Tab selection
  int _selectedTab = HomeDefaults.defaultSelectedTab;
  int get selectedTab => _selectedTab;
  void setSelectedTab(int tab) {
    if (_selectedTab != tab) {
      _selectedTab = tab;
      notifyListeners();
    }
  }

  // Buy/Sell selection
  bool _isBuySelected = HomeDefaults.defaultIsBuySelected;
  bool get isBuySelected => _isBuySelected;
  void toggleBuySell() {
    _isBuySelected = !_isBuySelected;
    notifyListeners();
  }

  // Location data
  LocationData _locationData = LocationData.defaultLocation();
  LocationData get locationData => _locationData;

  void updateProvince(Province? province) {
    _locationData = _locationData.copyWith(province: province);
    // Reset branch when province changes
    if (province != _locationData.province) {
      _locationData = _locationData.copyWith(branch: null);
    }
    notifyListeners();
  }

  void updateBranch(Branch? branch) {
    _locationData = _locationData.copyWith(branch: branch);
    notifyListeners();
  }

  void updateMainBranch(Branch? mainBranch) {
    _locationData = _locationData.copyWith(mainBranch: mainBranch);
    notifyListeners();
  }

  // Dropdown states
  bool _isGovernorateDropdownOpen = false;
  bool _isBranchDropdownOpen = false;
  bool _isMainBranchDropdownOpen = false;

  bool get isGovernorateDropdownOpen => _isGovernorateDropdownOpen;
  bool get isBranchDropdownOpen => _isBranchDropdownOpen;
  bool get isMainBranchDropdownOpen => _isMainBranchDropdownOpen;

  void setGovernorateDropdownOpen(bool value) {
    _isGovernorateDropdownOpen = value;
    notifyListeners();
  }

  void setBranchDropdownOpen(bool value) {
    _isBranchDropdownOpen = value;
    notifyListeners();
  }

  void setMainBranchDropdownOpen(bool value) {
    _isMainBranchDropdownOpen = value;
    notifyListeners();
  }

  // Karat quantities
  final Map<String, BarQuantity> _karatQuantities = {
    "14": BarQuantity(karat: "14"),
    "18": BarQuantity(karat: "18"),
    "21": BarQuantity(karat: "21"),
    "24": BarQuantity(karat: "24"),
  };

  Map<String, BarQuantity> get karatQuantities =>
      Map.unmodifiable(_karatQuantities);

  void updateKaratQuantity(String karat, int delta) {
    _karatQuantities[karat]?.updateQuantity(delta);
    notifyListeners();
  }

  void setKaratQuantity(String karat, int quantity) {
    _karatQuantities[karat]?.setQuantity(quantity);
    notifyListeners();
  }

  // Keep old method for backward compatibility (will be removed later)
  @Deprecated('Use karatQuantities instead')
  Map<String, BarQuantity> get barQuantities => _karatQuantities;

  @Deprecated('Use updateKaratQuantity instead')
  void updateBarQuantity(String karat, int delta) {
    updateKaratQuantity(karat, delta);
  }

  // Commission
  double _shopCommission = 0.0;
  double get shopCommission => _shopCommission;
  void setCommission(double commission) {
    if (_shopCommission != commission) {
      _shopCommission = commission;
      notifyListeners();
    }
  }

  // Price data
  String priceGap = HomeDefaults.priceGap;
  String lastUpdate = HomeDefaults.lastUpdate;
  int goldPoundPrice = HomeDefaults.goldPoundPrice;
  double dollarSaga = HomeDefaults.dollarSaga;
  double ouncePrice = HomeDefaults.ouncePrice;

  // Data getters
  List<GoldBar> get goldBars =>
      HomeData.goldBars.map((map) => GoldBar.fromMap(map)).toList();

  List<GoldCoin> get goldCoins =>
      HomeData.goldCoins.map((map) => GoldCoin.fromMap(map)).toList();

  Map<String, GoldKarat> get goldKaratsData {
    return HomeData.goldKaratsData.map(
      (key, value) => MapEntry(key, GoldKarat.fromMap(key, value)),
    );
  }

  // Calculations
  // Note: These calculations now require GoldPricesData from the cubit
  // They will be calculated in the UI where we have access to the cubit state

  int get commissionValue => _shopCommission.round();

  // Helper method to calculate total value (called from UI with GoldPricesData)
  int calculateTotalValue(
    dynamic goldPricesData,
    bool isBuy,
  ) {
    if (goldPricesData == null) {
      debugPrint('═══════════════════════════════════════════════════════');
      debugPrint('⚠️  calculateTotalValue: goldPricesData is null');
      debugPrint('═══════════════════════════════════════════════════════');
      return 0;
    }

    debugPrint('═══════════════════════════════════════════════════════');
    debugPrint('💰 حساب القيمة الإجمالية');
    debugPrint('   نوع العملية: ${isBuy ? "شراء" : "بيع"}');
    debugPrint('───────────────────────────────────────────────────────');

    int total = 0;
    _karatQuantities.forEach((karat, karatQuantity) {
      if (karatQuantity.quantity > 0) {
        final quantity = karatQuantity.quantity;

        debugPrint('📊 عيار $karat:');
        debugPrint('   الكمية: $quantity جرام');

        if (isBuy) {
          // الشراء: ((سعر البيع - buy_sell_difference) × الكمية)
          final sellPrice = goldPricesData.getSellPrice(karat) ?? 0.0;
          final buySellDifference = goldPricesData.getBuySellDifference(karat);
          final buyPrice = sellPrice - buySellDifference;
          final itemTotal = ((buyPrice * quantity).round() as int);
          total += itemTotal;

          debugPrint('   سعر البيع للجرام: $sellPrice');
          debugPrint('   فرق البيع/الشراء: $buySellDifference');
          debugPrint('   سعر الشراء للجرام: $buyPrice (بيع - فرق)');
          debugPrint('   قيمة العيار: $itemTotal (سعر الشراء × الكمية)');
        } else {
          // البيع: (سعر البيع × الكمية)
          final sellPrice = goldPricesData.getSellPrice(karat) ?? 0.0;
          final itemTotal = ((sellPrice * quantity).round() as int);
          total += itemTotal;

          debugPrint('   سعر البيع للجرام: $sellPrice');
          debugPrint('   قيمة العيار: $itemTotal (سعر البيع × الكمية)');
        }
        debugPrint('');
      }
    });

    debugPrint('───────────────────────────────────────────────────────');
    debugPrint('✅ القيمة الإجمالية: $total');
    debugPrint('═══════════════════════════════════════════════════════');

    return total;
  }

  // Helper method to calculate final value (called from UI with GoldPricesData)
  int calculateFinalValue(
    dynamic goldPricesData,
    bool isBuy,
  ) {
    debugPrint('═══════════════════════════════════════════════════════');
    debugPrint('💎 حساب القيمة النهائية');
    debugPrint('   نوع العملية: ${isBuy ? "شراء" : "بيع"}');
    debugPrint('═══════════════════════════════════════════════════════');

    final total = calculateTotalValue(goldPricesData, isBuy);
    int finalValue;

    if (isBuy) {
      // الشراء: إضافة العمولة (المصنعية) للقيمة الكلية
      final commission = commissionValue;
      finalValue = total + commission;

      debugPrint('───────────────────────────────────────────────────────');
      debugPrint('📋 ملخص الحساب:');
      debugPrint('   القيمة الإجمالية: $total');
      debugPrint('   عمولة المصنعية: $commission');
      debugPrint('   القيمة النهائية: $finalValue (إجمالي + عمولة)');
    } else {
      // البيع: العمولة نسبة مئوية ويتم طرحها من القيمة الكلية
      final commissionPercent = _shopCommission; // النسبة المئوية
      final commissionAmount = (total * commissionPercent / 100).round();
      finalValue = total - commissionAmount;

      debugPrint('───────────────────────────────────────────────────────');
      debugPrint('📋 ملخص الحساب:');
      debugPrint('   القيمة الإجمالية: $total');
      debugPrint('   عمولة المحل: $commissionPercent%');
      debugPrint('   قيمة العمولة: $commissionAmount');
      debugPrint('   القيمة النهائية: $finalValue (إجمالي - عمولة)');
    }

    debugPrint('═══════════════════════════════════════════════════════');
    debugPrint('');

    return finalValue;
  }

  // Helper method to get calculated commission value based on buy/sell mode
  int getCalculatedCommissionValue(int totalValue, bool isBuy) {
    if (isBuy) {
      // الشراء: العمولة قيمة ثابتة (المصنعية)
      return commissionValue;
    } else {
      // البيع: العمولة نسبة مئوية
      final commissionAmount = (totalValue * _shopCommission / 100).round();
      return commissionAmount;
    }
  }

  // Keep old methods for backward compatibility (will be removed later)
  @Deprecated('Use calculateTotalValue instead')
  int get totalBarsValue => 0;

  @Deprecated('Use calculateFinalValue instead')
  int get finalValue => 0;
}
