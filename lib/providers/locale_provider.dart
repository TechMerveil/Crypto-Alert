import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:ui' as ui;

class LocaleProvider extends ChangeNotifier {
  Locale? _locale;
  static const String _localeKey = 'locale';
  static const String _useSystemLocaleKey = 'use_system_locale';
  bool _useSystemLocale = true;

  LocaleProvider() {
    _loadSavedLocale();
  }

  Locale get locale => _locale ?? _getSystemLocale();

  bool get useSystemLocale => _useSystemLocale;

  // Obtener la configuración regional del sistema
  Locale _getSystemLocale() {
    final String systemLocale = ui.window.locale.languageCode;
    final supportedLocales = ['en', 'fr', 'es'];

    // Si el idioma del sistema está entre los soportados, usarlo
    if (supportedLocales.contains(systemLocale)) {
      return Locale(systemLocale);
    }

    // De lo contrario, usar el inglés como predeterminado
    return const Locale('en');
  }

  Future<void> _loadSavedLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final useSystem = prefs.getBool(_useSystemLocaleKey);

    if (useSystem != null) {
      _useSystemLocale = useSystem;
    }

    // Si no usamos el idioma del sistema, cargar el guardado
    if (!_useSystemLocale) {
      final savedLocale = prefs.getString(_localeKey);
      if (savedLocale != null) {
        try {
          _locale = Locale(savedLocale);
        } catch (e) {
          debugPrint('Error parsing saved locale: $e');
          _locale = null;
        }
      }
    } else {
      _locale = null; // Usar el del sistema
    }

    notifyListeners();
  }

  Future<void> setLocale(Locale locale) async {
    if (_locale == locale && !_useSystemLocale) return;

    _locale = locale;
    _useSystemLocale = false;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_localeKey, locale.languageCode);
    await prefs.setBool(_useSystemLocaleKey, false);

    debugPrint('Locale changed to: ${locale.languageCode}');
  }

  Future<void> useSystemLocaleSettings() async {
    if (_useSystemLocale) return;

    _useSystemLocale = true;
    _locale = null;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_useSystemLocaleKey, true);

    debugPrint('Using system locale: ${_getSystemLocale().languageCode}');
  }

  String getLanguageName(Locale locale) {
    switch (locale.languageCode) {
      case 'en':
        return 'English';
      case 'fr':
        return 'Français';
      case 'es':
        return 'Español';
      default:
        return locale.languageCode;
    }
  }

  String getLanguageNativeName(Locale locale) {
    return getLanguageName(locale);
  }

  List<Locale> get supportedLocales => const [
    Locale('en'), // English
    Locale('fr'), // French
    Locale('es'), // Spanish
  ];
}
