import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/crypto.dart';
import '../screens/crypto_detail_screen.dart';

class CryptoListItem extends StatelessWidget {
  final Crypto crypto;

  const CryptoListItem({Key? key, required this.crypto}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(symbol: '\$');

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CryptoDetailScreen(crypto: crypto),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              // Crypto image
              Image.network(
                crypto.image,
                height: 40,
                width: 40,
                errorBuilder:
                    (_, __, ___) =>
                        const Icon(Icons.currency_bitcoin, size: 40),
              ),
              const SizedBox(width: 16),

              // Crypto info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      crypto.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      crypto.symbol.toUpperCase(),
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),

              // Price info
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    currencyFormat.format(crypto.currentPrice),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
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
                        size: 12,
                      ),
                      const SizedBox(width: 4),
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
                    ],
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
