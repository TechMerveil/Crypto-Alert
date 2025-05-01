import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:crypto_alert/localization/app_localizations.dart';

class NotificationSettings extends StatefulWidget {
  // ... (existing code)
  @override
  _NotificationSettingsState createState() => _NotificationSettingsState();
}

class _NotificationSettingsState extends State<NotificationSettings> {
  // ... (existing code)

  @override
  Widget build(BuildContext context) {
    // ... (existing code)

    return Scaffold(
      // ... (existing code)
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ... (existing code)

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
                        AppLocalizations.of(context)!.fcmTokenInfoTitle,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      FutureBuilder<String?>(
                        future: _getFcmToken(),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return Text(
                              AppLocalizations.of(context)!.loadingToken,
                            );
                          }
                          return Text(
                            snapshot.data ??
                                AppLocalizations.of(context)!.tokenNotAvailable,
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

            // ... (rest of the existing code)
          ],
        ),
      ),
    );
  }

  // ... (rest of the existing code)
}
