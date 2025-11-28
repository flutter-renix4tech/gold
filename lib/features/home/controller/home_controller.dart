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

  // Bar quantities
  final Map<String, BarQuantity> _barQuantities = {
    "1g": BarQuantity(weight: "1g"),
    "2.5g": BarQuantity(weight: "2.5g"),
    "5g": BarQuantity(weight: "5g"),
    "10g": BarQuantity(weight: "10g"),
  };

  Map<String, BarQuantity> get barQuantities => Map.unmodifiable(_barQuantities);

  void updateBarQuantity(String weight, int delta) {
    _barQuantities[weight]?.updateQuantity(delta);
    notifyListeners();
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
  List<GoldBar> get goldBars => HomeData.goldBars
      .map((map) => GoldBar.fromMap(map))
      .toList();

  List<GoldCoin> get goldCoins => HomeData.goldCoins
      .map((map) => GoldCoin.fromMap(map))
      .toList();

  Map<String, GoldKarat> get goldKaratsData {
    return HomeData.goldKaratsData.map(
      (key, value) => MapEntry(key, GoldKarat.fromMap(key, value)),
    );
  }

  // Calculations
  int get totalBarsValue {
    int total = 0;
    _barQuantities.forEach((weight, barQuantity) {
      if (barQuantity.quantity > 0) {
        final bar = goldBars.firstWhere((b) => b.weight == weight);
        // Use SAM price as default (middle column)
        total += bar.sam * barQuantity.quantity;
      }
    });
    return total;
  }

  int get commissionValue => _shopCommission.round();

  int get finalValue => totalBarsValue - commissionValue;
}

