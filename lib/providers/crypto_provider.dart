import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../models/crypto.dart';
import '../models/candle_data.dart';
import '../models/user_preferences.dart';
import '../services/binance_service.dart';
import '../services/alert_service.dart';
import '../services/cache_service.dart';

// Definimos unawaited ya que lo removimos de la importación
void unawaited(Future<void> future) {}

class CryptoProvider with ChangeNotifier {
  final BinanceService _binanceService = BinanceService();
  final AlertService _alertService = AlertService();
  final CacheService _cacheService = CacheService();
  final Connectivity _connectivity = Connectivity();

  List<Crypto> _cryptos = [];
  final List<Crypto> _cachedCryptos = [];
  bool _isLoading = false;
  String _error = '';
  bool _isOfflineMode = false;
  DateTime? _lastUpdate;
  StreamSubscription? _connectivitySubscription;

  // Para WebSocket global
  StreamSubscription? _globalPriceSubscription;
  bool _globalUpdatesEnabled = true;

  // Para manejo de actualizaciones en tiempo real
  final Map<String, StreamSubscription> _priceSubscriptions = {};

  // Para compatibilidad con el modo de bajo consumo
  bool _lowPowerMode = false;

  // Para los datos de las velas (candlestick)
  List<CandleData> _candleData = [];
  bool _isLoadingCandles = false;
  String _candleError = '';
  String _currentInterval = '1h';

  // Banderas para carga diferida
  bool _initialDataLoaded = false;
  bool _alertSystemInitialized = false;

  List<Crypto> get cryptos => _cryptos;
  bool get isLoading => _isLoading;
  String get error => _error;
  bool get isOfflineMode => _isOfflineMode;
  DateTime? get lastUpdate => _lastUpdate;
  bool get lowPowerMode => _lowPowerMode;
  bool get globalUpdatesEnabled => _globalUpdatesEnabled;

  // Getters para datos de velas
  List<CandleData> get candleData => _candleData;
  bool get isLoadingCandles => _isLoadingCandles;
  String get candleError => _candleError;
  String get currentInterval => _currentInterval;

  CryptoProvider() {
    // Cargar inmediatamente los datos de caché para tener algo que mostrar rápido
    _loadFromCacheQuickly();

    // Verificar conectividad inicial
    _checkConnectivity();

    // Iniciar carga de datos en orden de prioridad
    _initializeWithPriority();
  }

