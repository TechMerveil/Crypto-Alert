import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Servicio para gestionar la carga y resolución de imágenes
/// de criptomonedas usando principalmente la API de CoinGecko
class ImageService {
  // Singleton
  static final ImageService _instance = ImageService._internal();
  factory ImageService() => _instance;
  ImageService._internal() {
    // Inicialización ligera - solo cargamos la caché desde prefs
    _loadCacheFromPrefs();

    // La actualización del mapeo y precarga se hace en diferido
    Future.delayed(const Duration(seconds: 3), () {
      _deferredInitialization();
    });
  }

  // API endpoints
  static const String _coingeckoApiBaseUrl = 'https://api.coingecko.com/api/v3';

  // Límite de solicitudes por minuto para evitar sobrepasar la API gratuita
  static const int _requestLimit = 10;
  static const int _requestWindowMs = 60000; // 1 minuto
  final List<int> _requestTimestamps = [];

  // Caché en memoria de URLs de imágenes
  final Map<String, String> _logoUrlCache = {};

  // Mapeo de símbolos de Binance a IDs de CoinGecko
  // Este mapeo inicial contiene criptomonedas populares
  final Map<String, String> _binanceToCoinGeckoIdMap = {
    'btc': 'bitcoin',
    'eth': 'ethereum',
    'sol': 'solana',
    'doge': 'dogecoin',
    'bnb': 'binancecoin',
    'xrp': 'ripple',
    'ada': 'cardano',
    'dot': 'polkadot',
    'avax': 'avalanche-2',
    'ltc': 'litecoin',
    'trx': 'tron',
    'link': 'chainlink',
    'uni': 'uniswap',
    'matic': 'matic-network',
    'shib': 'shiba-inu',
    'usdt': 'tether',
    'usdc': 'usd-coin',
    'dai': 'dai',
    'atom': 'cosmos',
    'aave': 'aave',
    'algo': 'algorand',
    'xmr': 'monero',
  };

  // Clave para almacenar la caché en SharedPreferences
  static const String _cacheKey = 'crypto_logo_cache';

  // Tiempo de expiración de la caché (7 días en milisegundos)
  static const int _cacheExpirationTime = 7 * 24 * 60 * 60 * 1000;

  // Última vez que se actualizó la caché
  int _lastCacheUpdate = 0;

  // Inicialización diferida para no bloquear el arranque
  Future<void> _deferredInitialization() async {
    // Si la caché está vacía o ha expirado, iniciar una actualización en segundo plano
    if (_logoUrlCache.isEmpty || _isCacheExpired()) {
      _updateCoinGeckoMapping();
    }
  }

  /// Verifica si la caché ha expirado
  bool _isCacheExpired() {
    final now = DateTime.now().millisecondsSinceEpoch;
    return (now - _lastCacheUpdate) > _cacheExpirationTime;
  }

