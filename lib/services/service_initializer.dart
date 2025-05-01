import 'package:flutter/foundation.dart';
import 'dart:async';
import 'firebase_initializer.dart';
import 'image_optimizer.dart';
import 'cache_service.dart';

class ServiceInitializer {
  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;

    try {
      // 1. Inicializar servicios críticos primero
      await CacheService.init();
      ImageOptimizer.initialize();

      // 2. Inicializar Firebase Core (mínimo necesario)
      await FirebaseInitializer.initializeCore();

      // 3. Inicializar servicios no críticos en segundo plano
      _initializeBackgroundServices();

      _initialized = true;
    } catch (e) {
      debugPrint('Error en inicialización de servicios: $e');
      rethrow;
    }
  }

  static void _initializeBackgroundServices() {
    // Usar microtask para no bloquear el hilo principal
    scheduleMicrotask(() async {
      try {
        // Inicializar servicios adicionales de Firebase
        await FirebaseInitializer.initializeServices();

        // Aquí podemos agregar más inicializaciones no críticas
      } catch (e) {
        debugPrint('Error en inicialización de servicios en segundo plano: $e');
      }
    });
  }

  // Verificar estado de inicialización
  static bool get isInitialized => _initialized;
}
