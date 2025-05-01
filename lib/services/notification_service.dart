import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:just_audio/just_audio.dart';
import 'package:audio_session/audio_session.dart';
import 'package:flutter_ringtone_player/flutter_ringtone_player.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  // Audio player para sonidos de alerta
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _audioInitialized = false;

  NotificationService._internal();

  Future<void> init() async {
    try {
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
      await flutterLocalNotificationsPlugin.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          debugPrint('Notification clicked: ${response.payload}');
        },
      );

      // Verificar permisos en iOS
      if (!kIsWeb) {
        final bool? granted = await flutterLocalNotificationsPlugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >()
            ?.requestPermissions(alert: true, badge: true, sound: true);
        debugPrint('iOS notification permissions granted: $granted');
      }

      // Inicializar audio session para reproducción de sonidos críticos
      await _initAudioSession();

      debugPrint('Notification service initialized successfully');
    } catch (e) {
      debugPrint('Error initializing notification service: $e');
    }
  }

  /// Inicializa la sesión de audio para prioridad máxima
  Future<void> _initAudioSession() async {
    try {
      if (!kIsWeb) {
        final session = await AudioSession.instance;
        // Configurar la sesión de audio para permitir la reproducción incluso en modo silencio
        await session.configure(
          AudioSessionConfiguration(
            avAudioSessionCategory: AVAudioSessionCategory.playback,
            avAudioSessionCategoryOptions:
                AVAudioSessionCategoryOptions.mixWithOthers,
            avAudioSessionMode: AVAudioSessionMode.defaultMode,
            androidAudioAttributes: AndroidAudioAttributes(
              contentType: AndroidAudioContentType.sonification,
              usage: AndroidAudioUsage.alarm,
              // Flags para ignorar el modo silencio
              flags: AndroidAudioFlags.audibilityEnforced,
            ),
            androidAudioFocusGainType: AndroidAudioFocusGainType.gain,
          ),
        );

        _audioInitialized = true;
        debugPrint('Audio session configured for critical alerts');
      }
    } catch (e) {
      debugPrint('Error initializing audio session: $e');
    }
  }

  Future<void> showPriceAlertNotification({
    required String title,
    required String body,
    int id = 0,
  }) async {
    try {
      debugPrint('Attempting to show notification: $title - $body');

      const AndroidNotificationDetails androidPlatformChannelSpecifics =
          AndroidNotificationDetails(
            'price_alerts_channel',
            'Price Alerts',
            channelDescription: 'Notifications for crypto price alerts',
            importance: Importance.high,
            priority: Priority.high,
            playSound: true,
            enableVibration: true,
            enableLights: true,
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

      await flutterLocalNotificationsPlugin.show(
        id,
        title,
        body,
        platformChannelSpecifics,
      );

      // Reproducir sonido de alerta con modo crítico (funciona en modo silencio)
      await playAlertSound();

      debugPrint('Notification displayed successfully');

      // Fallback para web o si el plugin de notificaciones falla
      if (kIsWeb) {
        // Imprimir en consola como fallback para web
        if (kDebugMode) {
          debugPrint('==== NOTIFICATION ALERT ====');
          debugPrint('TITLE: $title');
          debugPrint('BODY: $body');
          debugPrint('===========================');
        }
      }
    } catch (e) {
      debugPrint('Error showing notification: $e');
      // Fallback - imprimir en consola para debug
      if (kDebugMode) {
        debugPrint('==== NOTIFICATION ERROR ====');
        debugPrint('Failed to show notification: $title - $body');
        debugPrint('Error: $e');
        debugPrint('===========================');
      }
    }
  }

  /// Reproduce un sonido de alerta con modo crítico que funciona incluso en modo silencio
  Future<void> playAlertSound() async {
    try {
      if (kIsWeb) return;

      if (Platform.isAndroid) {
        // En Android, usar FlutterRingtonePlayer para alertas que ignoran el modo silencio
        FlutterRingtonePlayer().playAlarm(
          looping: true, // Reproducir en bucle
          volume: 0.8,
          asAlarm: true,
        );

        // No detenemos el sonido automáticamente, se detendrá cuando el usuario lo cancele
      } else if (Platform.isIOS) {
        if (_audioInitialized) {
          // En iOS, usar just_audio con la sesión configurada para bypass de silencio
          try {
            await _audioPlayer.setAsset('assets/sounds/alert_sound.mp3');
            await _audioPlayer.setLoopMode(LoopMode.all); // Reproducir en bucle
            await _audioPlayer.play();

            // No detenemos el sonido automáticamente, se detendrá cuando el usuario lo cancele
          } catch (audioError) {
            debugPrint(
              'Error playing custom sound: $audioError, falling back to system sound',
            );
            await FlutterRingtonePlayer().playAlarm(
              looping: true, // Reproducir en bucle
              volume: 0.8,
              asAlarm: true,
            );
          }
        } else {
          // Fallback al sonido de notificación del sistema
          await FlutterRingtonePlayer().playAlarm(
            looping: true, // Reproducir en bucle
            volume: 0.8,
            asAlarm: true,
          );
        }
      }
    } catch (e) {
      debugPrint('Error playing alert sound: $e');
    }
  }

  /// Detiene el sonido de alerta
  Future<void> stopAlertSound() async {
    try {
      if (kIsWeb) return;

      if (Platform.isAndroid) {
        await FlutterRingtonePlayer().stop();
      } else if (Platform.isIOS) {
        if (_audioInitialized) {
          await _audioPlayer.stop();
        } else {
          await FlutterRingtonePlayer().stop();
        }
      }
    } catch (e) {
      debugPrint('Error stopping alert sound: $e');
    }
  }
}
