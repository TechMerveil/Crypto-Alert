import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../providers/preferences_provider.dart';

class ColorSettings extends StatelessWidget {
  const ColorSettings({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final preferencesProvider = Provider.of<PreferencesProvider>(context);
    final localizations = AppLocalizations.of(context)!;

    // Lista de colores disponibles con sus nombres y claves
    final List<Map<String, dynamic>> availableColors = [
      {'nameKey': 'colorBlue', 'value': 0xFF2196F3},
      {'nameKey': 'colorRed', 'value': 0xFFF44336},
      {'nameKey': 'colorGreen', 'value': 0xFF4CAF50},
      {'nameKey': 'colorOrange', 'value': 0xFFFF9800},
      {'nameKey': 'colorPurple', 'value': 0xFF9C27B0},
      {'nameKey': 'colorIndigo', 'value': 0xFF3F51B5},
      {'nameKey': 'colorTeal', 'value': 0xFF009688},
      {'nameKey': 'colorBlueGray', 'value': 0xFFE91E63},
    ];

    return Scaffold(
      appBar: AppBar(title: Text(localizations.primaryColorTitle)),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              localizations.currencySelectionHint,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          // Grid de colores
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16.0),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              childAspectRatio: 1.0,
              crossAxisSpacing: 16.0,
              mainAxisSpacing: 16.0,
            ),
            itemCount: availableColors.length,
            itemBuilder: (context, index) {
              final colorData = availableColors[index];
              final color = Color(colorData['value']);
              final isSelected =
                  colorData['value'] == preferencesProvider.primaryColorValue;

              return InkWell(
                onTap: () {
                  preferencesProvider.updatePrimaryColor(colorData['value']);
                  Navigator.pop(context);
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected ? Colors.white : Colors.transparent,
                      width: 3.0,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(51),
                        blurRadius: 5.0,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child:
                      isSelected
                          ? const Center(
                            child: Icon(
                              Icons.check,
                              color: Colors.white,
                              size: 30.0,
                            ),
                          )
                          : null,
                ),
              );
            },
          ),
          // Lista con nombres de colores
          const SizedBox(height: 16.0),
          ...availableColors.map((colorData) {
            final color = Color(colorData['value']);
            final isSelected =
                colorData['value'] == preferencesProvider.primaryColorValue;
            final colorName = _getColorName(
              colorData['nameKey'],
              localizations,
            );

            return ListTile(
              leading: Container(
                width: 24.0,
                height: 24.0,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              title: Text(colorName),
              trailing:
                  isSelected
                      ? const Icon(Icons.check, color: Colors.green)
                      : null,
              onTap: () {
                preferencesProvider.updatePrimaryColor(colorData['value']);
                Navigator.pop(context);
              },
            );
          }).toList(),
        ],
      ),
    );
  }

  String _getColorName(String colorKey, AppLocalizations localizations) {
    switch (colorKey) {
      case 'colorBlue':
        return localizations.colorBlue;
      case 'colorRed':
        return localizations.colorRed;
      case 'colorGreen':
        return localizations.colorGreen;
      case 'colorOrange':
        return localizations.colorOrange;
      case 'colorPurple':
        return localizations.colorPurple;
      case 'colorIndigo':
        return localizations.colorIndigo;
      case 'colorTeal':
        return localizations.colorTeal;
      case 'colorBlueGray':
        return localizations.colorBlueGray;
      default:
        return localizations.colorCustom;
    }
  }
}
