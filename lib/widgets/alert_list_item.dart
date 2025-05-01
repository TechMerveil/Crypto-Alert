import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/alert.dart';
import '../providers/alert_provider.dart';
import '../services/image_service.dart';

class AlertListItem extends StatelessWidget {
  final PriceAlert alert;
  final VoidCallback onDelete;
  final Function(bool) onToggle;
  final ImageService _imageService = ImageService();

  AlertListItem({
    Key? key,
    required this.alert,
    required this.onDelete,
    required this.onToggle,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(symbol: '\$');
    final alertProvider = Provider.of<AlertProvider>(context, listen: false);

    return Dismissible(
      key: Key(alert.id),
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20.0),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      direction: DismissDirection.endToStart,
      confirmDismiss: (direction) async {
        return await showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text('Confirmar eliminación'),
              content: Text(
                '¿Estás seguro de que quieres eliminar esta alerta para ${alert.cryptoSymbol.toUpperCase()}?',
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('Cancelar'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('Eliminar'),
                ),
              ],
            );
          },
        );
      },
      onDismissed: (direction) {
        // Llama a la función de eliminación con contexto y símbolo
        alertProvider.deleteAlert(
          alert.id,
          context: context,
          cryptoSymbol: alert.cryptoSymbol.toUpperCase(),
        );

        // Ya no necesitamos este SnackBar porque lo maneja el provider
        // ScaffoldMessenger.of(context).showSnackBar(
        //   SnackBar(
        //     content: Text('Alerta para ${alert.cryptoSymbol.toUpperCase()} eliminada'),
        //     action: SnackBarAction(
        //       label: 'Deshacer',
        //       onPressed: () {
        //         // La lógica para deshacer la eliminación requeriría guardar el estado previo
        //         ScaffoldMessenger.of(context).showSnackBar(
        //           const SnackBar(content: Text('Esta función no está implementada')),
        //         );
        //       },
        //     ),
        //   ),
        // );
      },
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 8),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with symbol and actions
              Row(
                children: [
                  // Icono de la criptomoneda
                  Container(
                    width: 32,
                    height: 32,
                    margin: const EdgeInsets.only(right: 8),
                    child: _imageService.getCryptoImage(alert.cryptoSymbol),
                  ),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.blue.withAlpha(25),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      alert.cryptoSymbol.toUpperCase(),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Switch(
                    value: alert.isActive,
                    onChanged: onToggle,
                    activeColor: Colors.green,
                  ),
                  // Hacer que el botón de eliminación sea más visible
                  IconButton(
                    icon: const Icon(Icons.delete),
                    color: Colors.red,
                    tooltip: 'Eliminar alerta',
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (BuildContext context) {
                          return AlertDialog(
                            title: const Text('Confirmar eliminación'),
                            content: Text(
                              '¿Estás seguro de que quieres eliminar esta alerta para ${alert.cryptoSymbol.toUpperCase()}?',
                            ),
                            actions: <Widget>[
                              TextButton(
                                onPressed: () => Navigator.of(context).pop(),
                                child: const Text('Cancelar'),
                              ),
                              TextButton(
                                onPressed: () {
                                  alertProvider.deleteAlert(
                                    alert.id,
                                    context: context,
                                    cryptoSymbol:
                                        alert.cryptoSymbol.toUpperCase(),
                                  );
                                  Navigator.of(context).pop();
                                },
                                child: const Text('Eliminar'),
                              ),
                            ],
                          );
                        },
                      );
                    },
                  ),
                ],
              ),

              const SizedBox(height: 8),

              // Alert details
              Text(
                alert.type.displayName,
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 4),
              Text(
                currencyFormat.format(alert.targetPrice),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              // Status indicator
              if (!alert.isActive)
                Container(
                  margin: const EdgeInsets.only(top: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'Inactiva',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
