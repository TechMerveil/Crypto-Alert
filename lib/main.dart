import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'providers/crypto_provider.dart';
import 'providers/alert_provider.dart';
import 'providers/news_provider.dart';
import 'providers/preferences_provider.dart';
import 'providers/feedback_provider.dart';
import 'providers/locale_provider.dart';
import 'providers/auth_provider.dart';
import 'screens/tab_navigator.dart';
import 'services/notification_service.dart';
import 'services/push_notification_service.dart';
import 'services/cache_service.dart';
import 'services/encryption_service.dart';
import 'services/two_factor_auth_service.dart';
import 'services/feedback_service.dart';
import 'services/local_storage_service.dart';
import 'models/user_preferences.dart' as app_preferences;
import 'l10n/l10n.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:firebase_database/firebase_database.dart';
import 'providers/user_data_provider.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Iniciamos la app inmediatamente sin esperar inicializaciones no críticas
  final app = const MyApp();

  // 2. Servicios críticos - inicializar Firebase antes que nada
  await _initializeCriticalServices();

  // 3. Lanzamos la app mientras los servicios terminan de inicializarse
  runApp(app);

  // 4. Inicializamos servicios no críticos en segundo plano
  _initializeBackgroundServices();
}

// Servicios críticos que deben estar listos pronto
Future<void> _initializeCriticalServices() async {
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    // Configurar Firebase Realtime Database para modo offline primero
    FirebaseDatabase.instance.setPersistenceEnabled(
      true,
    ); // Habilitar persistencia
    FirebaseDatabase.instance.setPersistenceCacheSizeBytes(
      10000000,
    ); // ~10MB de caché

    debugPrint('Servicios críticos inicializados con éxito');
  } catch (e) {
    debugPrint('Error al inicializar servicios críticos: $e');
  }
}

// Servicios que pueden inicializarse en segundo plano
Future<void> _initializeBackgroundServices() async {
  try {
    // Inicializar el servicio de almacenamiento local
    final localStorageService = LocalStorageService();
    debugPrint('Servicio de almacenamiento local inicializado');

    // Inicializar servicios de seguridad
    final encryptionService = EncryptionService();
    await encryptionService.init();
  } catch (e) {
    debugPrint('Error al inicializar servicios: $e');
  }

  try {
    // Inicializar notificaciones después del arranque
    await NotificationService().init();
  } catch (e) {
    debugPrint('Error al inicializar notificaciones: $e');
  }

  try {
    // Inicializar servicios basados en Firebase solo si Firebase está disponible
    if (Firebase.apps.isNotEmpty) {
      final pushNotificationService = PushNotificationService();
      await pushNotificationService.init();
    }
  } catch (e) {
    debugPrint('Error al inicializar notificaciones push: $e');
  }
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider(create: (_) => LocalStorageService()),
        ChangeNotifierProvider(
          create:
              (context) => AuthProvider(
                localStorageService: Provider.of<LocalStorageService>(
                  context,
                  listen: false,
                ),
              ),
        ),
        ChangeNotifierProvider(create: (_) => AlertProvider()),
        ChangeNotifierProvider(create: (_) => CryptoProvider()),
        ChangeNotifierProvider(create: (_) => UserDataProvider()),
        ChangeNotifierProvider(create: (_) => NewsProvider()),
        ChangeNotifierProvider(create: (_) => PreferencesProvider()),
        ChangeNotifierProvider(create: (_) => FeedbackProvider()),
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
      ],
      child: Consumer2<PreferencesProvider, LocaleProvider>(
        builder: (context, preferencesProvider, localeProvider, _) {
          // Sincronizar el modo de bajo consumo con el proveedor de crypto
          WidgetsBinding.instance.addPostFrameCallback((_) {
            final cryptoProvider = Provider.of<CryptoProvider>(
              context,
              listen: false,
            );
            cryptoProvider.toggleLowPowerMode(preferencesProvider.lowPowerMode);

            // Añadir listener para cambios en las preferencias
            preferencesProvider.addListener(() {
              if (cryptoProvider.lowPowerMode !=
                  preferencesProvider.lowPowerMode) {
                cryptoProvider.toggleLowPowerMode(
                  preferencesProvider.lowPowerMode,
                );
              }
            });
          });

          // Convertir ThemeMode de nuestro modelo al de Flutter
          ThemeMode selectedThemeMode;

          switch (preferencesProvider.themeMode) {
            case app_preferences.ThemeMode.light:
              selectedThemeMode = ThemeMode.light;
              break;
            case app_preferences.ThemeMode.dark:
              selectedThemeMode = ThemeMode.dark;
              break;
            case app_preferences.ThemeMode.system:
            default:
              selectedThemeMode = ThemeMode.system;
              break;
          }

          return MaterialApp(
            title: 'Crypto Alert Turbo',
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: Color(preferencesProvider.primaryColorValue),
                brightness: Brightness.light,
              ),
              useMaterial3: true,
            ),
            darkTheme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: Color(preferencesProvider.primaryColorValue),
                brightness: Brightness.dark,
              ),
              useMaterial3: true,
            ),
            themeMode: selectedThemeMode,
            home: const TabNavigator(),
            debugShowCheckedModeBanner: false,
            // Configuración de internacionalización
            locale: localeProvider.locale,
            supportedLocales: L10n.all,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
          );
        },
      ),
    );
  }
}
