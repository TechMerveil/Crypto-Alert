import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:flutter/foundation.dart';
import '../models/crypto.dart';
import '../models/candle_data.dart';

class BinanceService {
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
  Stream<Map<String, Crypto>> get allPriceUpdates =>
      _globalPriceController.stream;

  // Singleton pattern
  static final BinanceService _instance = BinanceService._internal();
  factory BinanceService() => _instance;
  BinanceService._internal();

  // Obtener la lista de las principales criptomonedas
  Future<List<Crypto>> getTopCryptos({int count = 100}) async {
    try {
      // Primero obtenemos información del exchange para todos los símbolos
      final response = await http.get(
        Uri.parse('$_restApiBaseUrl/exchangeInfo'),
      );

      if (response.statusCode != 200) {
        throw Exception(
          'Error al obtener información de Binance: ${response.statusCode}',
        );
      }

      final exchangeInfo = json.decode(response.body);
      final List<dynamic> symbols = exchangeInfo['symbols'];

      // Filtramos símbolos que terminan en USDT (pares con USDT)
      final filteredSymbols =
          symbols
              .where((symbol) => symbol['symbol'].toString().endsWith('USDT'))
              .toList();

      // Obtenemos precios para todos los símbolos
      final priceResponse = await http.get(
        Uri.parse('$_restApiBaseUrl/ticker/24hr'),
      );

      if (priceResponse.statusCode != 200) {
        throw Exception(
          'Error al obtener precios de Binance: ${priceResponse.statusCode}',
        );
      }

      final List<dynamic> prices = json.decode(priceResponse.body);

      // Construimos nuestra lista de criptomonedas
      final List<Crypto> cryptos = [];

      // Mapeamos los símbolos para uso futuro
      for (var symbol in filteredSymbols) {
        final baseAsset = symbol['baseAsset'];
        final binanceSymbol = symbol['symbol'];
        _symbolMapping[baseAsset.toLowerCase()] = binanceSymbol;
      }

      // Construimos la lista de criptomonedas con datos de precio
      for (var price in prices) {
        final symbol = price['symbol'];

        // Solo incluimos pares USDT
        if (!symbol.toString().endsWith('USDT')) continue;

        // Encontramos el símbolo base (sin USDT)
        final baseSymbol = symbol.toString().replaceAll('USDT', '');

        // Datos necesarios para crear objeto Crypto
        final currentPrice =
            double.tryParse(price['lastPrice'].toString()) ?? 0.0;
        final priceChangePercentage =
            double.tryParse(price['priceChangePercent'].toString()) ?? 0.0;

        // Construimos el objeto Crypto con URL corregida para el logo
        cryptos.add(
          Crypto(
            id: baseSymbol.toLowerCase(),
            name: baseSymbol,
            symbol: baseSymbol,
            currentPrice: currentPrice,
            priceChangePercentage24h: priceChangePercentage,
            image:
                '', // La URL de la imagen se rellenará en la UI usando el ImageService
          ),
        );
      }

      // Ordenar por market cap (usando volumen como aproximación)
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

        return vB.compareTo(vA); // Orden descendente
      });

      // Limitamos el número de resultados
      return cryptos.take(count).toList();
    } catch (e) {
      throw Exception('Error obteniendo datos de Binance: $e');
    }
  }

  // Obtener detalles de una criptomoneda específica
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
        image:
            '', // La URL de la imagen se rellenará en la UI usando el ImageService
      );
    } catch (e) {
      throw Exception('Error obteniendo detalles de criptomoneda: $e');
    }
  }

  // Obtener datos para gráficos de velas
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

  // Suscribirse a actualizaciones de precio en tiempo real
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
            image:
                '', // La URL de la imagen se rellenará en la UI usando el ImageService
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

  // Cancelar suscripción a actualizaciones de precio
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

  // Obtener símbolo Binance a partir del ID
  String _getSymbolForId(String id) {
    // Si ya tenemos el mapeo, lo usamos
    if (_symbolMapping.containsKey(id.toLowerCase())) {
      return _symbolMapping[id.toLowerCase()]!;
    }

    // De lo contrario, hacemos una suposición básica (ID + USDT)
    return '${id.toUpperCase()}USDT';
  }

  // Reconectar WebSocket en caso de desconexión
  void _reconnectWebSocket(String id) {
    if (_priceWebSockets.containsKey(id)) {
      unsubscribeFromPriceUpdates(id);
      subscribeToPriceUpdates(id);
    }
  }

  // Suscribirse a actualizaciones de todas las criptomonedas en tiempo real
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
          if (!_globalStreamActive)
            return; // Ignorar mensajes si no está activo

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
                  image: '', // La URL se completa en la UI
                );

                // Actualizar el mapa de precios y notificar al stream
                _latestPrices[id] = crypto;
                updatedPrices[id] = crypto;

                // Si existe una suscripción individual para esta cripto,
                // también actualizamos su stream
                if (_priceStreamControllers.containsKey(id) &&
                    !_priceStreamControllers[id]!.isClosed) {
                  _priceStreamControllers[id]!.add(crypto);
                }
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

  // Cancelar suscripción global
  void unsubscribeFromAllPriceUpdates() {
    _globalStreamActive = false;
    if (_globalWebSocket != null) {
      _globalWebSocket!.sink.close();
      _globalWebSocket = null;
      _latestPrices.clear();
    }
  }

  // Reconectar WebSocket global
  void _reconnectGlobalWebSocket() {
    if (_isReconnecting) return;

    _isReconnecting = true;
    unsubscribeFromAllPriceUpdates();

    Future.delayed(Duration(seconds: 3), () {
      _isReconnecting = false;
      subscribeToAllPriceUpdates();
    });
  }

  // Obtener el precio actual de una cripto desde el caché global
  Crypto? getLatestPrice(String id) {
    return _latestPrices[id];
  }

  // Liberar recursos
  void dispose() {
    // Cerrar suscripciones individuales
    for (final id in _priceWebSockets.keys.toList()) {
      unsubscribeFromPriceUpdates(id);
    }

    // Cerrar suscripción global
    unsubscribeFromAllPriceUpdates();
    _globalPriceController.close();
  }
}
