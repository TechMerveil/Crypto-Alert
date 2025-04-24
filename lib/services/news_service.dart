import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/news.dart';

class NewsService {
  // En una implementación real, usaríamos una API como:
  // - NewsAPI
  // - CryptoCompare News API
  // - CoinGecko News
  static const String apiKey = 'TU_API_KEY'; // Para uso futuro
  static const String baseUrl = 'https://newsapi.org/v2'; // Para uso futuro

  Future<List<CryptoNews>> getCryptoNews() async {
    // Esta función ahora devuelve un mensaje "En desarrollo"
    // En el futuro, se conectará a una API real

    try {
      // Simulamos una pequeña espera para dar sensación de carga
      await Future.delayed(const Duration(seconds: 1));

      // Devolvemos una sola "noticia" que indica que esta función está en desarrollo
      return [
        CryptoNews(
          title: 'Module de nouvelles en développement',
          description:
              'Cette fonctionnalité est actuellement en cours de développement. Prochainement, vous pourrez accéder aux dernières nouvelles concernant les cryptomonnaies directement depuis l\'application.',
          url: '',
          imageUrl: 'https://i.ibb.co/MkF8L6C/development.jpg',
          source: 'CryptoAlert',
          publishedAt: DateTime.now(),
        ),
      ];
    } catch (e) {
      throw Exception('Error fetching crypto news: $e');
    }
  }
}
