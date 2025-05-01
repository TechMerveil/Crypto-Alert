class UserPreferences {
  final String currency;
  final ThemeMode themeMode;
  final CryptoSortOption sortOption;
  final List<String> favoriteCryptos;
  final int primaryColorValue;
  final bool lowPowerMode;

  UserPreferences({
    this.currency = 'USD',
    this.themeMode = ThemeMode.system,
    this.sortOption = CryptoSortOption.marketCap,
    this.favoriteCryptos = const [],
    this.primaryColorValue = 0xFF2196F3, // Azul por defecto (Colors.blue)
    this.lowPowerMode = false,
  });

  UserPreferences copyWith({
    String? currency,
    ThemeMode? themeMode,
    CryptoSortOption? sortOption,
    List<String>? favoriteCryptos,
    int? primaryColorValue,
    bool? lowPowerMode,
  }) {
    return UserPreferences(
      currency: currency ?? this.currency,
      themeMode: themeMode ?? this.themeMode,
      sortOption: sortOption ?? this.sortOption,
      favoriteCryptos: favoriteCryptos ?? this.favoriteCryptos,
      primaryColorValue: primaryColorValue ?? this.primaryColorValue,
      lowPowerMode: lowPowerMode ?? this.lowPowerMode,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'currency': currency,
      'themeMode': themeMode.index,
      'sortOption': sortOption.index,
      'favoriteCryptos': favoriteCryptos,
      'primaryColorValue': primaryColorValue,
      'lowPowerMode': lowPowerMode,
    };
  }

  factory UserPreferences.fromJson(Map<String, dynamic> json) {
    return UserPreferences(
      currency: json['currency'] ?? 'USD',
      themeMode: ThemeMode.values[json['themeMode'] ?? 0],
      sortOption: CryptoSortOption.values[json['sortOption'] ?? 0],
      favoriteCryptos: List<String>.from(json['favoriteCryptos'] ?? []),
      primaryColorValue: json['primaryColorValue'] ?? 0xFF2196F3,
      lowPowerMode: json['lowPowerMode'] ?? false,
    );
  }
}

enum ThemeMode { system, light, dark }

enum CryptoSortOption {
  marketCap,
  priceHighToLow,
  priceLowToHigh,
  name,
  change24h,
}
