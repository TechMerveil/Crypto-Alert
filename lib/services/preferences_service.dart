import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_preferences.dart';

class PreferencesService {
  static const String _preferencesKey = 'user_preferences';

  // Lista de monedas disponibles
  final List<String> availableCurrencies = [
    'USD',
    'EUR',
    'GBP',
    'JPY',
    'CAD',
    'AUD',
    'CNY',
    'BTC',
    'ETH',
  ];

  Future<UserPreferences> getPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? prefsJson = prefs.getString(_preferencesKey);

      if (prefsJson == null) {
        return UserPreferences();
      }

      return UserPreferences.fromJson(json.decode(prefsJson));
    } catch (e) {
      // Si hay error al cargar, devolver preferencias por defecto
      return UserPreferences();
    }
  }

  Future<void> savePreferences(UserPreferences preferences) async {
    final prefs = await SharedPreferences.getInstance();
    final String prefsJson = json.encode(preferences.toJson());
    await prefs.setString(_preferencesKey, prefsJson);
  }

  // Métodos de conveniencia para actualizar preferencias específicas

  Future<void> updateCurrency(String currency) async {
    final preferences = await getPreferences();
    await savePreferences(preferences.copyWith(currency: currency));
  }

  Future<void> updateThemeMode(ThemeMode themeMode) async {
    final preferences = await getPreferences();
    await savePreferences(preferences.copyWith(themeMode: themeMode));
  }

  Future<void> updateSortOption(CryptoSortOption sortOption) async {
    final preferences = await getPreferences();
    await savePreferences(preferences.copyWith(sortOption: sortOption));
  }

  Future<void> updatePrimaryColor(int primaryColorValue) async {
    final preferences = await getPreferences();
    await savePreferences(
      preferences.copyWith(primaryColorValue: primaryColorValue),
    );
  }

  Future<void> addFavoriteCrypto(String cryptoId) async {
    final preferences = await getPreferences();
    final updatedFavorites = List<String>.from(preferences.favoriteCryptos);

    if (!updatedFavorites.contains(cryptoId)) {
      updatedFavorites.add(cryptoId);
      await savePreferences(
        preferences.copyWith(favoriteCryptos: updatedFavorites),
      );
    }
  }

  Future<void> removeFavoriteCrypto(String cryptoId) async {
    final preferences = await getPreferences();
    final updatedFavorites = List<String>.from(preferences.favoriteCryptos);

    updatedFavorites.remove(cryptoId);
    await savePreferences(
      preferences.copyWith(favoriteCryptos: updatedFavorites),
    );
  }
}
