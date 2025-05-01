import 'dart:io';
import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../services/local_storage_service.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthProvider with ChangeNotifier {
  final AuthService _authService;
  final LocalStorageService _localStorageService;

  User? _user;
  AuthStatus _status = AuthStatus.unknown;
  String _errorMessage = '';
  bool _isLoading = false;

  AuthProvider({
    AuthService? authService,
    LocalStorageService? localStorageService,
  }) : _authService = authService ?? AuthService(),
       _localStorageService = localStorageService ?? LocalStorageService() {
    // Intentar cargar el usuario actual al inicializar
    _loadCurrentUser();
  }

  // Getters
  User? get user => _user;
  AuthStatus get status => _status;
  String get errorMessage => _errorMessage;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _status == AuthStatus.authenticated;

  // Cargar usuario actual
  Future<void> _loadCurrentUser() async {
    _isLoading = true;
    notifyListeners();

    try {
      final user = await _authService.getCurrentUser();

      if (user != null) {
        _user = user;
        _status = AuthStatus.authenticated;
      } else {
        _status = AuthStatus.unauthenticated;
      }

      _errorMessage = '';
    } catch (e) {
      _errorMessage = e.toString();
      _status = AuthStatus.unauthenticated;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Iniciar sesión con email y contraseña
  Future<bool> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final result = await _authService.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (result == 'success') {
        await _loadCurrentUser();
        return true;
      } else {
        _errorMessage = result;
        _status = AuthStatus.unauthenticated;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString();
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Iniciar sesión con Google
  Future<bool> signInWithGoogle() async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final result = await _authService.signInWithGoogle();

      if (result == 'success') {
        await _loadCurrentUser();
        return true;
      } else {
        _errorMessage = result;
        _status = AuthStatus.unauthenticated;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString();
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Registrar nuevo usuario
  Future<bool> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final result = await _authService.signUp(
        email: email,
        password: password,
        displayName: displayName,
      );

      if (result == 'success') {
        await _loadCurrentUser();
        return true;
      } else {
        _errorMessage = result;
        _status = AuthStatus.unauthenticated;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString();
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Enviar correo de verificación al usuario actualmente autenticado
  Future<bool> sendEmailVerification() async {
    try {
      await _authService.sendEmailVerification();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  // Cerrar sesión
  Future<void> signOut() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _authService.signOut();
      _user = null;
      _status = AuthStatus.unauthenticated;
      _errorMessage = '';
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Método para actualizar la foto de perfil del usuario
  Future<bool> updateProfilePhoto(File imageFile) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      // Guardar la foto de perfil y obtener URL o ruta local
      final imagePath = await _authService.updateProfilePhoto(imageFile);

      // Actualizar el usuario actual con la nueva ruta
      if (_user != null) {
        _user = _user!.copyWith(photoUrl: imagePath);
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('Error al actualizar la foto de perfil: $_errorMessage');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Actualizar la foto de perfil del usuario con una URL directa
  Future<bool> updateProfilePhotoFromUrl(String imageUrl) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      // Si es una URL local, simplemente actualizar el perfil
      if (imageUrl.startsWith('/') || imageUrl.startsWith('file://')) {
        final isValid = await _localStorageService.imageExists(imageUrl);
        if (!isValid) {
          throw Exception('La ruta de la imagen local no es válida');
        }

        final newPhotoUrl = await _authService.updateProfilePhotoFromUrl(
          imageUrl,
        );

        // Actualizar el objeto de usuario con la nueva ruta de la foto
        if (_user != null) {
          _user = _user!.copyWith(photoUrl: newPhotoUrl);
        }
      } else {
        // Si es una URL remota, usar el método original
        final newPhotoUrl = await _authService.updateProfilePhotoFromUrl(
          imageUrl,
        );

        // Actualizar el objeto de usuario con la nueva URL de la foto
        if (_user != null) {
          _user = _user!.copyWith(photoUrl: newPhotoUrl);
        }
      }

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
}
