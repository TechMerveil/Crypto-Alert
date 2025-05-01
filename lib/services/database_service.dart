import 'dart:convert';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Servicio que maneja las operaciones de base de datos usando Firebase Realtime Database
/// con soporte para caché local para reducir el uso y mantenerse dentro del plan gratuito
class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  final FirebaseDatabase _database = FirebaseDatabase.instance;
  final String _cachePrefix = 'db_cache_';

  // Tiempo de validez del caché (2 horas)
  final Duration _cacheDuration = const Duration(hours: 2);

  factory DatabaseService() {
    return _instance;
  }

  DatabaseService._internal();

  /// Lee datos de la base de datos con soporte de caché para reducir lecturas
  Future<Map<String, dynamic>?> getData(String path) async {
    try {
      // Intentar leer del caché primero
      final cachedData = await _getCachedData(path);
      if (cachedData != null) {
        debugPrint('Datos recuperados del caché: $path');
        return cachedData;
      }

      // Si no hay caché o expiró, leer de Firebase
      final ref = _database.ref(path);
      final snapshot = await ref.get();

      if (snapshot.exists) {
        final data = snapshot.value as Map<dynamic, dynamic>;
        final Map<String, dynamic> typedData = data.map(
          (key, value) => MapEntry(key.toString(), value),
        );

        // Guardar en caché
        _cacheData(path, typedData);

        return typedData;
      }

      return null;
    } catch (e) {
      debugPrint('Error al leer datos de $path: $e');
      // En caso de error, intentar usar el caché ignorando su validez
      return _getCachedDataIgnoreExpiry(path);
    }
  }

  /// Guarda datos en la base de datos y actualiza el caché
  Future<void> saveData(String path, Map<String, dynamic> data) async {
    try {
      final ref = _database.ref(path);
      await ref.set(data);

      // Actualizar caché
      _cacheData(path, data);
    } catch (e) {
      debugPrint('Error al guardar datos en $path: $e');
      // Guardar localmente de todos modos
      _cacheData(path, data);
      rethrow;
    }
  }

  /// Actualiza parcialmente los datos en la base de datos
  Future<void> updateData(String path, Map<String, dynamic> data) async {
    try {
      final ref = _database.ref(path);
      await ref.update(data);

      // Actualizar caché si existe
      final cachedData = await _getCachedDataIgnoreExpiry(path);
      if (cachedData != null) {
        cachedData.addAll(data);
        _cacheData(path, cachedData);
      }
    } catch (e) {
      debugPrint('Error al actualizar datos en $path: $e');
      rethrow;
    }
  }

  /// Elimina datos de la base de datos y del caché
  Future<void> deleteData(String path) async {
    try {
      final ref = _database.ref(path);
      await ref.remove();

      // Eliminar del caché
      _removeCachedData(path);
    } catch (e) {
      debugPrint('Error al eliminar datos de $path: $e');
      rethrow;
    }
  }

  /// Guarda datos en caché local
  Future<void> _cacheData(String path, Map<String, dynamic> data) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cacheKey = _cachePrefix + path.replaceAll('/', '_');
      final cacheData = {
        'data': data,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      };

      await prefs.setString(cacheKey, jsonEncode(cacheData));
    } catch (e) {
      debugPrint('Error al guardar en caché: $e');
    }
  }

  /// Obtiene datos del caché si son válidos
  Future<Map<String, dynamic>?> _getCachedData(String path) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cacheKey = _cachePrefix + path.replaceAll('/', '_');
      final jsonString = prefs.getString(cacheKey);

      if (jsonString == null) return null;

      final cacheData = jsonDecode(jsonString) as Map<String, dynamic>;
      final timestamp = cacheData['timestamp'] as int;
      final dataAge = DateTime.now().millisecondsSinceEpoch - timestamp;

      // Verificar si el caché es válido
      if (dataAge < _cacheDuration.inMilliseconds) {
        return cacheData['data'] as Map<String, dynamic>;
      }

      return null;
    } catch (e) {
      debugPrint('Error al leer caché: $e');
      return null;
    }
  }

  /// Obtiene datos del caché ignorando si expiró
  Future<Map<String, dynamic>?> _getCachedDataIgnoreExpiry(String path) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cacheKey = _cachePrefix + path.replaceAll('/', '_');
      final jsonString = prefs.getString(cacheKey);

      if (jsonString == null) return null;

      final cacheData = jsonDecode(jsonString) as Map<String, dynamic>;
      return cacheData['data'] as Map<String, dynamic>;
    } catch (e) {
      debugPrint('Error al leer caché: $e');
      return null;
    }
  }

  /// Elimina datos del caché
  Future<void> _removeCachedData(String path) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cacheKey = _cachePrefix + path.replaceAll('/', '_');
      await prefs.remove(cacheKey);
    } catch (e) {
      debugPrint('Error al eliminar caché: $e');
    }
  }

  /// Método para escuchar cambios en tiempo real (usar con precaución para no exceder límites)
  Stream<Map<String, dynamic>?> listenToData(String path) {
    final ref = _database.ref(path);
    return ref.onValue.map((event) {
      if (event.snapshot.exists) {
        final data = event.snapshot.value as Map<dynamic, dynamic>;
        final Map<String, dynamic> typedData = data.map(
          (key, value) => MapEntry(key.toString(), value),
        );

        // Actualizar caché
        _cacheData(path, typedData);

        return typedData;
      }
      return null;
    });
  }
}
