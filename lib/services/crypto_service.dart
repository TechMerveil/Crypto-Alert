import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/crypto.dart';

class CryptoService {
  static const String baseUrl = 'https://api.coingecko.com/api/v3';

  Future<List<Crypto>> getTopCryptos({int count = 100}) async {
    try {
      final response = await http.get(
        Uri.parse(
          '$baseUrl/coins/markets?vs_currency=usd&order=market_cap_desc&per_page=$count&page=1&sparkline=false&price_change_percentage=24h',
        ),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Crypto.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load crypto data: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching crypto data: $e');
    }
  }

  Future<Crypto> getCryptoDetails(String id) async {
    try {
      final response = await http.get(
        Uri.parse(
          '$baseUrl/coins/markets?vs_currency=usd&ids=$id&order=market_cap_desc&per_page=1&page=1&sparkline=false&price_change_percentage=24h',
        ),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        if (data.isEmpty) {
          throw Exception('Crypto not found');
        }
        return Crypto.fromJson(data.first);
      } else {
        throw Exception(
          'Failed to load crypto details: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error fetching crypto details: $e');
    }
  }
}
