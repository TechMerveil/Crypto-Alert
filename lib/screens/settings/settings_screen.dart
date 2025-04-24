import 'package:flutter/material.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Valores para las configuraciones
  String _selectedCurrency = 'USD';
  bool _darkMode = false;
  bool _notifications = true;

  // Opciones de moneda
  final List<String> _currencies = ['USD', 'EUR', 'GBP', 'JPY', 'CAD'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Paramètres')),
      body: ListView(
        children: [
          // Sección de apariencia
          _buildSectionHeader('Apparence'),

          // Selector de tema
          SwitchListTile(
            title: const Text('Mode sombre'),
            subtitle: const Text('Activer le thème sombre'),
            value: _darkMode,
            onChanged: (value) {
              setState(() {
                _darkMode = value;
              });

              _showDevelopmentMessage();
            },
          ),

          const Divider(),

          // Sección de preferencias
          _buildSectionHeader('Préférences'),

          // Selector de moneda
          ListTile(
            title: const Text('Devise'),
            subtitle: Text('Afficher les prix en $_selectedCurrency'),
            trailing: DropdownButton<String>(
              value: _selectedCurrency,
              onChanged: (String? newValue) {
                if (newValue != null) {
                  setState(() {
                    _selectedCurrency = newValue;
                  });

                  _showDevelopmentMessage();
                }
              },
              items:
                  _currencies.map<DropdownMenuItem<String>>((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
            ),
          ),

          // Activar/desactivar notificaciones
          SwitchListTile(
            title: const Text('Notifications'),
            subtitle: const Text('Recevoir des alertes push'),
            value: _notifications,
            onChanged: (value) {
              setState(() {
                _notifications = value;
              });

              _showDevelopmentMessage();
            },
          ),

          const Divider(),

          // Sección de cuenta
          _buildSectionHeader('Compte'),

          // Cambiar contraseña
          ListTile(
            leading: const Icon(Icons.lock_outline),
            title: const Text('Changer le mot de passe'),
            onTap: _showDevelopmentMessage,
          ),

          // Cerrar sesión
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text(
              'Déconnexion',
              style: TextStyle(color: Colors.red),
            ),
            onTap: _showDevelopmentMessage,
          ),

          const Divider(),

          // Sección de información
          _buildSectionHeader('Information'),

          // Versión de la aplicación
          const ListTile(title: Text('Version'), subtitle: Text('1.0.0')),

          // Acerca de
          ListTile(
            title: const Text('À propos'),
            onTap: _showDevelopmentMessage,
          ),

          // Política de privacidad
          ListTile(
            title: const Text('Politique de confidentialité'),
            onTap: _showDevelopmentMessage,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: TextStyle(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
    );
  }

  void _showDevelopmentMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Fonction en cours de développement')),
    );
  }
}
