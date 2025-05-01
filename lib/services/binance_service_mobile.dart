import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:flutter/foundation.dart';
import '../models/crypto.dart';
import '../models/candle_data.dart';
import 'binance_service_interface.dart';

class BinanceServiceMobile implements BinanceServiceInterface {
  static const String _restApiBaseUrl = 'https://api.binance.com/api/v3';
  static const String _websocketBaseUrl = 'wss://stream.binance.com:9443/ws';

  // Cache para símbolos y datos
  final Map<String, String> _symbolMapping = {};
  final Map<String, StreamController<Crypto>> _priceStreamControllers = {};
  final Map<String, WebSocketChannel> _priceWebSockets = {};

  // Para WebSocket global de todas las criptomonedas
  WebSocketChannel? _globalWebSocket;
  final StreamController<Map<String, Crypto>> _globalPriceController =
      StreamController<Map<String, Crypto>>.broadcast();
  bool _globalStreamActive = false;
  bool _isReconnecting = false;

  // Almacena las últimas cotizaciones de todas las criptomonedas
  final Map<String, Crypto> _latestPrices = {};

  // Stream con las actualizaciones de todas las criptomonedas
  @override
  Stream<Map<String, Crypto>> get allPriceUpdates =>
      _globalPriceController.stream;

  // Singleton pattern
  static final BinanceServiceMobile _instance =
      BinanceServiceMobile._internal();
  factory BinanceServiceMobile() => _instance;
  BinanceServiceMobile._internal();

  @override
  Future<List<Crypto>> getTopCryptos({int count = 100}) async {
    try {
      final priceResponse = await http.get(
        Uri.parse('$_restApiBaseUrl/ticker/24hr'),
      );

      if (priceResponse.statusCode != 200) {
        throw Exception(
          'Error al obtener precios de Binance: ${priceResponse.statusCode}',
        );
      }

      final List<dynamic> prices = json.decode(priceResponse.body);
      return _processTickerData(prices, count);
    } catch (e) {
      debugPrint('Error obteniendo datos de Binance: $e');
      rethrow;
    }
  }

  List<Crypto> _processTickerData(List<dynamic> prices, int count) {
    final List<Crypto> cryptos = [];

    for (var price in prices) {
      final symbol = price['symbol'];
      if (!symbol.toString().endsWith('USDT')) continue;

      final baseSymbol = symbol.toString().replaceAll('USDT', '');
      final currentPrice =
          double.tryParse(price['lastPrice'].toString()) ?? 0.0;
      final priceChangePercentage =
          double.tryParse(price['priceChangePercent'].toString()) ?? 0.0;

      cryptos.add(
        Crypto(
          id: baseSymbol.toLowerCase(),
          name: baseSymbol,
          symbol: baseSymbol,
          currentPrice: currentPrice,
          priceChangePercentage24h: priceChangePercentage,
          image: '',
        ),
      );
    }

    // Ordenar y limitar resultados
    cryptos.sort((a, b) {
      final volumeA =
          prices.firstWhere(
            (p) => p['symbol'] == '${a.symbol}USDT',
            orElse: () => {'quoteVolume': '0'},
          )['quoteVolume'];
      final volumeB =
          prices.firstWhere(
            (p) => p['symbol'] == '${b.symbol}USDT',
            orElse: () => {'quoteVolume': '0'},
          )['quoteVolume'];

      final vA = double.tryParse(volumeA.toString()) ?? 0.0;
      final vB = double.tryParse(volumeB.toString()) ?? 0.0;
      return vB.compareTo(vA);
    });

    return cryptos.take(count).toList();
  }

  @override
  Future<Crypto> getCryptoDetails(String id) async {
    try {
      // Convertir ID a símbolo de Binance
      final symbol = _getSymbolForId(id);

      final response = await http.get(
        Uri.parse('$_restApiBaseUrl/ticker/24hr?symbol=$symbol'),
      );

      if (response.statusCode != 200) {
        throw Exception(
          'Error al obtener detalles del símbolo: ${response.statusCode}',
        );
      }

      final data = json.decode(response.body);

      // Extraemos el baseAsset del símbolo (quitando USDT)
      final baseAsset = symbol.replaceAll('USDT', '');

      return Crypto(
        id: id,
        name: baseAsset,
        symbol: baseAsset,
        currentPrice: double.tryParse(data['lastPrice'].toString()) ?? 0.0,
        priceChangePercentage24h:
            double.tryParse(data['priceChangePercent'].toString()) ?? 0.0,
        image: '',
      );
    } catch (e) {
      throw Exception('Error obteniendo detalles de criptomoneda: $e');
    }
  }

  @override
  Future<List<CandleData>> getCandlestickData(
    String id,
    String interval,
  ) async {
    try {
      // Convertir ID a símbolo de Binance
      final symbol = _getSymbolForId(id);

      final response = await http.get(
        Uri.parse(
          '$_restApiBaseUrl/klines?symbol=$symbol&interval=$interval&limit=100',
        ),
      );

      if (response.statusCode != 200) {
        throw Exception(
          'Error al obtener datos de velas: ${response.statusCode}',
        );
      }

      final List<dynamic> data = json.decode(response.body);

      return data.map((candle) {
        return CandleData(
          timestamp: candle[0],
          open: double.parse(candle[1]),
          high: double.parse(candle[2]),
          low: double.parse(candle[3]),
          close: double.parse(candle[4]),
          volume: double.parse(candle[5]),
        );
      }).toList();
    } catch (e) {
      throw Exception('Error obteniendo datos de velas: $e');
    }
  }

