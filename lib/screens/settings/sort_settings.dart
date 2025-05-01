import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../providers/preferences_provider.dart';
import '../../models/user_preferences.dart';

class SortSettings extends StatelessWidget {
  const SortSettings({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final preferencesProvider = Provider.of<PreferencesProvider>(context);
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(localizations.sortingTitle)),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              localizations.sortSelectionHint,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          ...CryptoSortOption.values.map((sortOption) {
            final isSelected = sortOption == preferencesProvider.sortOption;

            return ListTile(
              title: Text(_getSortOptionName(sortOption, localizations)),
              trailing:
                  isSelected
                      ? const Icon(Icons.check, color: Colors.green)
                      : null,
              onTap: () {
                preferencesProvider.updateSortOption(sortOption);
                Navigator.pop(context);
              },
            );
          }).toList(),
        ],
      ),
    );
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
}
