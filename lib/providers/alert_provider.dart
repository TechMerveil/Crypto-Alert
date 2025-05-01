import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../models/alert.dart';
import '../services/alert_service.dart';

class AlertProvider with ChangeNotifier {
  final AlertService _alertService = AlertService();

  List<PriceAlert> _alerts = [];
  bool _isLoading = false;
  String _error = '';
  String _successMessage = '';
  bool _initialized = false;

  List<PriceAlert> get alerts => _alerts;
  bool get isLoading => _isLoading;
  String get error => _error;
  String get successMessage => _successMessage;

  AlertProvider() {
    // Hacemos carga diferida de alertas para mejorar tiempo de arranque
    Future.delayed(const Duration(seconds: 1), () {
      loadAlerts();
    });
  }

  void _clearSuccessMessage() {
    Future.delayed(const Duration(seconds: 3), () {
      _successMessage = '';
      notifyListeners();
    });
  }

  void showSnackBar(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // Método para garantizar inicialización
  Future<void> ensureInitialized() async {
    if (!_initialized) {
      await loadAlerts();
    }
  }

  Future<void> loadAlerts() async {
    _isLoading = true;
    _error = '';
    notifyListeners();

    try {
      _alerts = await _alertService.getAlerts();
      print('AlertProvider: ${_alerts.length} alertas cargadas');
      _initialized = true;
    } catch (e) {
      _error = 'Error al cargar las alertas: ${e.toString()}';
      print('AlertProvider error: $_error');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addAlert(PriceAlert alert, {BuildContext? context}) async {
    _isLoading = true;
    _error = '';
    _successMessage = '';
    notifyListeners();

    try {
      await _alertService.addAlert(alert);
      await loadAlerts();
      _successMessage = 'Alerta creada con éxito';
      _clearSuccessMessage();
      if (context != null) {
        showSnackBar(
          context,
          'Alerta para ${alert.cryptoSymbol.toUpperCase()} creada con éxito',
        );
      }
      return true;
    } catch (e) {
      _error = 'No se pudo crear la alerta: ${e.toString()}';
      print('Error al crear alerta: $_error');
      if (context != null) {
        showSnackBar(context, _error, isError: true);
      }
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateAlert(PriceAlert alert, {BuildContext? context}) async {
    _isLoading = true;
    _error = '';
    _successMessage = '';
    notifyListeners();

    try {
      await _alertService.updateAlert(alert);
      await loadAlerts();
      _successMessage = 'Alerta actualizada con éxito';
      _clearSuccessMessage();
      if (context != null) {
        showSnackBar(
          context,
          'Alerta para ${alert.cryptoSymbol.toUpperCase()} actualizada con éxito',
        );
      }
      return true;
    } catch (e) {
      _error = 'No se pudo actualizar la alerta: ${e.toString()}';
      if (context != null) {
        showSnackBar(context, _error, isError: true);
      }
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteAlert(
    String alertId, {
    BuildContext? context,
    String? cryptoSymbol,
  }) async {
    _isLoading = true;
    _error = '';
    _successMessage = '';
    notifyListeners();

    try {
      await _alertService.deleteAlert(alertId);
      await loadAlerts();
      _successMessage = 'Alerta eliminada con éxito';
      _clearSuccessMessage();
      if (context != null && cryptoSymbol != null) {
        showSnackBar(context, 'Alerta para $cryptoSymbol eliminada con éxito');
      }
      return true;
    } catch (e) {
      _error = 'No se pudo eliminar la alerta: ${e.toString()}';
      if (context != null) {
        showSnackBar(context, _error, isError: true);
      }
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  List<PriceAlert> getAlertsForCrypto(String cryptoId) {
    return _alerts.where((alert) => alert.cryptoId == cryptoId).toList();
  }
}