  /// Carga la caché de logos desde SharedPreferences
  Future<void> _loadCacheFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cacheJson = prefs.getString(_cacheKey);
      if (cacheJson != null) {
        final cacheData = json.decode(cacheJson) as Map<String, dynamic>;

        // Convertir el timestamp de manera segura
        final timestamp = cacheData['timestamp'];
        _lastCacheUpdate = timestamp is int ? timestamp : 0;

        final urlsData = cacheData['urls'];
        if (urlsData is Map<String, dynamic>) {
          urlsData.forEach((key, value) {
            if (value is String) {
              _logoUrlCache[key] = value;
            }
          });
        }
      }
    } catch (e) {
      debugPrint('Error cargando caché de logos: $e');
    }
  }

  /// Guarda la caché de logos en SharedPreferences
  Future<void> _saveCacheToPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cacheData = {
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'urls': _logoUrlCache,
      };
      await prefs.setString(_cacheKey, json.encode(cacheData));
      _lastCacheUpdate = cacheData['timestamp'] as int;
    } catch (e) {
      debugPrint('Error guardando caché de logos: $e');
    }
  }

  /// Actualiza el mapeo de símbolos de Binance a IDs de CoinGecko
  /// y precarga URLs de imágenes para criptomonedas populares
  Future<void> _updateCoinGeckoMapping() async {
    try {
      // Verificar si podemos hacer la solicitud
      if (!_canMakeRequest()) {
        debugPrint('Limite de solicitudes alcanzado. Esperando...');
        return;
      }

      // Registrar la solicitud
      _recordRequest();

      // Obtener lista de criptomonedas de CoinGecko
      final response = await http.get(
        Uri.parse('$_coingeckoApiBaseUrl/coins/list'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> coins = json.decode(response.body) as List<dynamic>;

        // Actualizar el mapeo basado en la lista de monedas
        for (final coin in coins) {
          if (coin is Map<String, dynamic>) {
            final String symbol = coin['symbol'].toString().toLowerCase();
            final String id = coin['id'].toString();

            // Actualizar mapeo para símbolos que aún no tenemos
            if (!_binanceToCoinGeckoIdMap.containsKey(symbol)) {
              _binanceToCoinGeckoIdMap[symbol] = id;
            }
          }
        }

        // Precargar URLs solo para las criptomonedas más importantes (primeras 20)
        int count = 0;
        for (final entry in _binanceToCoinGeckoIdMap.entries) {
          if (!_logoUrlCache.containsKey(entry.key) && count < 20) {
            await _fetchCryptoLogoUrl(entry.key);
            count++;

            // Esperar brevemente entre solicitudes
            await Future.delayed(const Duration(milliseconds: 300));
          }
        }

        // Guardar la caché actualizada
        await _saveCacheToPrefs();
      }
    } catch (e) {
      debugPrint('Error actualizando mapeo de CoinGecko: $e');
    }
  }

  /// Verifica si podemos hacer una solicitud a la API según el límite
  bool _canMakeRequest() {
    final now = DateTime.now().millisecondsSinceEpoch;

    // Eliminar timestamps antiguos
    _requestTimestamps.removeWhere(
      (timestamp) => now - timestamp > _requestWindowMs,
    );

    // Verificar si estamos dentro del límite
    return _requestTimestamps.length < _requestLimit;
  }

  /// Registra una solicitud a la API
  void _recordRequest() {
    _requestTimestamps.add(DateTime.now().millisecondsSinceEpoch);
  }

  /// Devuelve un widget de imagen para el símbolo de criptomoneda especificado
  Widget getCryptoImage(String symbol, {double size = 32.0}) {
    final symbolLower = symbol.toLowerCase();
    String? imageUrl = _logoUrlCache[symbolLower];

    // Si no está en caché, usar placeholder mientras se busca
    // Solo iniciar la búsqueda si podemos hacer la solicitud
    if (imageUrl == null && _canMakeRequest()) {
      _fetchCryptoLogoUrl(symbolLower).then((_) {
        // No necesitamos hacer nada aquí, la interfaz se actualizará
        // automáticamente cuando la caché se actualice
      });
    }

    return CachedNetworkImage(
      imageUrl: imageUrl ?? '',
      width: size,
      height: size,
      placeholder: (context, url) => _buildInitialAvatar(symbolLower, size),
      errorWidget:
          (context, url, error) => _buildInitialAvatar(symbolLower, size),
    );
  }

  /// Construye un avatar con iniciales para un símbolo de criptomoneda
  Widget _buildInitialAvatar(String symbol, double size) {
    final initials =
        symbol.substring(0, symbol.length > 1 ? 2 : 1).toUpperCase();

    // Usar el hash del símbolo para obtener un color consistente
    final colorIndex = symbol.hashCode % Colors.primaries.length;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.primaries[colorIndex],
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          initials,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: size * 0.4,
          ),
        ),
      ),
    );
  }

  /// Obtiene la URL del logo para un símbolo de criptomoneda
  /// y la almacena en la caché
  Future<String?> _fetchCryptoLogoUrl(String symbol) async {
    final symbolLower = symbol.toLowerCase();

    // Si ya está en la caché, devolver inmediatamente
    if (_logoUrlCache.containsKey(symbolLower)) {
      return _logoUrlCache[symbolLower];
    }

    // Verificar si podemos hacer la solicitud
    if (!_canMakeRequest()) {
      debugPrint(
        'Límite de solicitudes alcanzado para $symbolLower. Esperando...',
      );
      return null;
    }

    try {
      // Obtener el ID de CoinGecko
      String? coinId = _binanceToCoinGeckoIdMap[symbolLower];

      if (coinId != null) {
        // Registrar la solicitud
        _recordRequest();

        // Obtener datos de la moneda, incluyendo la URL de la imagen
        final response = await http.get(
          Uri.parse(
            '$_coingeckoApiBaseUrl/coins/$coinId?localization=false&tickers=false&market_data=false&community_data=false&developer_data=false',
          ),
        );

        if (response.statusCode == 200) {
          final data = json.decode(response.body) as Map<String, dynamic>;

          // Extraer URL de la imagen
          final images = data['image'] as Map<String, dynamic>?;
          final imageUrl = images?['large'] as String?;

          if (imageUrl != null) {
            _logoUrlCache[symbolLower] = imageUrl;

            // Guardar en caché persistente cada vez que encontramos una nueva URL
            _saveCacheToPrefs();

            return imageUrl;
          }
        } else if (response.statusCode == 429) {
          debugPrint('Límite de API de CoinGecko alcanzado. Esperando...');
          return null;
        }
      }

      // Si no se encuentra a través de CoinGecko, intentamos URLs alternativas

      // Para Bitcoin y Ethereum, usar URLs confiables
      if (symbolLower == 'btc') {
        const url = 'https://cryptologos.cc/logos/bitcoin-btc-logo.png';
        _logoUrlCache[symbolLower] = url;
        await _saveCacheToPrefs();
        return url;
      } else if (symbolLower == 'eth') {
        const url = 'https://cryptologos.cc/logos/ethereum-eth-logo.png';
        _logoUrlCache[symbolLower] = url;
        await _saveCacheToPrefs();
        return url;
      }

      // Si llegamos aquí, usar URL alternativa de CryptoCompare
      final fallbackUrl =
          'https://www.cryptocompare.com/media/37746251/${symbolLower}.png';

      // Verificar si la URL alternativa es válida sin hacer una solicitud completa
      final isValid = await _isImageUrlValid(fallbackUrl);
      if (isValid) {
        _logoUrlCache[symbolLower] = fallbackUrl;
        await _saveCacheToPrefs();
        return fallbackUrl;
      }

      // Si todo falla, usar URL genérica
      return null;
    } catch (e) {
      debugPrint('Error obteniendo logo para $symbol: $e');
      return null;
    }
  }

  /// Verifica si una URL de imagen es válida
  Future<bool> _isImageUrlValid(String url) async {
    try {
      final response = await http.head(Uri.parse(url));
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (e) {
      return false;
    }
  }

  /// Fuerza una actualización de la caché de imágenes
  Future<void> refreshImageCache() async {
    await _updateCoinGeckoMapping();
  }
}
