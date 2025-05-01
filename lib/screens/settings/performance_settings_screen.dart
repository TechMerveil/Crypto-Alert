import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/preferences_provider.dart';
import '../../providers/crypto_provider.dart';
import '../../services/cache_service.dart';

class PerformanceSettingsScreen extends StatelessWidget {
  const PerformanceSettingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final cacheService = CacheService();

    return Scaffold(
      appBar: AppBar(title: const Text('Optimisation')),
      body: Consumer<PreferencesProvider>(
        builder: (context, preferences, _) {
          return ListView(
            children: [
              // Sección de ahorro de batería
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  'Économie de batterie',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              SwitchListTile(
                title: const Text('Mode économie d\'énergie'),
                subtitle: const Text(
                  'Actualiser les prix moins fréquemment pour économiser la batterie',
                ),
                value: preferences.lowPowerMode,
                onChanged: (value) async {
                  await preferences.toggleLowPowerMode(value);
                },
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(
                  'Le mode économie d\'énergie réduit la fréquence des mises à jour et limite l\'utilisation des données',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ),

              const Divider(),

              // Sección de uso de datos
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  'Utilisation des données',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              ListTile(
                title: const Text('Effacer le cache'),
                subtitle: const Text('Supprimer les données stockées en cache'),
                trailing: const Icon(Icons.delete_outline),
                onTap: () => _showClearCacheConfirmation(context, cacheService),
              ),

              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  'Cette application stocke les prix des cryptomonnaies en cache pour fonctionner en mode hors ligne et réduire l\'utilisation des données.',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ),

              const SizedBox(height: 40),

              // Información sobre características de optimización
              Card(
                margin: const EdgeInsets.all(16.0),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Fonctionnalités d\'optimisation',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      _OptimizationFeatureItem(
                        icon: Icons.cached,
                        title: 'Mise en cache des données',
                        description:
                            'Réduit l\'utilisation des données mobiles',
                      ),
                      _OptimizationFeatureItem(
                        icon: Icons.wifi_off,
                        title: 'Mode hors ligne',
                        description: 'Fonctionne sans connexion internet',
                      ),
                      _OptimizationFeatureItem(
                        icon: Icons.speed,
                        title: 'Performance',
                        description:
                            'Optimisé pour les appareils à faible puissance',
                      ),
                      _OptimizationFeatureItem(
                        icon: Icons.battery_charging_full,
                        title: 'Économie de batterie',
                        description: 'Réduit la consommation d\'énergie',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showClearCacheConfirmation(
    BuildContext context,
    CacheService cacheService,
  ) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Effacer le cache?'),
            content: const Text(
              'Toutes les données mises en cache seront supprimées. Vous aurez besoin d\'une connexion internet pour recharger les données.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Annuler'),
              ),
              TextButton(
                onPressed: () async {
                  // Limpiar caché y actualizar
                  await cacheService.clearCache();

                  // Forzar actualización de datos
                  final cryptoProvider = Provider.of<CryptoProvider>(
                    context,
                    listen: false,
                  );
                  await cryptoProvider.refreshData();

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Cache effacé avec succès')),
                  );
                  Navigator.of(context).pop();
                },
                child: const Text('Effacer'),
              ),
            ],
          ),
    );
  }
}

class _OptimizationFeatureItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _OptimizationFeatureItem({
    Key? key,
    required this.icon,
    required this.title,
    required this.description,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, size: 24, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).textTheme.bodySmall?.color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
