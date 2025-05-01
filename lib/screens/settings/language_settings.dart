import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/locale_provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class LanguageSettings extends StatelessWidget {
  const LanguageSettings({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final localeProvider = Provider.of<LocaleProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)?.languageTitle ?? 'Language'),
      ),
      body: ListView.builder(
        itemCount: localeProvider.supportedLocales.length,
        itemBuilder: (context, index) {
          final locale = localeProvider.supportedLocales[index];
          final isSelected =
              localeProvider.locale.languageCode == locale.languageCode;

          return ListTile(
            title: Text(localeProvider.getLanguageName(locale)),
            subtitle: Text(localeProvider.getLanguageNativeName(locale)),
            trailing: isSelected ? const Icon(Icons.check) : null,
            onTap: () {
              localeProvider.setLocale(locale);
            },
          );
        },
      ),
    );
  }
}
