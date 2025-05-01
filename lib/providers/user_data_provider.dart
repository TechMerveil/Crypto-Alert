import 'package:flutter/foundation.dart';
import '../services/database_service.dart';
import '../models/user.dart';

class UserDataProvider with ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService();
  final String _userBasePath = 'users';

  bool _isLoading = false;
  String _errorMessage = '';

  // Getters
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  // Guardar preferencias del usuario
  Future<bool> saveUserPreferences(
    String userId,
    Map<String, dynamic> preferences,
  ) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      // Crear la ruta para los datos del usuario
      final userPath = '$_userBasePath/$userId/preferences';

      // Guardar en caché localmente primero y luego en la base de datos
      await _databaseService.saveData(userPath, preferences);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Obtener preferencias del usuario
  Future<Map<String, dynamic>?> getUserPreferences(String userId) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      // Crear la ruta para los datos del usuario
      final userPath = '$_userBasePath/$userId/preferences';

      // Intentar obtener desde la caché o la base de datos
      final preferences = await _databaseService.getData(userPath);

      _isLoading = false;
      notifyListeners();
      return preferences;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  // Actualizar perfil del usuario (solo campos específicos)
  Future<bool> updateUserProfile(
    String userId,
    Map<String, dynamic> profileData,
  ) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      // Crear la ruta para los datos del usuario
      final userPath = '$_userBasePath/$userId/profile';

      // Actualizar los datos del perfil
      await _databaseService.updateData(userPath, profileData);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Guardar información de dispositivo para notificaciones
  Future<bool> saveDeviceInfo(String userId, String deviceToken) async {
    try {
      final deviceInfo = {
        'token': deviceToken,
        'lastUpdated': DateTime.now().millisecondsSinceEpoch,
        'platform': defaultTargetPlatform.toString(),
      };

      final devicePath = '$_userBasePath/$userId/devices/$deviceToken';
      await _databaseService.saveData(devicePath, deviceInfo);
      return true;
    } catch (e) {
      debugPrint('Error al guardar información del dispositivo: $e');
      return false;
    }
  }

  // Obtener datos completos del usuario
  Future<User?> getUserData(String userId) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      // Obtener perfil y preferencias
      final userProfilePath = '$_userBasePath/$userId/profile';
      final userPreferencesPath = '$_userBasePath/$userId/preferences';

      final profileData = await _databaseService.getData(userProfilePath);
      final preferencesData = await _databaseService.getData(
        userPreferencesPath,
      );

      if (profileData == null) {
        _errorMessage = 'No se encontró el perfil del usuario';
        _isLoading = false;
        notifyListeners();
        return null;
      }

      // Crear objeto de usuario con los datos obtenidos
      final user = User(
        id: userId,
        email: profileData['email'] as String? ?? '',
        displayName: profileData['displayName'] as String? ?? 'Usuario',
        photoUrl: profileData['photoUrl'] as String? ?? '',
        emailVerified: profileData['emailVerified'] as bool? ?? false,
        createdAt: DateTime.fromMillisecondsSinceEpoch(
          profileData['createdAt'] as int? ??
              DateTime.now().millisecondsSinceEpoch,
        ),
        preferences:
            preferencesData ??
            {'theme': 'dark', 'currency': 'EUR', 'notifications': true},
      );

      _isLoading = false;
      notifyListeners();
      return user;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }
}
