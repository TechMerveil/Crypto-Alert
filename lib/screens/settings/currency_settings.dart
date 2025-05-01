import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../providers/preferences_provider.dart';

class CurrencySettings extends StatelessWidget {
  const CurrencySettings({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final preferencesProvider = Provider.of<PreferencesProvider>(context);
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(localizations.currencyTitle)),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              localizations.currencySelectionHint,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          ...preferencesProvider.availableCurrencies.map((currency) {
            final isSelected = currency == preferencesProvider.currency;

            return ListTile(
              title: Text(currency),
              trailing:
                  isSelected
                      ? const Icon(Icons.check, color: Colors.green)
                      : null,
              onTap: () {
                preferencesProvider.updateCurrency(currency);
                Navigator.pop(context);
              },
            );
          }).toList(),
        ],
      ),
    );
  }
}
