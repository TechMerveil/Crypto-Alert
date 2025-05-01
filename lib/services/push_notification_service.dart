import 'dart:async';
import 'dart:convert';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Manejador de mensajes en segundo plano
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
    debugPrint("Manejando notificación en segundo plano: ${message.messageId}");
  } catch (e) {
    debugPrint("Error inicializando Firebase en background handler: $e");
  }
}

class PushNotificationService {
  static final PushNotificationService _instance =
      PushNotificationService._internal();
  factory PushNotificationService() => _instance;
  PushNotificationService._internal();

  FirebaseMessaging? _firebaseMessaging;
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  // Canal para mensajes Android
  AndroidNotificationChannel? channel;

  bool _initialized = false;
  String? _token;

  String? get token => _token;

  // Verifica si Firebase está disponible
  bool get _isFirebaseAvailable {
    return Firebase.apps.isNotEmpty;
  }

  // Método de inicialización
  Future<void> init() async {
    if (_initialized) return;

    // Verificar si Firebase está disponible
    if (!_isFirebaseAvailable) {
      debugPrint(
        'Firebase no está inicializado, PushNotificationService no estará disponible',
      );
      return;
    }

    try {
      _firebaseMessaging = FirebaseMessaging.instance;

      // Registrar handler para mensajes en segundo plano
      FirebaseMessaging.onBackgroundMessage(
        _firebaseMessagingBackgroundHandler,
      );

      if (!kIsWeb) {
        channel = const AndroidNotificationChannel(
          'crypto_alert_channel',
          'Alertas de Criptomonedas',
          description:
              'Notificaciones para alertas de precios de criptomonedas',
          importance: Importance.high,
        );

        // Crear el canal de notificaciones en Android
        await _flutterLocalNotificationsPlugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >()
            ?.createNotificationChannel(channel!);

        // Actualizar configuración de FCM en iOS y Android
        await _firebaseMessaging?.setForegroundNotificationPresentationOptions(
          alert: true,
          badge: true,
          sound: true,
        );
      }

      // Inicializar notificaciones locales
      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      final DarwinInitializationSettings initializationSettingsIOS =
          DarwinInitializationSettings(
            requestAlertPermission: true,
            requestBadgePermission: true,
            requestSoundPermission: true,
          );
      final InitializationSettings initializationSettings =
          InitializationSettings(
            android: initializationSettingsAndroid,
            iOS: initializationSettingsIOS,
          );

      await _flutterLocalNotificationsPlugin.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          // Manejar respuesta a notificación
          debugPrint('Notification clicked: ${response.payload}');
        },
      );

      // Solicitar permisos
      await _requestNotificationPermissions();

      // Obtener token FCM
      await _getToken();

      // Escuchar cambios de token
      _firebaseMessaging?.onTokenRefresh.listen(_updateToken);

      // Configurar manejadores de mensajes
      _setupMessageHandlers();

