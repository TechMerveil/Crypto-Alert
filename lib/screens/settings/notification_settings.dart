import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../services/push_notification_service.dart';

class NotificationSettings extends StatefulWidget {
  const NotificationSettings({Key? key}) : super(key: key);

  @override
  State<NotificationSettings> createState() => _NotificationSettingsState();
}

class _NotificationSettingsState extends State<NotificationSettings> {
  bool _pushNotificationsEnabled = true;
  bool _priceAlertsEnabled = true;
  bool _newsNotificationsEnabled = true;
  bool _isLoading = true;
  bool _isDeveloperMode =
      false; // Variable para controlar el modo desarrollador

  @override
  void initState() {
    super.initState();
    _loadNotificationSettings();
  }

  Future<void> _loadNotificationSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _pushNotificationsEnabled =
          prefs.getBool('push_notifications_enabled') ?? true;
      _priceAlertsEnabled = prefs.getBool('price_alerts_enabled') ?? true;
      _newsNotificationsEnabled =
          prefs.getBool('news_notifications_enabled') ?? true;
      _isDeveloperMode = prefs.getBool('developer_mode') ?? false;
      _isLoading = false;
    });
  }

  Future<void> _saveNotificationSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(
      'push_notifications_enabled',
      _pushNotificationsEnabled,
    );
    await prefs.setBool('price_alerts_enabled', _priceAlertsEnabled);
    await prefs.setBool(
      'news_notifications_enabled',
      _newsNotificationsEnabled,
    );
  }

  void _toggleDeveloperMode() {
    // Modo desarrollador se activa con 7 toques rápidos
    setState(() {
      _isDeveloperMode = !_isDeveloperMode;
    });
    // Guardar la preferencia
    SharedPreferences.getInstance().then((prefs) {
      prefs.setBool('developer_mode', _isDeveloperMode);
    });
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(localizations.notificationsTitle)),
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      localizations.notificationsSubtitle,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  SwitchListTile(
                    title: Text(localizations.pushNotificationsTitle),
                    subtitle: Text(localizations.pushNotificationsDescription),
                    value: _pushNotificationsEnabled,
                    onChanged: (value) async {
                      setState(() {
                        _pushNotificationsEnabled = value;
                      });
                      await _saveNotificationSettings();

                      // Si las notificaciones están activadas, solicitar permisos
                      if (value) {
                        // Reiniciar el servicio de notificaciones push
                        await PushNotificationService().init();
                      }
                    },
                  ),
                  const Divider(),
                  SwitchListTile(
                    title: Text(localizations.priceAlertsTitle),
                    subtitle: Text(localizations.priceAlertsDescription),
                    value: _priceAlertsEnabled,
                    onChanged:
                        _pushNotificationsEnabled
                            ? (value) async {
                              setState(() {
                                _priceAlertsEnabled = value;
                              });
                              await _saveNotificationSettings();
                            }
                            : null,
                  ),
                  const Divider(),
                  SwitchListTile(
                    title: Text(localizations.newsNotificationsTitle),
                    subtitle: Text(localizations.newsNotificationsDescription),
                    value: _newsNotificationsEnabled,
                    onChanged:
                        _pushNotificationsEnabled
                            ? (value) async {
                              setState(() {
                                _newsNotificationsEnabled = value;
                              });
                              await _saveNotificationSettings();
                            }
                            : null,
                  ),
                  const SizedBox(height: 16),

                  // Mostrar información del token FCM solo en modo desarrollador
                  if (_pushNotificationsEnabled && _isDeveloperMode)
                    GestureDetector(
                      onTap: _toggleDeveloperMode,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "FCM Token Info (Developer Mode):",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            FutureBuilder<String?>(
                              future: _getFcmToken(),
                              builder: (context, snapshot) {
                                if (snapshot.connectionState ==
                                    ConnectionState.waiting) {
                                  return Text("Loading token...");
                                }
                                return Text(
                                  snapshot.data ?? "Token not available",
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontFamily: 'monospace',
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),

                  // Área oculta para activar modo desarrollador
                  if (!_isDeveloperMode)
                    GestureDetector(
                      onTap: _toggleDeveloperMode,
                      child: Container(height: 50, color: Colors.transparent),
                    ),
                ],
              ),
    );
  }

  Future<String?> _getFcmToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('fcm_token');
  }
}
