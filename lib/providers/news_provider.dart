import 'package:flutter/foundation.dart';
import '../models/news.dart';
import '../services/news_service.dart';

class NewsProvider with ChangeNotifier {
  final NewsService _newsService = NewsService();

  List<CryptoNews> _news = [];
  bool _isLoading = false;
  String _error = '';

  List<CryptoNews> get news => _news;
  bool get isLoading => _isLoading;
  String get error => _error;

  NewsProvider() {
    fetchNews();
  }

  Future<void> fetchNews() async {
    _isLoading = true;
    _error = '';
    notifyListeners();

    try {
      final newsList = await _newsService.getCryptoNews();
      _news = newsList;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
