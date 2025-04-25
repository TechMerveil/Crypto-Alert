import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/news.dart';

class NewsService {
  // Usaremos la API de News API para obtener noticias de criptomonedas
  // En una aplicación real, deberías registrarte para obtener una clave API en newsapi.org
  static const String apiKey = 'TU_API_KEY'; // Reemplaza con tu clave API real
  static const String baseUrl = 'https://newsapi.org/v2';

  Future<List<CryptoNews>> getCryptoNews() async {
    try {
      // En una app real, usaríamos un endpoint como este
      // final response = await http.get(
      //   Uri.parse('$baseUrl/everything?q=cryptocurrency&apiKey=$apiKey'),
      // );

      // Para este ejemplo, simularemos una respuesta
      await Future.delayed(const Duration(seconds: 1));
      final response = _getMockResponse();

      final Map<String, dynamic> data = json.decode(response);

      if (data['status'] == 'ok') {
        final List<dynamic> articles = data['articles'];
        return articles.map((article) => CryptoNews.fromJson(article)).toList();
      } else {
        throw Exception('Failed to load news: ${data['message']}');
      }
    } catch (e) {
      throw Exception('Error fetching crypto news: $e');
    }
  }

  // Datos simulados para este ejemplo
  String _getMockResponse() {
    return '''
    {
      "status": "ok",
      "totalResults": 3,
      "articles": [
        {
          "source": {
            "id": "techcrunch",
            "name": "TechCrunch"
          },
          "author": "Sarah Johnson",
          "title": "Bitcoin atteint un nouveau record historique",
          "description": "Le Bitcoin a franchi un nouveau seuil historique en dépassant les 75 000 dollars, alimenté par une forte demande institutionnelle et un intérêt croissant pour les crypto-actifs.",
          "url": "https://example.com/bitcoin-record",
          "urlToImage": "https://i.ibb.co/8cdzjQB/bitcoin.jpg",
          "publishedAt": "2023-11-15T09:45:00Z",
          "content": "Le Bitcoin continue sa progression..."
        },
        {
          "source": {
            "id": "coindesk",
            "name": "CoinDesk"
          },
          "author": "Michael Chen",
          "title": "Ethereum 2.0 : La mise à jour qui va tout changer",
          "description": "La transition d'Ethereum vers un modèle de preuve d'enjeu promet de résoudre les problèmes d'évolutivité et de réduire considérablement la consommation d'énergie du réseau.",
          "url": "https://example.com/ethereum-update",
          "urlToImage": "https://i.ibb.co/pxk5cXt/ethereum.jpg",
          "publishedAt": "2023-11-14T14:20:00Z",
          "content": "La transition vers Ethereum 2.0 représente..."
        },
        {
          "source": {
            "id": "bloomberg",
            "name": "Bloomberg"
          },
          "author": "Lisa Thompson",
          "title": "Les régulateurs intensifient la surveillance des stablecoins",
          "description": "Face à la croissance rapide du marché des stablecoins, les autorités financières mondiales envisagent de nouvelles réglementations pour prévenir les risques systémiques.",
          "url": "https://example.com/stablecoin-regulations",
          "urlToImage": "https://i.ibb.co/ZVwrQQD/stablecoin.jpg",
          "publishedAt": "2023-11-13T08:30:00Z",
          "content": "Les stablecoins, ces cryptomonnaies indexées..."
        }
      ]
    }
    ''';
  }
}
