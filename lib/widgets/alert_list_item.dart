import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/alert.dart';

class AlertListItem extends StatelessWidget {
  final PriceAlert alert;
  final VoidCallback onDelete;
  final Function(bool) onToggle;

  const AlertListItem({
    Key? key,
    required this.alert,
    required this.onDelete,
    required this.onToggle,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(symbol: '\$');

    return Card(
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
                if (alert.imageUrl.isNotEmpty)
                  Container(
                    width: 32,
                    height: 32,
                    margin: const EdgeInsets.only(right: 8),
                    child: Image.network(
                      alert.imageUrl,
                      errorBuilder:
                          (_, __, ___) => const Icon(
                            Icons.currency_bitcoin,
                            color: Colors.blue,
                          ),
                    ),
                  )
                else
                  Container(
                    width: 32,
                    height: 32,
                    margin: const EdgeInsets.only(right: 8),
                    child: const Icon(
                      Icons.currency_bitcoin,
                      color: Colors.blue,
                    ),
                  ),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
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
                Switch(value: alert.isActive, onChanged: onToggle),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  color: Colors.red,
                  onPressed: onDelete,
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
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            // Status indicator
            if (!alert.isActive)
              Container(
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
    );
  }
}
