import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import '../firebase_options.dart';
import 'dart:async';

class FirebaseInitializer {
  static bool _coreInitialized = false;
  static bool _servicesInitialized = false;

  // Inicializar solo Firebase Core (mínimo necesario)
  static Future<void> initializeCore() async {
    if (_coreInitialized) return;

    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      _coreInitialized = true;
    } catch (e) {
      debugPrint('Error inicializando Firebase Core: $e');
      rethrow;
    }
  }

  // Inicializar servicios adicionales de Firebase
  static Future<void> initializeServices() async {
    if (_servicesInitialized) return;

    try {
      // Configurar Firebase Database de forma asíncrona
      if (!kIsWeb) {
        // Solo para plataformas móviles
        try {
          FirebaseDatabase.instance.setPersistenceEnabled(true);
          await FirebaseDatabase.instance
              .ref('.info/connected')
              .get()
              .timeout(const Duration(seconds: 5));

          // Configurar tamaño de caché
          FirebaseDatabase.instance.setPersistenceCacheSizeBytes(
            5000000,
          ); // 5MB cache
        } catch (e) {
          debugPrint('Error configurando Firebase Database persistence: $e');
          // No relanzar el error ya que la persistencia no es crítica
        }
      }

      // Inicializar Firebase Analytics de forma asíncrona
      unawaited(
        FirebaseAnalytics.instance
            .setAnalyticsCollectionEnabled(true)
            .catchError((e) => debugPrint('Error en Analytics: $e')),
      );

      // Configurar Firebase Messaging si es necesario
      if (!kIsWeb) {
        await _initializeMessaging();
      }

      _servicesInitialized = true;
    } catch (e) {
      debugPrint('Error inicializando servicios Firebase: $e');
      // No relanzamos el error ya que estos son servicios no críticos
    }
  }

  static Future<void> _initializeMessaging() async {
    try {
      final messaging = FirebaseMessaging.instance;

      // Solicitar permisos pero no esperar por la respuesta
      unawaited(
        messaging
            .requestPermission(alert: true, badge: true, sound: true)
            .catchError(
              (e) => debugPrint('Error en permisos de mensajería: $e'),
            ),
      );

      // Configurar manejo de mensajes en segundo plano
      FirebaseMessaging.onBackgroundMessage(
        _firebaseMessagingBackgroundHandler,
      );

      // Reducir el uso de datos configurando el tamaño máximo de mensaje
      await messaging.setAutoInitEnabled(false);
    } catch (e) {
      debugPrint('Error inicializando Firebase Messaging: $e');
    }
  }

  static Future<void> _firebaseMessagingBackgroundHandler(
    dynamic message,
  ) async {
    // Manejar mensajes en segundo plano
    debugPrint('Handling background message: ${message.messageId}');
  }

  // Verificar estado de inicialización
  static bool get isCoreInitialized => _coreInitialized;
  static bool get areServicesInitialized => _servicesInitialized;
}
