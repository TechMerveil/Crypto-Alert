import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/crypto.dart';
import '../models/alert.dart';

class CreateAlertDialog extends StatefulWidget {
  final Crypto crypto;
  final Function(double, AlertType) onSave;

  const CreateAlertDialog({
    Key? key,
    required this.crypto,
    required this.onSave,
  }) : super(key: key);

  @override
  State<CreateAlertDialog> createState() => _CreateAlertDialogState();
}

class _CreateAlertDialogState extends State<CreateAlertDialog> {
  final _formKey = GlobalKey<FormState>();
  final _priceController = TextEditingController();
  AlertType _selectedAlertType = AlertType.above;

  @override
  void initState() {
    super.initState();
    // Inicializar el precio actual como valor por defecto
    _priceController.text = widget.crypto.currentPrice.toString();
  }

  @override
  void dispose() {
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Nueva alerta para ${widget.crypto.symbol.toUpperCase()}'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Tipo de alerta
            DropdownButtonFormField<AlertType>(
              value: _selectedAlertType,
              decoration: const InputDecoration(
                labelText: 'Tipo de alerta',
                border: OutlineInputBorder(),
              ),
              items:
                  AlertType.values.map((type) {
                    return DropdownMenuItem<AlertType>(
                      value: type,
                      child: Text(type.displayName),
                    );
                  }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedAlertType = value!;
                });
              },
            ),

            const SizedBox(height: 16),

            // Campo de precio
            TextFormField(
              controller: _priceController,
              decoration: const InputDecoration(
                labelText: 'Precio objetivo (USD)',
                border: OutlineInputBorder(),
                prefixText: '\$',
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*$')),
              ],
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Por favor ingresa un precio';
                }
                try {
                  final price = double.parse(value);
                  if (price <= 0) {
                    return 'El precio debe ser mayor que cero';
                  }
                } catch (e) {
                  return 'Por favor ingresa un precio válido';
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              final targetPrice = double.parse(_priceController.text);
              widget.onSave(targetPrice, _selectedAlertType);
            }
          },
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}
