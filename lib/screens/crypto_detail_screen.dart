import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/crypto.dart';
import '../models/alert.dart';
import '../models/candle_data.dart';
import '../providers/alert_provider.dart';
import '../providers/crypto_provider.dart';
import '../providers/preferences_provider.dart';
import '../widgets/alert_dialog.dart';
import '../widgets/line_chart.dart';
import '../widgets/alert_list_item.dart';
import '../services/binance_service.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class CryptoDetailScreen extends StatefulWidget {
  final Crypto crypto;

  const CryptoDetailScreen({Key? key, required this.crypto}) : super(key: key);

  @override
  State<CryptoDetailScreen> createState() => _CryptoDetailScreenState();
}

class _CryptoDetailScreenState extends State<CryptoDetailScreen> {
  bool _loading = false;
  String _error = '';
  late CryptoProvider _cryptoProvider;
  late BinanceService _binanceService;
  String _selectedInterval = '1h';

  @override
  void initState() {
    super.initState();
    // Inicializar servicios y providers
    _cryptoProvider = Provider.of<CryptoProvider>(context, listen: false);
    _binanceService = BinanceService();

    // Iniciar carga de datos
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
      _cryptoProvider.subscribeToCryptoUpdates(widget.crypto.id);
    });
  }

  // Método para cargar datos sincronizando precio y gráfico
  Future<void> _loadData() async {
    setState(() => _loading = true);

    try {
      // Cargar datos del precio y del gráfico simultáneamente
      final results = await Future.wait([
        _cryptoProvider.getCryptoById(widget.crypto.id),
        _binanceService.getCandlestickData(widget.crypto.id, _selectedInterval),
      ]);

      // Asegurar que los últimos datos del gráfico coincidan con el precio actual
      final crypto = results[0] as Crypto?;
      final candles = results[1] as List<CandleData>;

      // Si hay diferencia, ajustar el último valor del gráfico
      if (candles.isNotEmpty && crypto != null) {
        final lastCandle = candles.last;
        if (lastCandle.close != crypto.currentPrice) {
          // Actualizar el valor más alto si el precio actual es mayor
          final newHigh =
              crypto.currentPrice > lastCandle.high
                  ? crypto.currentPrice
                  : lastCandle.high;

          // Actualizar el último punto del gráfico
          candles[candles.length - 1] = lastCandle.copyWith(
            close: crypto.currentPrice,
            high: newHigh,
          );

          // Actualizar los datos en el provider
          _cryptoProvider.updateCandleData(candles);
        }
      }

      setState(() {
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    // Cancelar suscripción al salir de la pantalla
    _cryptoProvider.unsubscribeFromCryptoUpdates(widget.crypto.id);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final preferencesProvider = Provider.of<PreferencesProvider>(context);
    final cryptoProvider = Provider.of<CryptoProvider>(context);

    // Buscar la información más actualizada de la criptomoneda
    final updatedCrypto = cryptoProvider.cryptos.firstWhere(
      (c) => c.id == widget.crypto.id,
      orElse: () => widget.crypto,
    );

    final currencyFormat = NumberFormat.currency(
      symbol: _getCurrencySymbol(preferencesProvider.currency),
    );

    // Convertir precio a la moneda seleccionada
    final double priceInSelectedCurrency = _convertPrice(
      updatedCrypto.currentPrice,
      preferencesProvider.currency,
    );

    final bool isFavorite = preferencesProvider.favoriteCryptos.contains(
      updatedCrypto.id,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(updatedCrypto.name),
        actions: [
          IconButton(
            icon: Icon(
              isFavorite ? Icons.star : Icons.star_border,
              color: isFavorite ? Colors.amber : null,
            ),
            onPressed: () {
              preferencesProvider.toggleFavoriteCrypto(updatedCrypto.id);
            },
            tooltip: isFavorite ? 'Retirer des favoris' : 'Ajouter aux favoris',
          ),
        ],
      ),
      body: Consumer<AlertProvider>(
        builder: (context, alertProvider, _) {
          final cryptoAlerts = alertProvider.getAlertsForCrypto(
            updatedCrypto.id,
          );

          return RefreshIndicator(
            onRefresh: () async {
              await _loadData();
              await alertProvider.loadAlerts();
            },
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
                          updatedCrypto.image,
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
                              updatedCrypto.symbol.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              currencyFormat.format(priceInSelectedCurrency),
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Row(
                              children: [
                                Icon(
                                  updatedCrypto.priceChangePercentage24h >= 0
                                      ? Icons.arrow_upward
                                      : Icons.arrow_downward,
                                  color:
                                      updatedCrypto.priceChangePercentage24h >=
                                              0
                                          ? Colors.green
                                          : Colors.red,
                                  size: 16,
                                ),
                                Text(
                                  '${updatedCrypto.priceChangePercentage24h.toStringAsFixed(2)}%',
                                  style: TextStyle(
                                    color:
                                        updatedCrypto
                                                    .priceChangePercentage24h >=
                                                0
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

                    // Gráfico de velas
                    Container(
                      height: 350,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: LineChartWidget(
                        candles: cryptoProvider.candleData,
                        isLoading: _loading || cryptoProvider.isLoadingCandles,
                        interval: _selectedInterval,
                        onIntervalChange: (newInterval) {
                          setState(() {
                            _selectedInterval = newInterval;
                          });
                          _loadData();
                        },
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Alerts section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          AppLocalizations.of(context)!.myAlerts,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.add),
                          label: Text(AppLocalizations.of(context)!.newAlert),
                          onPressed:
                              () => _showAddAlertDialog(
                                context,
                                alertProvider,
                                preferencesProvider.currency,
                                updatedCrypto,
                              ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    // Alerts list
                    if (cryptoAlerts.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16.0),
                        child: Center(
                          child: Text(
                            AppLocalizations.of(context)!.noAlertsForCrypto,
                            style: const TextStyle(color: Colors.grey),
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
                            onDelete:
                                () => alertProvider.deleteAlert(
                                  alert.id,
                                  context: context,
                                  cryptoSymbol:
                                      alert.cryptoSymbol.toUpperCase(),
                                ),
                            onToggle: (isActive) {
                              alertProvider.updateAlert(
                                alert.copyWith(isActive: isActive),
                                context: context,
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

  void _showAddAlertDialog(
    BuildContext context,
    AlertProvider alertProvider,
    String currency,
    Crypto crypto,
  ) {
    showDialog(
      context: context,
      builder:
          (context) => CreateAlertDialog(
            crypto: crypto,
            currency: currency,
            onSave: (targetPrice, alertType) {
              final alert = PriceAlert(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                cryptoId: crypto.id,
                cryptoName: crypto.name,
                cryptoSymbol: crypto.symbol,
                targetPrice: targetPrice,
                type: alertType,
                isActive: true,
              );
              alertProvider.addAlert(alert, context: context);
              Navigator.pop(context);
            },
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