  @override
  Stream<Crypto> subscribeToPriceUpdates(String id) {
    // Verificar si ya existe un controlador para este ID
    if (!_priceStreamControllers.containsKey(id)) {
      // Crear un nuevo controlador
      final controller = StreamController<Crypto>.broadcast();
      _priceStreamControllers[id] = controller;

      // Convertir ID a símbolo de Binance
      final symbol = _getSymbolForId(id).toLowerCase();

      // Crear conexión WebSocket
      final wsUrl = '$_websocketBaseUrl/$symbol@ticker';
      final channel = WebSocketChannel.connect(Uri.parse(wsUrl));
      _priceWebSockets[id] = channel;

      // Escuchar los mensajes del WebSocket
      channel.stream.listen(
        (message) {
          final data = json.decode(message);

          // Extraer datos relevantes
          final baseAsset = symbol.replaceAll('usdt', '');
          final currentPrice = double.tryParse(data['c']) ?? 0.0;
          final priceChangePercentage = double.tryParse(data['P']) ?? 0.0;

          // Crear objeto Crypto con los datos actualizados
          final crypto = Crypto(
            id: id,
            name: baseAsset.toUpperCase(),
            symbol: baseAsset.toUpperCase(),
            currentPrice: currentPrice,
            priceChangePercentage24h: priceChangePercentage,
            image: '',
          );

          // Enviar el objeto al stream
          controller.add(crypto);
        },
        onError: (error) {
          controller.addError(error);
        },
        onDone: () {
          // Reconectar en caso de desconexión
          _reconnectWebSocket(id);
        },
      );
    }

    return _priceStreamControllers[id]!.stream;
  }

  @override
  void unsubscribeFromPriceUpdates(String id) {
    if (_priceWebSockets.containsKey(id)) {
      _priceWebSockets[id]!.sink.close();
      _priceWebSockets.remove(id);
    }

    if (_priceStreamControllers.containsKey(id)) {
      _priceStreamControllers[id]!.close();
      _priceStreamControllers.remove(id);
    }
  }

  @override
  void subscribeToAllPriceUpdates() {
    // Evitar múltiples suscripciones
    if (_globalStreamActive || _isReconnecting) return;

    try {
      // Usar websocket con multiplexación '@bookTicker'
      final wsUrl = '$_websocketBaseUrl/!ticker@arr';
      _globalWebSocket = WebSocketChannel.connect(Uri.parse(wsUrl));
      _globalStreamActive = true;

      _globalWebSocket!.stream.listen(
        (message) {
          if (!_globalStreamActive) {
            return; // Ignorar mensajes si no está activo
          }

          final data = json.decode(message);
          final updatedPrices = <String, Crypto>{};

          if (data is List) {
            for (final ticker in data) {
              final symbol = ticker['s'];

              // Solo nos interesan pares USDT
              if (symbol.endsWith('USDT')) {
                final baseSymbol = symbol.replaceAll('USDT', '');
                final id = baseSymbol.toLowerCase();
                final price = double.tryParse(ticker['c']) ?? 0.0;
                final change = double.tryParse(ticker['P']) ?? 0.0;

                // Crear objeto Crypto con los datos actualizados
                final crypto = Crypto(
                  id: id,
                  name: baseSymbol,
                  symbol: baseSymbol,
                  currentPrice: price,
                  priceChangePercentage24h: change,
                  image: '',
                );

                // Actualizar el mapa de precios y notificar al stream
                _latestPrices[id] = crypto;
                updatedPrices[id] = crypto;
              }
            }

            // Notificar a los listeners sobre todos los cambios de precio
            if (updatedPrices.isNotEmpty && !_globalPriceController.isClosed) {
              _globalPriceController.add(
                Map<String, Crypto>.from(_latestPrices),
              );
            }
          }
        },
        onError: (e) {
          debugPrint('Error en WebSocket global: $e');
          // Reconectar después de un tiempo
          _reconnectGlobalWebSocket();
        },
        onDone: () {
          _reconnectGlobalWebSocket();
        },
      );
    } catch (e) {
      debugPrint('Error al iniciar WebSocket global: $e');
      _globalStreamActive = false;
    }
  }

  @override
  void unsubscribeFromAllPriceUpdates() {
    _globalStreamActive = false;
    if (_globalWebSocket != null) {
      _globalWebSocket!.sink.close();
      _globalWebSocket = null;
      _latestPrices.clear();
    }
  }

  void _reconnectGlobalWebSocket() {
    if (_isReconnecting) return;

    _isReconnecting = true;
    unsubscribeFromAllPriceUpdates();

    Future.delayed(Duration(seconds: 3), () {
      _isReconnecting = false;
      subscribeToAllPriceUpdates();
    });
  }

  void _reconnectWebSocket(String id) {
    if (_priceWebSockets.containsKey(id)) {
      unsubscribeFromPriceUpdates(id);
      subscribeToPriceUpdates(id);
    }
  }

  // Obtener símbolo Binance a partir del ID
  String _getSymbolForId(String id) {
    // Si ya tenemos el mapeo, lo usamos
    if (_symbolMapping.containsKey(id.toLowerCase())) {
      return _symbolMapping[id.toLowerCase()]!;
    }

    // De lo contrario, hacemos una suposición básica (ID + USDT)
    return '${id.toUpperCase()}USDT';
  }

  @override
  Crypto? getLatestPrice(String id) {
    return _latestPrices[id];
  }

  @override
  void dispose() {
    // Cancelar todas las suscripciones individuales
    for (final id in _priceWebSockets.keys.toList()) {
      unsubscribeFromPriceUpdates(id);
    }

    // Cerrar suscripción global
    unsubscribeFromAllPriceUpdates();
    _globalPriceController.close();
  }
}
