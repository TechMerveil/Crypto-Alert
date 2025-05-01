import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/crypto.dart';
import '../screens/crypto_detail_screen.dart';
import '../services/image_service.dart';

class CryptoListItem extends StatelessWidget {
  final Crypto crypto;
  final String currency;
  final bool isFavorite;
  final VoidCallback onFavoriteToggle;
  // Crear instancia del servicio de imágenes
  final ImageService _imageService = ImageService();

  CryptoListItem({
    Key? key,
    required this.crypto,
    this.currency = 'USD',
    this.isFavorite = false,
    required this.onFavoriteToggle,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(
      symbol: _getCurrencySymbol(currency),
    );

    // Obtener precio en la moneda seleccionada
    final double priceInSelectedCurrency = _convertPrice(
      crypto.currentPrice,
      currency,
    );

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
              ClipOval(
                child: Container(
                  height: 40,
                  width: 40,
                  color: Colors.grey[200],
                  child: _imageService.getCryptoImage(crypto.symbol, size: 40),
                ),
              ),
              const SizedBox(width: 16),

              // Crypto info
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            crypto.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (isFavorite)
                          Padding(
                            padding: const EdgeInsets.only(left: 4.0),
                            child: Icon(
                              Icons.star,
                              size: 16,
                              color: Colors.amber[700],
                            ),
                          ),
                      ],
                    ),
                    Text(
                      crypto.symbol.toUpperCase(),
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),

              // Price info
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      currencyFormat.format(priceInSelectedCurrency),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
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
              ),

              // Favorito
              IconButton(
                icon: Icon(
                  isFavorite ? Icons.star : Icons.star_border,
                  color: isFavorite ? Colors.amber[700] : Colors.grey,
                ),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: onFavoriteToggle,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Método para convertir el precio a la moneda seleccionada
  // En una aplicación real, esto usaría tasas de cambio actualizadas
  double _convertPrice(double priceInUsd, String targetCurrency) {
    switch (targetCurrency) {
      case 'EUR':
        return priceInUsd * 0.85; // Tasa de cambio aproximada USD a EUR
      case 'GBP':
        return priceInUsd * 0.75; // Tasa de cambio aproximada USD a GBP
      case 'JPY':
        return priceInUsd * 110.0; // Tasa de cambio aproximada USD a JPY
      case 'CAD':
        return priceInUsd * 1.25; // Tasa de cambio aproximada USD a CAD
      case 'AUD':
        return priceInUsd * 1.35; // Tasa de cambio aproximada USD a AUD
      case 'CHF':
        return priceInUsd * 0.92; // Tasa de cambio aproximada USD a CHF
      case 'USD':
      default:
        return priceInUsd;
    }
  }

  // Método para obtener el símbolo de la moneda
  String _getCurrencySymbol(String currency) {
    switch (currency) {
      case 'EUR':
        return '€';
      case 'GBP':
        return '£';
      case 'JPY':
        return '¥';
      case 'CAD':
      case 'AUD':
      case 'USD':
      default:
        return '\$';
    }
  }
}
