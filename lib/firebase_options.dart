import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Configuración default para Firebase
///
/// IMPORTANTE: En un entorno de producción, debes reemplazar estas claves de Firebase con las
/// obtenidas desde Firebase Console. Estas claves simuladas son solo para fines de desarrollo
/// y no funcionarán con todas las características de Firebase.
///
/// Para obtener tus propias claves:
/// 1. Crea un proyecto en Firebase Console (https://console.firebase.google.com/)
/// 2. Registra tu aplicación en el proyecto
/// 3. Usa FlutterFire CLI para configurar automáticamente tu proyecto Flutter
///    `dart pub global activate flutterfire_cli`
///    `flutterfire configure`
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // NOTA: Estas son configuraciones simuladas con valores ficticios.
  // En una aplicación real, deberías obtener las configuraciones reales
  // usando Firebase CLI o la Firebase Console

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyB97urII0FCuWVsFK_r13Kz4WEPf2JcIl0',
    appId: '1:832410354765:web:4d02e26d31d5bfe4c00804',
    messagingSenderId: '832410354765',
    projectId: 'crypto-alert-6de84',
    authDomain: 'crypto-alert-6de84.firebaseapp.com',
    storageBucket: 'crypto-alert-6de84.firebasestorage.app',
    measurementId: 'G-067M61YPR1',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAyjotCZbkPcFgHjq-K1IuPyesRwpd-XyI',
    appId: '1:832410354765:android:a8f1fabc28d4d3a7c00804',
    messagingSenderId: '832410354765',
    projectId: 'crypto-alert-6de84',
    storageBucket: 'crypto-alert-6de84.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAscLkzVOuE7KrAsm3uEhVxKvfwOD8CdDk',
    appId: '1:832410354765:ios:002f52a7066f1025c00804',
    messagingSenderId: '832410354765',
    projectId: 'crypto-alert-6de84',
    storageBucket: 'crypto-alert-6de84.firebasestorage.app',
    iosBundleId: 'com.example.cryptoAlert',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyAscLkzVOuE7KrAsm3uEhVxKvfwOD8CdDk',
    appId: '1:832410354765:ios:002f52a7066f1025c00804',
    messagingSenderId: '832410354765',
    projectId: 'crypto-alert-6de84',
    storageBucket: 'crypto-alert-6de84.firebasestorage.app',
    iosBundleId: 'com.example.cryptoAlert',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyB97urII0FCuWVsFK_r13Kz4WEPf2JcIl0',
    appId: '1:832410354765:web:02ad45772bb2a7c5c00804',
    messagingSenderId: '832410354765',
    projectId: 'crypto-alert-6de84',
    authDomain: 'crypto-alert-6de84.firebaseapp.com',
    storageBucket: 'crypto-alert-6de84.firebasestorage.app',
    measurementId: 'G-TD9JFGBT34',
  );

}