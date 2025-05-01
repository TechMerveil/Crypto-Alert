import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../providers/crypto_provider.dart';
import '../providers/preferences_provider.dart';
import '../models/crypto.dart';
import '../widgets/crypto_list_item.dart';
import '../widgets/error_message.dart';
import 'alerts_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cryptoProvider = Provider.of<CryptoProvider>(context);
    final preferencesProvider = Provider.of<PreferencesProvider>(context);
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.appTitle),
        actions: [
          // Icono para modo de ahorro de batería
          IconButton(
            icon: Icon(
              cryptoProvider.lowPowerMode
                  ? Icons.battery_saver
                  : Icons.battery_alert_outlined,
              color: cryptoProvider.lowPowerMode ? Colors.green : null,
            ),
            onPressed: () {
              _showPowerSavingDialog(context, cryptoProvider);
            },
            tooltip: localizations.powerSavingMode,
          ),
        ],
      ),
      body: Column(
        children: [
          // Información de estado de conexión y última actualización
          if (cryptoProvider.isOfflineMode || cryptoProvider.lastUpdate != null)
            Container(
              color:
                  cryptoProvider.isOfflineMode
                      ? Colors.orange.withAlpha(51)
                      : Colors.green.withAlpha(25),
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              child: Row(
                children: [
                  Icon(
                    cryptoProvider.isOfflineMode ? Icons.wifi_off : Icons.sync,
                    size: 18,
                    color:
                        cryptoProvider.isOfflineMode
                            ? Colors.orange
                            : Colors.green,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      cryptoProvider.isOfflineMode
                          ? '${localizations.offlineMode} - ${localizations.lastUpdate}: ${_formatLastUpdate(cryptoProvider.lastUpdate)}'
                          : '${localizations.lastUpdate}: ${_formatLastUpdate(cryptoProvider.lastUpdate)}',
                      style: TextStyle(
                        fontSize: 12,
                        color:
                            cryptoProvider.isOfflineMode
                                ? Colors.orange
                                : Colors.green,
                      ),
                    ),
                  ),
                  if (cryptoProvider.isOfflineMode)
                    TextButton(
                      onPressed: () async {
                        await cryptoProvider.refreshData();
                      },
                      child: Text(localizations.retry),
                    ),
                ],
              ),
            ),

          // Barra de búsqueda
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: localizations.searchCryptocurrency,
                prefixIcon: const Icon(Icons.search),
                suffixIcon:
                    _searchQuery.isNotEmpty
                        ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            setState(() {
                              _searchController.clear();
                              _searchQuery = '';
                            });
                          },
                        )
                        : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.toLowerCase();
                });
              },
            ),
          ),

          // Lista de criptomonedas
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => cryptoProvider.refreshData(),
              child: Consumer<CryptoProvider>(
                builder: (context, cryptoProvider, child) {
                  if (cryptoProvider.isLoading &&
                      cryptoProvider.cryptos.isEmpty) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (cryptoProvider.error.isNotEmpty &&
                      cryptoProvider.cryptos.isEmpty) {
                    return ErrorMessage(
                      message: cryptoProvider.error,
                      onRetry: () => cryptoProvider.refreshData(),
                    );
                  }

                  // Obtener criptomonedas ordenadas según las preferencias del usuario
                  final sortedCryptos = cryptoProvider.getSortedCryptos(
                    preferencesProvider.sortOption,
                  );

                  // Filtrar por búsqueda
                  final filteredCryptos = _filterCryptos(
                    sortedCryptos,
                    _searchQuery,
                  );

                  if (filteredCryptos.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _searchQuery.isEmpty
                              ? const CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.green,
                                ),
                              )
                              : const Icon(
                                Icons.search_off,
                                size: 64,
                                color: Colors.grey,
                              ),
                          const SizedBox(height: 16),
                          Text(
                            _searchQuery.isEmpty
                                ? localizations.noCryptosAvailable
                                : localizations.noResultsFor('"$_searchQuery"'),
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.grey,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: filteredCryptos.length,
                    itemBuilder: (context, index) {
                      final crypto = filteredCryptos[index];
                      final isFavorite = preferencesProvider.favoriteCryptos
                          .contains(crypto.id);

                      return CryptoListItem(
                        crypto: crypto,
                        currency: preferencesProvider.currency,
                        isFavorite: isFavorite,
                        onFavoriteToggle: () {
                          preferencesProvider.toggleFavoriteCrypto(crypto.id);
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Formatear la última actualización para que sea legible
  String _formatLastUpdate(DateTime? lastUpdate) {
    if (lastUpdate == null) return AppLocalizations.of(context)!.never;

    final now = DateTime.now();
    final difference = now.difference(lastUpdate);
    final localizations = AppLocalizations.of(context)!;

    if (difference.inSeconds < 60) {
      return localizations.secondsAgo(difference.inSeconds.toString());
    } else if (difference.inMinutes < 60) {
      return localizations.minutesAgo(difference.inMinutes.toString());
    } else if (difference.inHours < 24) {
      return localizations.hoursAgo(difference.inHours.toString());
    } else {
      return DateFormat('dd/MM/yyyy HH:mm').format(lastUpdate);
    }
  }

  // Mostrar diálogo para configurar el modo de ahorro de batería
  void _showPowerSavingDialog(
    BuildContext context,
    CryptoProvider cryptoProvider,
  ) {
    final localizations = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(localizations.powerSavingMode),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  localizations.powerSavingDescription,
                  style: const TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  title: Text(localizations.powerSavingMode),
                  subtitle: Text(localizations.lessFrequentUpdates),
                  value: cryptoProvider.lowPowerMode,
                  onChanged: (value) {
                    Navigator.of(context).pop();
                    cryptoProvider.toggleLowPowerMode(value);
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(localizations.close),
              ),
            ],
          ),
    );
  }

  List<Crypto> _filterCryptos(List<Crypto> cryptos, String query) {
    if (query.isEmpty) {
      return cryptos;
    }

    return cryptos.where((crypto) {
      return crypto.name.toLowerCase().contains(query) ||
          crypto.symbol.toLowerCase().contains(query);
    }).toList();
  }
}
