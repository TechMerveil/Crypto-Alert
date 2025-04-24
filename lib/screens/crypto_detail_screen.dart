import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/crypto.dart';
import '../models/alert.dart';
import '../providers/alert_provider.dart';
import '../widgets/alert_dialog.dart';
import '../widgets/price_chart.dart';
import '../widgets/alert_list_item.dart';

class CryptoDetailScreen extends StatelessWidget {
  final Crypto crypto;

  const CryptoDetailScreen({Key? key, required this.crypto}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(symbol: '\$');

    return Scaffold(
      appBar: AppBar(title: Text(crypto.name)),
      body: Consumer<AlertProvider>(
        builder: (context, alertProvider, _) {
          final cryptoAlerts = alertProvider.getAlertsForCrypto(crypto.id);

          return RefreshIndicator(
            onRefresh: () => alertProvider.loadAlerts(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header section with price and image
                    Row(
                      children: [
                        Image.network(
                          crypto.image,
                          height: 50,
                          width: 50,
                          errorBuilder:
                              (_, __, ___) =>
                                  const Icon(Icons.currency_bitcoin, size: 50),
                        ),
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              crypto.symbol.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              currencyFormat.format(crypto.currentPrice),
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Row(
                              children: [
                                Icon(
                                  crypto.priceChangePercentage24h >= 0
                                      ? Icons.arrow_upward
                                      : Icons.arrow_downward,
                                  color:
                                      crypto.priceChangePercentage24h >= 0
                                          ? Colors.green
                                          : Colors.red,
                                  size: 16,
                                ),
                                Text(
                                  '${crypto.priceChangePercentage24h.toStringAsFixed(2)}%',
                                  style: TextStyle(
                                    color:
                                        crypto.priceChangePercentage24h >= 0
                                            ? Colors.green
                                            : Colors.red,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const Text(' (24h)'),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Chart placeholder
                    Container(
                      height: 200,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const PriceChart(),
                    ),

                    const SizedBox(height: 32),

                    // Alerts section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Mis Alertas',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.add),
                          label: const Text('Nueva Alerta'),
                          onPressed:
                              () => _showAddAlertDialog(context, alertProvider),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    // Alerts list
                    if (cryptoAlerts.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16.0),
                        child: Center(
                          child: Text(
                            'No tienes alertas para esta criptomoneda',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: cryptoAlerts.length,
                        itemBuilder: (context, index) {
                          final alert = cryptoAlerts[index];
                          return AlertListItem(
                            alert: alert,
                            onDelete: () => alertProvider.deleteAlert(alert.id),
                            onToggle: (isActive) {
                              alertProvider.updateAlert(
                                alert.copyWith(isActive: isActive),
                              );
                            },
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showAddAlertDialog(BuildContext context, AlertProvider alertProvider) {
    showDialog(
      context: context,
      builder:
          (context) => CreateAlertDialog(
            crypto: crypto,
            onSave: (targetPrice, alertType) {
              final alert = PriceAlert(
                cryptoId: crypto.id,
                cryptoName: crypto.name,
                cryptoSymbol: crypto.symbol,
                targetPrice: targetPrice,
                type: alertType,
                imageUrl: crypto.image,
              );
              alertProvider.addAlert(alert);
              Navigator.pop(context);
            },
          ),
    );
  }
}
