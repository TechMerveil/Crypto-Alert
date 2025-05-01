import 'package:flutter/material.dart' hide ThemeMode;
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../providers/preferences_provider.dart';
import '../../providers/locale_provider.dart';
import '../../models/user_preferences.dart';
import '../../screens/feedback_screen.dart';
import 'currency_settings.dart';
import 'theme_settings.dart';
import 'sort_settings.dart';
import 'color_settings.dart';
import 'notification_settings.dart';
import 'performance_settings_screen.dart';
import 'security_settings_screen.dart';
import 'language_settings.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(localizations.settingsTitle)),
      body: Consumer<PreferencesProvider>(
        builder: (context, preferencesProvider, _) {
          if (preferencesProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return ListView(
            children: [
              // Sección de moneda
              ListTile(
                leading: const Icon(Icons.monetization_on),
                title: Text(localizations.currencyTitle),
                subtitle: Text("Current: ${preferencesProvider.currency}"),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const CurrencySettings(),
                    ),
                  );
                },
              ),
              const Divider(),

              // Sección de tema
              ListTile(
                leading: const Icon(Icons.brightness_6),
                title: Text(localizations.themeTitle),
                subtitle: Text(
                  _getThemeModeText(
                    preferencesProvider.themeMode,
                    localizations,
                  ),
                ),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ThemeSettings(),
                    ),
                  );
                },
              ),
              const Divider(),

              // Sección de idioma
              ListTile(
                leading: const Icon(Icons.language),
                title: Text(localizations.languageTitle),
                subtitle: _getLanguageSubtitle(),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const LanguageSettings(),
                    ),
                  );
                },
              ),
              const Divider(),

              // Sección de color principal
              ListTile(
                leading: const Icon(Icons.color_lens),
                title: Text(localizations.primaryColorTitle),
                subtitle: Row(
                  children: [
                    Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: Color(preferencesProvider.primaryColorValue),
                        shape: BoxShape.circle,
                      ),
                      margin: const EdgeInsets.only(right: 8),
                    ),
                    Text(
                      _getColorName(
                        preferencesProvider.primaryColorValue,
                        localizations,
                      ),
                    ),
                  ],
                ),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ColorSettings(),
                    ),
                  );
                },
              ),
              const Divider(),

              // Sección de rendimiento y optimización
              ListTile(
                leading: const Icon(Icons.speed),
                title: Text(localizations.performanceTitle),
                subtitle: Text(localizations.performanceSubtitle),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const PerformanceSettingsScreen(),
                    ),
                  );
                },
              ),
              const Divider(),

              // Sección de seguridad y privacidad
              ListTile(
                leading: const Icon(Icons.security),
                title: Text(localizations.securityTitle),
                subtitle: Text(localizations.securitySubtitle),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SecuritySettingsScreen(),
                    ),
                  );
                },
              ),
              const Divider(),

              // Sección de notificaciones
              ListTile(
                leading: const Icon(Icons.notifications),
                title: Text(localizations.notificationsTitle),
                subtitle: Text(localizations.notificationsSubtitle),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const NotificationSettings(),
                    ),
                  );
                },
              ),
              const Divider(),

              // Sección de ordenación
              ListTile(
                leading: const Icon(Icons.sort),
                title: Text(localizations.sortingTitle),
                subtitle: Text(
                  "Current: ${_getSortOptionName(preferencesProvider.sortOption, localizations)}",
                ),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SortSettings(),
                    ),
                  );
                },
              ),
              const Divider(),

              // Sección de feedback
              ListTile(
                leading: const Icon(Icons.feedback),
                title: Text(localizations.feedbackTitle),
                subtitle: Text(localizations.feedbackSubtitle),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const FeedbackScreen(),
                    ),
                  );
                },
              ),
              const Divider(),

              // Información de la aplicación
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      localizations.aboutTitle,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(localizations.appVersion),
                    Text(AppLocalizations.of(context)!.appDescription),
                    const SizedBox(height: 16),
                    Text(localizations.copyright),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  String _getThemeModeText(
    ThemeMode themeMode,
    AppLocalizations localizations,
  ) {
    switch (themeMode) {
      case ThemeMode.system:
        return localizations.systemTheme;
      case ThemeMode.light:
        return localizations.lightTheme;
      case ThemeMode.dark:
        return localizations.darkTheme;
      default:
        return localizations.systemTheme;
    }
  }

  String _getSortOptionName(
    CryptoSortOption option,
    AppLocalizations localizations,
  ) {
    switch (option) {
      case CryptoSortOption.marketCap:
        return localizations.sortByMarketCap;
      case CryptoSortOption.priceHighToLow:
        return localizations.sortByPriceHighToLow;
      case CryptoSortOption.priceLowToHigh:
        return localizations.sortByPriceLowToHigh;
      case CryptoSortOption.name:
        return localizations.sortByName;
      case CryptoSortOption.change24h:
        return localizations.sortByChange24h;
    }
  }

  String _getColorName(int colorValue, AppLocalizations localizations) {
    switch (colorValue) {
      case 0xFF2196F3:
        return localizations.colorBlue;
      case 0xFFF44336:
        return localizations.colorRed;
      case 0xFF4CAF50:
        return localizations.colorGreen;
      case 0xFFFF9800:
        return localizations.colorOrange;
      case 0xFF9C27B0:
        return localizations.colorPurple;
      case 0xFF3F51B5:
        return localizations.colorIndigo;
      case 0xFF009688:
        return localizations.colorTeal;
      case 0xFF795548:
        return localizations.colorBrown;
      case 0xFF607D8B:
        return localizations.colorBlueGray;
      default:
        return localizations.colorCustom;
    }
  }

  Widget _getLanguageSubtitle() {
    // En una implementación real, esto obtendría el idioma actual desde el LocaleProvider
    return Consumer<LocaleProvider>(
      builder: (context, localeProvider, _) {
        return Text(localeProvider.getLanguageName(localeProvider.locale));
      },
    );
  }
}
