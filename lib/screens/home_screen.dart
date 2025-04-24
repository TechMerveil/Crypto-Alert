import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/crypto_provider.dart';
import '../providers/alert_provider.dart';
import '../widgets/crypto_list_item.dart';
import '../widgets/error_message.dart';
import 'alerts_screen.dart';
import '../models/crypto.dart';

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
    return Scaffold(
      appBar: AppBar(title: const Text('CryptoAlert')),
      body: Column(
        children: [
          // Barra de búsqueda
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Rechercher une cryptomonnaie...',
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
              onRefresh: () => context.read<CryptoProvider>().fetchCryptos(),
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
                      onRetry: () => cryptoProvider.fetchCryptos(),
                    );
                  }

                  final filteredCryptos = _filterCryptos(
                    cryptoProvider.cryptos,
                    _searchQuery,
                  );

                  if (filteredCryptos.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.search_off,
                            size: 64,
                            color: Colors.grey,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _searchQuery.isEmpty
                                ? 'Aucune cryptomonnaie disponible'
                                : 'Aucun résultat pour "$_searchQuery"',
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
                      return CryptoListItem(crypto: crypto);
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