  // Nueva función para inicializar en orden de prioridad
  Future<void> _initializeWithPriority() async {
    // Cargar caché inmediatamente en un aislado (isolate)
    await compute(_loadCacheInBackground, null);

    // Establecer un temporizador para desbloquear UI si la API tarda
    Timer(const Duration(milliseconds: 300), () {
      if (!_initialDataLoaded) {
        _cryptos = _cachedCryptos;
        _isLoading = false;
        _initialDataLoaded = true;
        notifyListeners();
      }
    });

    // Mostrar indicador visual de carga en la lista mientras se actualiza
    _isLoading = true;
    notifyListeners();

    // Realizar llamada API en segundo plano
    unawaited(
      _fetchBinanceData().then((_) {
        _isLoading = false;
        notifyListeners();

        // Una vez que tenemos datos iniciales, activar el WebSocket global
        _setupGlobalPriceUpdates();
      }),
    );

    // Iniciar escucha de cambios de conectividad
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      _updateConnectionStatus,
    );
  }

  // Configurar actualizaciones globales de precios
  void _setupGlobalPriceUpdates() {
    // No activar en modo offline o bajo consumo
    if (_isOfflineMode || _lowPowerMode || !_globalUpdatesEnabled) return;

    // Cancelar suscripción anterior si existe
    _globalPriceSubscription?.cancel();

    // Iniciar WebSocket global
    _binanceService.subscribeToAllPriceUpdates();

    // Suscribirse al stream de actualizaciones
    _globalPriceSubscription = _binanceService.allPriceUpdates.listen(
      (pricesMap) {
        bool needsUpdate = false;

        // Actualizar los precios en nuestra lista local
        for (var i = 0; i < _cryptos.length; i++) {
          final id = _cryptos[i].id;
          if (pricesMap.containsKey(id)) {
            // Actualizar la criptomoneda con el nuevo precio
            _cryptos[i] = pricesMap[id]!;
            needsUpdate = true;

            // Verificar alertas con el nuevo precio
            _alertService.checkAlertForCrypto(pricesMap[id]!);
          }
        }

        // Notificar a la UI solo si hubo cambios
        if (needsUpdate) {
          notifyListeners();
        }
      },
      onError: (error) {
        debugPrint('Error en suscripción global: $error');
      },
    );
  }

  // Activar/desactivar actualizaciones globales en tiempo real
  void toggleGlobalUpdates(bool enabled) {
    _globalUpdatesEnabled = enabled;

    if (enabled && !_isOfflineMode && !_lowPowerMode) {
      _setupGlobalPriceUpdates();
    } else {
      // Cancelar suscripción
      _globalPriceSubscription?.cancel();
      _globalPriceSubscription = null;
      _binanceService.unsubscribeFromAllPriceUpdates();
    }

    notifyListeners();
  }

  // Carga rápida de caché sin notificar para tener datos iniciales
  Future<void> _loadFromCacheQuickly() async {
    try {
      final cachedData = await _cacheService.getCachedCryptoData();
      if (cachedData != null && cachedData.isNotEmpty) {
        _cryptos = cachedData;
        _lastUpdate = await _cacheService.getLastUpdateTime();
        // Notificamos para refrescar la UI rápidamente
        notifyListeners();
      }
    } catch (e) {
      // Ignoramos errores aquí para no bloquear el arranque
      debugPrint('Error en carga rápida de caché: $e');
    }
  }

  // Inicializa el sistema de alertas (diferido)
  Future<void> _initializeAlertSystem() async {
    if (_alertSystemInitialized) return;

    try {
      await _alertService.initializeAlertService();

      // Solo verificamos alertas si ya tenemos datos de crypto
      if (_cryptos.isNotEmpty) {
        _alertService.checkAlerts(_cryptos);
      }

      _alertSystemInitialized = true;
    } catch (e) {
      debugPrint('Error inicializando sistema de alertas: $e');
    }
  }

  // Método para alternar el modo de bajo consumo
  void toggleLowPowerMode(bool value) {
    _lowPowerMode = value;

    // Cuando se activa el modo de bajo consumo, cancelamos las suscripciones WebSocket
    // actuales para evitar consumo excesivo de datos
    if (_lowPowerMode) {
      // Cancelar todas las suscripciones WebSocket para ahorrar datos
      for (final id in _priceSubscriptions.keys.toList()) {
        unsubscribeFromCryptoUpdates(id);
      }

      // Cancelar también la suscripción global
      _globalPriceSubscription?.cancel();
      _globalPriceSubscription = null;
      _binanceService.unsubscribeFromAllPriceUpdates();
    } else if (_globalUpdatesEnabled) {
      // Si no estamos en modo bajo consumo, reactivar actualizaciones globales
      _setupGlobalPriceUpdates();
    }

    notifyListeners();
  }

  // Verificar estado de la conectividad
  Future<void> _checkConnectivity() async {
    try {
      var connectivityResult = await _connectivity.checkConnectivity();
      _updateConnectionStatus(connectivityResult);
    } catch (e) {
      debugPrint('Error checking connectivity: $e');
      _isOfflineMode = true;
    }
  }

  // Actualizar el estado basado en conectividad
  void _updateConnectionStatus(ConnectivityResult result) {
    _isOfflineMode = (result == ConnectivityResult.none);

    // Si recuperamos la conexión, intentar actualizar los datos
    if (!_isOfflineMode) {
      fetchCryptos();
    }

    notifyListeners();
  }

  @override
  void dispose() {
    // Cancelar todas las suscripciones individuales
    for (final subscription in _priceSubscriptions.values) {
      subscription.cancel();
    }
    _priceSubscriptions.clear();

    // Cancelar suscripción global
    _globalPriceSubscription?.cancel();

    // Liberar recursos en BinanceService
    _binanceService.dispose();

    _connectivitySubscription?.cancel();
    super.dispose();
  }

  Future<void> fetchCryptos() async {
    // Evitar múltiples llamadas simultáneas si estamos cargando
    if (_isLoading) return;

    _isLoading = true;
    _error = '';
    notifyListeners();

    try {
      if (_isOfflineMode) {
        await _loadFromCache();
      } else {
        await _loadFromNetwork();
      }
    } catch (e) {
      _error = e.toString();
      // Si hay un error en la red, intentar cargar desde la caché
      if (!_isOfflineMode) {
        await _loadFromCache();
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Cargar datos desde la red
  Future<void> _loadFromNetwork() async {
    try {
      final cryptos = await _binanceService.getTopCryptos();
      _cryptos = cryptos;
      _lastUpdate = DateTime.now();

      // Guardar en caché para uso offline
      await _cacheService.cacheCryptoData(cryptos);

      // Verificar alertas
      _alertService.checkAlerts(_cryptos);
    } catch (e) {
      throw Exception('Error cargando datos: $e');
    }
  }

  // Cargar datos desde la caché
  Future<void> _loadFromCache() async {
    try {
      final cachedData = await _cacheService.getCachedCryptoData();
      if (cachedData != null && cachedData.isNotEmpty) {
        _cryptos = cachedData;
        _lastUpdate = await _cacheService.getLastUpdateTime();

        // Verificar alertas incluso en modo offline
        _alertService.checkAlerts(_cryptos);
      } else if (_cryptos.isEmpty) {
        throw Exception('No hay datos en caché disponibles');
      }
    } catch (e) {
      throw Exception('Error cargando datos en caché: $e');
    }
  }

  // Forzar una actualización manual con patrón de UI responsiva
  Future<void> refreshData() async {
    if (_isOfflineMode) {
      _error = 'No puedes actualizar en modo offline';
      notifyListeners();
      return;
    }

    // Si ya tenemos actualizaciones en tiempo real activas, solo mostrar el indicador de refresh
    // sin hacer una recarga completa desde la API
    if (_globalUpdatesEnabled &&
        !_lowPowerMode &&
        _globalPriceSubscription != null) {
      // Simulamos el efecto visual de actualización para UX
      _isLoading = true;
      notifyListeners();

      // Esperar tiempo breve para mostrar el indicador y luego desactivar
      await Future.delayed(const Duration(milliseconds: 500));
      _isLoading = false;
      _lastUpdate = DateTime.now();
      notifyListeners();
      return;
    }

    // 1. Mostrar indicador de "actualización en curso" inmediatamente
    _isLoading = true;
    notifyListeners();

    // 2. Actualizar primero la UI con datos en caché recientes
    try {
      await _loadFromCache();
      // Mostrar UI fresca inmediatamente, aunque sea con datos de caché
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      // Ignorar errores de caché, continuamos con la actualización de red
      debugPrint('Error al cargar caché durante refresh: $e');
    }

    // 3. Empezar carga de datos frescos en segundo plano
    unawaited(
      _binanceService
          .getTopCryptos()
          .then((freshCryptos) {
            // Procesar actualizaciones parciales mientras se reciben datos
            if (freshCryptos.isNotEmpty) {
              _cryptos = freshCryptos;
              _lastUpdate = DateTime.now();

              // Guardar en caché para uso offline
              _cacheService.cacheCryptoData(freshCryptos);

              // Verificar alertas con datos nuevos
              _alertService.checkAlerts(_cryptos);

              // Notificar que tenemos datos frescos
              notifyListeners();
            }
          })
          .catchError((e) {
            _error = 'Actualización en segundo plano: ${e.toString()}';
            notifyListeners();
          }),
    );

    // 4. Desbloquear UI después de tiempo máximo de espera
    // aunque la operación de fondo continúe
    await Future.delayed(const Duration(milliseconds: 300));

    // Si la UI sigue en estado de carga (no se actualizó desde la caché)
    if (_isLoading) {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Obtener criptomonedas ordenadas según las preferencias del usuario
  List<Crypto> getSortedCryptos(CryptoSortOption sortOption) {
    final sortedCryptos = List<Crypto>.from(_cryptos);

    switch (sortOption) {
      case CryptoSortOption.marketCap:
        // Mantenemos el orden original que viene de la API
        break;
      case CryptoSortOption.priceHighToLow:
        sortedCryptos.sort((a, b) => b.currentPrice.compareTo(a.currentPrice));
        break;
      case CryptoSortOption.priceLowToHigh:
        sortedCryptos.sort((a, b) => a.currentPrice.compareTo(b.currentPrice));
        break;
      case CryptoSortOption.name:
        sortedCryptos.sort((a, b) => a.name.compareTo(b.name));
        break;
      case CryptoSortOption.change24h:
        sortedCryptos.sort(
          (a, b) =>
              b.priceChangePercentage24h.compareTo(a.priceChangePercentage24h),
        );
        break;
    }

    return sortedCryptos;
  }

  // Obtener criptomonedas favoritas
  List<Crypto> getFavoriteCryptos(List<String> favoriteCryptoIds) {
    if (favoriteCryptoIds.isEmpty) {
      return [];
    }

    return _cryptos
        .where((crypto) => favoriteCryptoIds.contains(crypto.id))
        .toList();
  }

  // Obtener detalles de una criptomoneda específica
  Future<Crypto?> getCryptoById(String id) async {
    try {
      // Primero buscar en la lista existente
      final crypto = _cryptos.firstWhere(
        (c) => c.id == id,
        orElse:
            () => Crypto(
              id: '',
              name: '',
              symbol: '',
              currentPrice: 0.0,
              priceChangePercentage24h: 0.0,
              image: '',
            ),
      );

      if (crypto.id.isNotEmpty) {
        return crypto;
      }

      // Si no estamos en modo offline y no se encuentra, buscar en la API
      if (!_isOfflineMode) {
        return await _binanceService.getCryptoDetails(id);
      }

      return null;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  // Nuevo método: Suscribirse a actualizaciones en tiempo real de una criptomoneda
  void subscribeToCryptoUpdates(String id) {
    // Evitar suscripciones duplicadas
    if (_priceSubscriptions.containsKey(id)) {
      return;
    }

    // Suscribirse al stream de la criptomoneda
    _priceSubscriptions[id] = _binanceService
        .subscribeToPriceUpdates(id)
        .listen(
          (updatedCrypto) {
            // Actualizar la criptomoneda en la lista
            final index = _cryptos.indexWhere((c) => c.id == id);
            if (index >= 0) {
              _cryptos[index] = updatedCrypto;
              notifyListeners();

              // Verificar alertas con el precio actualizado
              _alertService.checkAlertForCrypto(updatedCrypto);
            }
          },
          onError: (error) {
            debugPrint('Error en la suscripción WebSocket: $error');
          },
        );
  }

  // Cancelar suscripción
  void unsubscribeFromCryptoUpdates(String id) {
    if (_priceSubscriptions.containsKey(id)) {
      _priceSubscriptions[id]!.cancel();
      _priceSubscriptions.remove(id);
      _binanceService.unsubscribeFromPriceUpdates(id);
    }
  }

  // Obtener datos de velas para una criptomoneda
  Future<void> fetchCandleData(String id, {String? interval}) async {
    // Actualizar el intervalo si se proporciona uno nuevo
    if (interval != null) {
      _currentInterval = interval;
    }

    // Evitar múltiples cargas simultáneas
    if (_isLoadingCandles) return;

    _isLoadingCandles = true;
    _candleError = '';
    notifyListeners();

    try {
      _candleData = await _binanceService.getCandlestickData(
        id,
        _currentInterval,
      );
      _isLoadingCandles = false;
      notifyListeners();
    } catch (e) {
      _candleError = e.toString();
      _isLoadingCandles = false;
      notifyListeners();
    }
  }

  // Actualizar los datos de velas manualmente
  void updateCandleData(List<CandleData> candles) {
    _candleData = candles;
    notifyListeners();
  }

  // Método para cargar la caché en un isolate separado
  static List<Crypto> _loadCacheInBackground(_) {
    // Esta función se ejecuta en un isolate separado
    // En un caso real, debería comunicarse con el almacenamiento local
    try {
      final cacheService = CacheService();
      final cachedData = cacheService.getCachedCryptoDataSync();
      return cachedData ?? [];
    } catch (e) {
      return [];
    }
  }

  // Método para realizar la carga desde Binance en segundo plano
  Future<void> _fetchBinanceData() async {
    try {
      final cryptos = await _binanceService.getTopCryptos();
      _cryptos = cryptos;
      _lastUpdate = DateTime.now();
      _initialDataLoaded = true;

      // Guardar en caché para uso offline
      await _cacheService.cacheCryptoData(cryptos);

      // Verificar alertas
      await _initializeAlertSystem();
      _alertService.checkAlerts(_cryptos);
    } catch (e) {
      _error = e.toString();
      debugPrint('Error cargando datos de Binance: $e');
    }
  }
}
