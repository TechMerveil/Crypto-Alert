import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/crypto.dart';

class CacheService {
  static const String _cryptoCacheKey = 'crypto_cache';
  static const String _lastUpdateKey = 'last_update';
  static const Duration _cacheDuration = Duration(minutes: 30);

  // Guardar datos en caché
  Future<void> cacheCryptoData(List<Crypto> cryptos) async {
    final prefs = await SharedPreferences.getInstance();
    final String cryptosJson = json.encode(
      cryptos.map((crypto) => crypto.toJson()).toList(),
    );

    await prefs.setString(_cryptoCacheKey, cryptosJson);
    await prefs.setInt(_lastUpdateKey, DateTime.now().millisecondsSinceEpoch);
  }

  // Obtener datos de la caché
  Future<List<Crypto>?> getCachedCryptoData() async {
    final prefs = await SharedPreferences.getInstance();
    final String? cryptosJson = prefs.getString(_cryptoCacheKey);

    if (cryptosJson == null) {
      return null;
    }

    List<dynamic> cryptosList = json.decode(cryptosJson);
    return cryptosList.map((json) => Crypto.fromJson(json)).toList();
  }

  // Verificar si la caché está actualizada
  Future<bool> isCacheValid() async {
    final prefs = await SharedPreferences.getInstance();
    final int? lastUpdate = prefs.getInt(_lastUpdateKey);

    if (lastUpdate == null) {
      return false;
    }

    final lastUpdateTime = DateTime.fromMillisecondsSinceEpoch(lastUpdate);
    final now = DateTime.now();

    return now.difference(lastUpdateTime) < _cacheDuration;
  }

  // Obtener cuándo se actualizó por última vez
  Future<DateTime?> getLastUpdateTime() async {
    final prefs = await SharedPreferences.getInstance();
    final int? lastUpdate = prefs.getInt(_lastUpdateKey);

    if (lastUpdate == null) {
      return null;
    }

    return DateTime.fromMillisecondsSinceEpoch(lastUpdate);
  }

  // Limpiar la caché
  Future<void> clearCache() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cryptoCacheKey);
    await prefs.remove(_lastUpdateKey);
  }

  // Versión síncrona para uso en isolates (simulada)
  List<Crypto>? getCachedCryptoDataSync() {
    try {
      // Esto es una simulación ya que SharedPreferences no tiene método síncrono
      // En un caso real, se usaría otra forma de almacenamiento con acceso síncrono
      return []; // Devolvemos lista vacía como fallback
    } catch (e) {
      return null;
    }
  }
}
