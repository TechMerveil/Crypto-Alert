import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/alert_provider.dart';
import '../widgets/alert_list_item.dart';
import '../widgets/error_message.dart';

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mes Alertes')),
      body: RefreshIndicator(
        onRefresh: () => context.read<AlertProvider>().loadAlerts(),
        child: Consumer<AlertProvider>(
          builder: (context, alertProvider, child) {
            if (alertProvider.isLoading && alertProvider.alerts.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            if (alertProvider.error.isNotEmpty &&
                alertProvider.alerts.isEmpty) {
              return ErrorMessage(
                message: alertProvider.error,
                onRetry: () => alertProvider.loadAlerts(),
              );
            }

            if (alertProvider.alerts.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.notifications_off,
                      size: 80,
                      color: Colors.grey,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Vous n\'avez pas encore configuré d\'alertes',
                      style: TextStyle(fontSize: 18, color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () {
                        // En nuestra implementación real, el TabNavigator ya maneja esto.
                        // Solo nos interesa informar al usuario que debe ir a la pestaña Home.
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Accédez à l\'onglet Accueil pour explorer les cryptomonnaies',
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.search),
                      label: const Text('Explorer les cryptomonnaies'),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              itemCount: alertProvider.alerts.length,
              itemBuilder: (context, index) {
                final alert = alertProvider.alerts[index];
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
            );
          },
        ),
      ),
    );
  }
}