      _initialized = true;
      debugPrint('Servicio de notificaciones push inicializado correctamente');
    } catch (e) {
      debugPrint('Error en la inicialización de PushNotificationService: $e');
    }
  }

  // Solicitar permisos de notificación
  Future<void> _requestNotificationPermissions() async {
    if (_firebaseMessaging == null) return;

    try {
      NotificationSettings settings = await _firebaseMessaging!
          .requestPermission(
            alert: true,
            announcement: false,
            badge: true,
            carPlay: false,
            criticalAlert: false,
            provisional: false,
            sound: true,
          );

      debugPrint('Permisos de notificación: ${settings.authorizationStatus}');
    } catch (e) {
      debugPrint('Error al solicitar permisos de notificación: $e');
    }
  }

  // Obtener token FCM
  Future<void> _getToken() async {
    if (_firebaseMessaging == null) return;

    try {
      _token = await _firebaseMessaging!.getToken();
      debugPrint('FCM Token: $_token');

      // Guardar token en SharedPreferences
      if (_token != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('fcm_token', _token!);
      }
    } catch (e) {
      debugPrint('Error al obtener FCM token: $e');
      // En desarrollo web, esto fallará a menudo por la falta de un servicio worker válido
      // En producción, asegúrate de que el servicio worker esté configurado correctamente
    }
  }

  // Actualizar token FCM
  Future<void> _updateToken(String token) async {
    try {
      _token = token;
      debugPrint('FCM Token actualizado: $_token');

      // Guardar token actualizado
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('fcm_token', token);
    } catch (e) {
      debugPrint('Error al actualizar FCM token: $e');
    }
  }

  // Configurar manejadores de mensajes
  void _setupMessageHandlers() {
    if (_firebaseMessaging == null) return;

    try {
      // Mensajes recibidos cuando la app está en primer plano
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        debugPrint('Mensaje recibido en primer plano: ${message.messageId}');

        // Mostrar notificación local si hay datos de notificación
        _showLocalNotification(message);
      });

      // Mensajes que se hacen clic cuando la app está en segundo plano pero no cerrada
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        debugPrint('Mensaje abierto desde segundo plano: ${message.messageId}');
        // Navegar a la pantalla correspondiente basado en los datos
        _handleNotificationTap(message.data);
      });

      // Verificar mensaje inicial (cuando la app se abre desde una notificación)
      _firebaseMessaging!.getInitialMessage().then((RemoteMessage? message) {
        if (message != null) {
          debugPrint('Mensaje inicial: ${message.messageId}');
          // Navegar a la pantalla correspondiente
          _handleNotificationTap(message.data);
        }
      });
    } catch (e) {
      debugPrint('Error al configurar los manejadores de mensajes: $e');
    }
  }

  // Mostrar notificación local
  void _showLocalNotification(RemoteMessage message) {
    try {
      RemoteNotification? notification = message.notification;
      AndroidNotification? android = message.notification?.android;

      // Si tenemos notificación y estamos en Android, mostrar notificación local
      if (notification != null &&
          android != null &&
          !kIsWeb &&
          channel != null) {
        _flutterLocalNotificationsPlugin.show(
          notification.hashCode,
          notification.title,
          notification.body,
          NotificationDetails(
            android: AndroidNotificationDetails(
              channel!.id,
              channel!.name,
              channelDescription: channel!.description,
              icon: '@mipmap/ic_launcher',
            ),
            iOS: const DarwinNotificationDetails(),
          ),
          payload: message.data.toString(),
        );
      }
    } catch (e) {
      debugPrint('Error al mostrar notificación local: $e');
    }
  }

  // Manejar tap en notificación
  void _handleNotificationTap(Map<String, dynamic> data) {
    // Aquí deberías implementar la navegación basada en los datos
    // Por ejemplo, si es una alerta de precio, navegar a la pantalla de detalles de crypto
    debugPrint('Datos de notificación: $data');
  }

  // Método para suscribirse a un tema
  Future<bool> subscribeToTopic(String topic) async {
    if (_firebaseMessaging == null) return false;

    try {
      await _firebaseMessaging!.subscribeToTopic(topic);
      debugPrint('Suscrito al tema: $topic');
      return true;
    } catch (e) {
      debugPrint('Error al suscribirse al tema $topic: $e');
      return false;
    }
  }

  // Método para desuscribirse de un tema
  Future<bool> unsubscribeFromTopic(String topic) async {
    if (_firebaseMessaging == null) return false;

    try {
      await _firebaseMessaging!.unsubscribeFromTopic(topic);
      debugPrint('Desuscrito del tema: $topic');
      return true;
    } catch (e) {
      debugPrint('Error al desuscribirse del tema $topic: $e');
      return false;
    }
  }

  // Enviar notificación local (útil para alertas generadas localmente)
  Future<void> showLocalNotification({
    required String title,
    required String body,
    int id = 0,
    String? payload,
    String? cryptoId,
    Function()? onNotificationTap,
  }) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
          'price_alerts_channel',
          'Price Alerts',
          channelDescription: 'Notifications for crypto price alerts',
          importance: Importance.high,
          priority: Priority.high,
        );
    const DarwinNotificationDetails iOSPlatformChannelSpecifics =
        DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        );
    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iOSPlatformChannelSpecifics,
    );

    await _flutterLocalNotificationsPlugin.show(
      id,
      title,
      body,
      platformChannelSpecifics,
      payload:
          payload ?? (cryptoId != null ? '{"cryptoId": "$cryptoId"}' : null),
    );

    // Configurar el callback para cuando se toque la notificación
    if (onNotificationTap != null) {
      _flutterLocalNotificationsPlugin.initialize(
        const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(),
        ),
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          onNotificationTap();
        },
      );
    }
  }
}
