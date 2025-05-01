import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:web_socket_channel/web_socket_channel.dart';
import '../models/crypto.dart';

class KucoinService {
  static const String _restApiBaseUrl = 'https://api.kucoin.com/api/v1';
  static const String _websocketBaseUrl = 'wss://ws-api.kucoin.com/endpoint';

  // Obtener lista de criptomonedas (símbolos disponibles)
  Future<List<Crypto>> getTopCryptos({
    int count = 100,
    String vsCurrency = 'USDT',
  }) async {
    final response = await http.get(
      Uri.parse('$_restApiBaseUrl/market/allTickers'),
    );
    if (response.statusCode != 200) {
      throw Exception(
        'Error al obtener datos de KuCoin: ${response.statusCode}',
      );
    }
    final data = json.decode(response.body);
    final List<dynamic> tickers = data['data']['ticker'];
    // Filtrar solo los pares con la moneda deseada (ej: USDT, EUR, etc.)
    final filtered =
        tickers
            .where((item) => item['symbol'].endsWith(vsCurrency))
            .take(count)
            .toList();
    return filtered
        .map(
          (item) => Crypto(
            id: item['symbol'],
            name: item['symbol'],
            symbol: item['symbol'].replaceAll(vsCurrency, ''),
            currentPrice: double.tryParse(item['last']) ?? 0.0,
            priceChangePercentage24h:
                double.tryParse(item['changeRate']) != null
                    ? double.parse(item['changeRate']) * 100
                    : 0.0,
            image:
                '', // KuCoin no provee imágenes, puedes usar un servicio externo
          ),
        )
        .toList();
  }

  // Obtener datos de velas (candlestick) para un símbolo
  Future<List<CandleData>> getCandlestickData(
    String symbol,
    String interval,
  ) async {
    // KuCoin espera el símbolo en formato BTC-USDT, etc.
    final url = '$_restApiBaseUrl/market/candles?symbol=$symbol&type=$interval';
    final response = await http.get(Uri.parse(url));
    if (response.statusCode != 200) {
      throw Exception(
        'Error al obtener velas de KuCoin: ${response.statusCode}',
      );
    }
    final data = json.decode(response.body);
    final List<dynamic> candles = data['data'];
    // Cada vela: [time, open, close, high, low, volume, turnover]
    return candles
        .map(
          (item) => CandleData(
            date: DateTime.fromMillisecondsSinceEpoch(
              (int.parse(item[0]) * 1000),
            ),
            open: double.tryParse(item[1]) ?? 0.0,
            close: double.tryParse(item[2]) ?? 0.0,
            high: double.tryParse(item[3]) ?? 0.0,
            low: double.tryParse(item[4]) ?? 0.0,
            volume: double.tryParse(item[5]) ?? 0.0,
          ),
        )
        .toList();
  }

  // WebSocket para precios en tiempo real
  WebSocketChannel? _channel;
  StreamController<Map<String, Crypto>>? _priceController;

  Stream<Map<String, Crypto>> subscribeToPriceUpdates(
    List<String> symbols, {
    String vsCurrency = 'USDT',
  }) {
    _priceController?.close();
    _priceController = StreamController<Map<String, Crypto>>.broadcast();
    // KuCoin requiere obtener un token antes de conectar WebSocket
    _getWebSocketToken().then((tokenData) {
      final wsUrl =
          tokenData['instanceServers'][0]['endpoint'] +
          '?token=' +
          tokenData['token'];
      _channel = WebSocketChannel.connect(Uri.parse(wsUrl));
      // Suscribirse a los símbolos
      for (final symbol in symbols) {
        final pair =
            symbol.endsWith(vsCurrency) ? symbol : symbol + '-' + vsCurrency;
        _channel!.sink.add(
          jsonEncode({
            'id': DateTime.now().millisecondsSinceEpoch.toString(),
            'type': 'subscribe',
            'topic': '/market/ticker:$pair',
            'response': true,
          }),
        );
      }
      _channel!.stream.listen((message) {
        final data = json.decode(message);
        if (data['type'] == 'message' && data['subject'] == 'trade.ticker') {
          final ticker = data['data'];
          final symbol = ticker['symbol'];
          final crypto = Crypto(
            id: symbol,
            name: symbol,
            symbol: symbol.replaceAll('-$vsCurrency', ''),
            currentPrice: double.tryParse(ticker['price']) ?? 0.0,
            priceChangePercentage24h: 0.0, // KuCoin no envía % en tiempo real
            image: '',
          );
          _priceController?.add({symbol: crypto});
        }
      });
    });
    return _priceController!.stream;
  }

  Future<Map<String, dynamic>> _getWebSocketToken() async {
    final response = await http.post(
      Uri.parse('$_restApiBaseUrl/bullet-public'),
    );
    if (response.statusCode != 200) {
      throw Exception('Error obteniendo token WebSocket de KuCoin');
    }
    final data = json.decode(response.body);
    return data['data'];
  }

  void dispose() {
    _channel?.sink.close();
    _priceController?.close();
  }
}
