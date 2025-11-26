/// Home screen data models and constants
class HomeData {
  // Gold bar data from Figma design
  static final List<Map<String, dynamic>> goldBars = [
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
  static final Map<String, Map<String, int>> goldKaratsData = {
    "24": {"buy": 543768, "sell": 543768},
    "21": {"buy": 543768, "sell": 543768},
    "18": {"buy": 543768, "sell": 543768},
    "14": {"buy": 543768, "sell": 543768},
  };

  // Gold coins data for Gold Coins tab
  static final List<Map<String, dynamic>> goldCoins = [
    {"weight": "ربع جنيه", "goldEra": 1106, "sam": 11047, "btc": 1110},
    {"weight": "نصف جنيه", "goldEra": 22120, "sam": 22082, "btc": 22200},
    {"weight": "جنيه ذهب", "goldEra": 44200, "sam": 44147, "btc": 44360},
    {"weight": "5 جنيه", "goldEra": 221280, "sam": 221280, "btc": 221280},
    {"weight": "10 جنيه", "goldEra": 221280, "sam": 221280, "btc": 442400},
  ];

  // Location dropdowns data
  static final List<String> governorates = [
    "المحافظه",
    "الرياض",
    "جدة",
    "الدمام",
  ];

  static final List<String> branches = [
    "الفرع",
    "فرع الشمال",
    "فرع الجنوب",
  ];

  static final List<String> mainBranches = [
    "الفرع الرئيسي - الرياض",
    "الفرع الرئيسي - جدة",
    "الفرع الرئيسي - الدمام",
  ];
}

/// Home screen default values
class HomeDefaults {
  // Price gap and update time
  static const String priceGap = "2.96";
  static const String lastUpdate = "١٢:٢٢:٠٧ م";
  static const int goldPoundPrice = 43789;
  static const double dollarSaga = 47.38;
  static const double ouncePrice = 4113.7;

  // Tab selection
  static const int defaultSelectedTab = 1; // 0: Gold (ذهب), 1: Gold Bars (سبائك), 2: Gold Coins (العملات الذهبية)

  // Buy/Sell selection
  static const bool defaultIsBuySelected = false; // false for Sell

  // Location dropdowns
  static const String defaultGovernorate = "المحافظه";
  static const String defaultBranch = "الفرع";
  static const String defaultMainBranch = "الفرع الرئيسي - الرياض";
}



