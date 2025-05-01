import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/crypto.dart';

class CoingeckoService {
  static const String _baseUrl = 'https://api.coingecko.com/api/v3';

  // Obtener las principales criptomonedas por capitalización
  Future<List<Crypto>> getTopCryptos({
    int count = 100,
    String vsCurrency = 'usd',
  }) async {
    final url =
        '$_baseUrl/coins/markets?vs_currency=$vsCurrency&order=market_cap_desc&per_page=$count&page=1&sparkline=false';
    final response = await http.get(Uri.parse(url));
    if (response.statusCode != 200) {
      throw Exception(
        'Error al obtener datos de CoinGecko: \\${response.statusCode}',
      );
    }
    final List<dynamic> data = json.decode(response.body);
    return data
        .map(
          (item) => Crypto(
            id: item['id'],
            name: item['name'],
            symbol: item['symbol'].toUpperCase(),
            currentPrice: (item['current_price'] as num).toDouble(),
            priceChangePercentage24h:
                (item['price_change_percentage_24h'] as num?)?.toDouble() ??
                0.0,
            image: item['image'] ?? '',
          ),
        )
        .toList();
  }

  // Obtener el precio actual de una cripto por id
  Future<double?> getCryptoPrice(String id, {String vsCurrency = 'usd'}) async {
    final url = '$_baseUrl/simple/price?ids=$id&vs_currencies=$vsCurrency';
    final response = await http.get(Uri.parse(url));
    if (response.statusCode != 200) return null;
    final data = json.decode(response.body);
    return (data[id]?[vsCurrency] as num?)?.toDouble();
  }
}
