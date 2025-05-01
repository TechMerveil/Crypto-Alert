import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../models/crypto.dart';
import '../models/alert.dart';

class CreateAlertDialog extends StatefulWidget {
  final Crypto crypto;
  final String currency;
  final Function(double, AlertType) onSave;

  const CreateAlertDialog({
    Key? key,
    required this.crypto,
    required this.currency,
    required this.onSave,
  }) : super(key: key);

  @override
  State<CreateAlertDialog> createState() => _CreateAlertDialogState();
}

class _CreateAlertDialogState extends State<CreateAlertDialog> {
  final _formKey = GlobalKey<FormState>();
  AlertType _selectedAlertType = AlertType.above;
  double _targetPrice = 0.0;
  bool _isActive = true;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Dialog(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                localizations.newAlert,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<AlertType>(
                value: _selectedAlertType,
                decoration: InputDecoration(
                  labelText: localizations.alertType,
                  border: const OutlineInputBorder(),
                ),
                items:
                    AlertType.values.map((type) {
                      String typeText;
                      switch (type) {
                        case AlertType.above:
                          typeText = localizations.alertTypeAboveDescription;
                          break;
                        case AlertType.below:
                          typeText = localizations.alertTypeBelowDescription;
                          break;
                        case AlertType.exact:
                          typeText = localizations.alertTypeExactDescription;
                          break;
                      }

                      return DropdownMenuItem<AlertType>(
                        value: type,
                        child: Text(typeText),
                      );
                    }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedAlertType = value!;
                  });
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: InputDecoration(
                  labelText: localizations.alertPriceLabel,
                  hintText: localizations.alertPriceHint,
                  border: const OutlineInputBorder(),
                  prefixText: '${widget.currency} ',
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return localizations.alertPriceRequired;
                  }
                  final price = double.tryParse(value);
                  if (price == null || price <= 0) {
                    return localizations.alertPriceInvalid;
                  }
                  return null;
                },
                onSaved: (value) {
                  _targetPrice = double.parse(value!);
                },
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                title: Text(localizations.alertActiveLabel),
                subtitle: Text(localizations.alertActiveDescription),
                value: _isActive,
                onChanged: (value) {
                  setState(() {
                    _isActive = value;
                  });
                },
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(localizations.cancel),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        _formKey.currentState!.save();
                        widget.onSave(_targetPrice, _selectedAlertType);
                      }
                    },
                    child: Text(localizations.save),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
