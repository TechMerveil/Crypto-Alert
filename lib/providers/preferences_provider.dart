import 'package:flutter/material.dart' hide ThemeMode;
import 'package:flutter/foundation.dart';
import '../models/user_preferences.dart';
import '../services/preferences_service.dart';

class PreferencesProvider with ChangeNotifier {
  final PreferencesService _preferencesService = PreferencesService();

  UserPreferences _preferences = UserPreferences();
  bool _isLoading = false;
  String _error = '';

  UserPreferences get preferences => _preferences;
  String get currency => _preferences.currency;
  ThemeMode get themeMode => _preferences.themeMode;
  CryptoSortOption get sortOption => _preferences.sortOption;
  List<String> get favoriteCryptos => _preferences.favoriteCryptos;
  int get primaryColorValue => _preferences.primaryColorValue;
  bool get lowPowerMode => _preferences.lowPowerMode;
  bool get isLoading => _isLoading;
  String get error => _error;

  // Lista de monedas disponibles
  List<String> get availableCurrencies =>
      _preferencesService.availableCurrencies;

  PreferencesProvider() {
    loadPreferences();
  }

  Future<void> loadPreferences() async {
    _isLoading = true;
    _error = '';
    notifyListeners();

    try {
      _preferences = await _preferencesService.getPreferences();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateCurrency(String currency) async {
    try {
      _preferences = _preferences.copyWith(currency: currency);
      await _preferencesService.savePreferences(_preferences);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> updateThemeMode(ThemeMode themeMode) async {
    try {
      _preferences = _preferences.copyWith(themeMode: themeMode);
      await _preferencesService.savePreferences(_preferences);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> updateSortOption(CryptoSortOption sortOption) async {
    try {
      _preferences = _preferences.copyWith(sortOption: sortOption);
      await _preferencesService.savePreferences(_preferences);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> updatePrimaryColor(int colorValue) async {
    try {
      _preferences = _preferences.copyWith(primaryColorValue: colorValue);
      await _preferencesService.savePreferences(_preferences);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> toggleFavoriteCrypto(String cryptoId) async {
    try {
      final List<String> updatedFavorites = List.from(
        _preferences.favoriteCryptos,
      );

      if (updatedFavorites.contains(cryptoId)) {
        updatedFavorites.remove(cryptoId);
      } else {
        updatedFavorites.add(cryptoId);
      }

      _preferences = _preferences.copyWith(favoriteCryptos: updatedFavorites);
      await _preferencesService.savePreferences(_preferences);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> toggleLowPowerMode(bool enabled) async {
    try {
      _preferences = _preferences.copyWith(lowPowerMode: enabled);
      await _preferencesService.savePreferences(_preferences);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }
}
