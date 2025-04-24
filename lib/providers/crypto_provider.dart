import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/crypto.dart';
import '../services/crypto_service.dart';
import '../services/alert_service.dart';

class CryptoProvider with ChangeNotifier {
  final CryptoService _cryptoService = CryptoService();
  final AlertService _alertService = AlertService();

  List<Crypto> _cryptos = [];
  bool _isLoading = false;
  String _error = '';
  Timer? _refreshTimer;

  List<Crypto> get cryptos => _cryptos;
  bool get isLoading => _isLoading;
  String get error => _error;

  CryptoProvider() {
    fetchCryptos();
    _startRefreshTimer();
  }

  void _startRefreshTimer() {
    // Actualizar precios cada 30 segundos
    _refreshTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => fetchCryptos(),
    );
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> fetchCryptos() async {
    _isLoading = true;
    _error = '';
    notifyListeners();

    try {
      final cryptos = await _cryptoService.getTopCryptos();
      _cryptos = cryptos;

      // Verificar alertas con los nuevos precios
      _alertService.checkAlerts(_cryptos);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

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

      // Si no se encuentra, buscar en la API
      return await _cryptoService.getCryptoDetails(id);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }
}
