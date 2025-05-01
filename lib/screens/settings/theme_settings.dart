import 'package:flutter/material.dart' hide ThemeMode;
import 'package:provider/provider.dart';
import '../../providers/preferences_provider.dart';
import '../../models/user_preferences.dart';

class ThemeSettings extends StatelessWidget {
  const ThemeSettings({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final preferencesProvider = Provider.of<PreferencesProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Thème')),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Sélectionnez votre thème préféré',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          _buildThemeOption(
            context,
            'Système',
            'Utiliser les paramètres de votre appareil',
            ThemeMode.system,
            preferencesProvider,
          ),
          _buildThemeOption(
            context,
            'Clair',
            'Thème lumineux pour une utilisation diurne',
            ThemeMode.light,
            preferencesProvider,
          ),
          _buildThemeOption(
            context,
            'Sombre',
            'Thème sombre pour une utilisation nocturne',
            ThemeMode.dark,
            preferencesProvider,
          ),
        ],
      ),
    );
  }

  Widget _buildThemeOption(
    BuildContext context,
    String title,
    String subtitle,
    ThemeMode themeMode,
    PreferencesProvider preferencesProvider,
  ) {
    final isSelected = themeMode == preferencesProvider.themeMode;

    return ListTile(
      title: Text(title),
      subtitle: Text(subtitle),
      trailing:
          isSelected ? const Icon(Icons.check, color: Colors.green) : null,
      onTap: () {
        preferencesProvider.updateThemeMode(themeMode);
        Navigator.pop(context);
      },
    );
  }
}
