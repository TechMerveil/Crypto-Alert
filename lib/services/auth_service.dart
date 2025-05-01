import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../models/user.dart' as app_models;
import 'package:flutter/foundation.dart';
import 'local_storage_service.dart';

class AuthService {
  final firebase_auth.FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;
  final FlutterSecureStorage _secureStorage;
  final FirebaseStorage _storage;
  final LocalStorageService _localStorageService;

  AuthService({
    firebase_auth.FirebaseAuth? firebaseAuth,
    GoogleSignIn? googleSignIn,
    FlutterSecureStorage? secureStorage,
    FirebaseStorage? storage,
    LocalStorageService? localStorageService,
  }) : _firebaseAuth = firebaseAuth ?? firebase_auth.FirebaseAuth.instance,
       _googleSignIn = googleSignIn ?? GoogleSignIn(),
       _secureStorage = secureStorage ?? const FlutterSecureStorage(),
       _storage = storage ?? FirebaseStorage.instance,
       _localStorageService = localStorageService ?? LocalStorageService();

  // Implementación real de inicio de sesión con email y contraseña
  Future<String> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user != null) {
        // Guardar información del usuario para persistencia
        await _storeUserInfo(userCredential.user!);
        return 'success';
      } else {
        return 'Erreur d\'authentification';
      }
    } on firebase_auth.FirebaseAuthException catch (e) {
      debugPrint('Error en signInWithEmailAndPassword: $e');

      // Mensajes de error específicos basados en los códigos de error de Firebase
      switch (e.code) {
        case 'user-not-found':
          return 'Aucun utilisateur trouvé avec cet email';
        case 'wrong-password':
          return 'Mot de passe incorrect';
        case 'invalid-credential':
          return 'Email ou mot de passe incorrect';
        case 'user-disabled':
          return 'Ce compte a été désactivé';
        case 'too-many-requests':
          return 'Trop de tentatives de connexion. Veuillez réessayer plus tard';
        default:
          return 'Erreur: ${e.message}';
      }
    } catch (e) {
      debugPrint('Error en signInWithEmailAndPassword: $e');
      return 'Erreur de connexion: $e';
    }
  }

  // Implementación real del inicio de sesión con Google
  Future<String> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        return 'Échec de la connexion Google';
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final credential = firebase_auth.GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _firebaseAuth.signInWithCredential(
        credential,
      );

      if (userCredential.user != null) {
        // Guardar información del usuario para persistencia
        await _storeUserInfo(userCredential.user!);
        return 'success';
      } else {
        return 'Erreur d\'authentification';
      }
    } catch (e) {
      debugPrint('Error en signInWithGoogle: $e');
      return 'Erreur: $e';
    }
  }

  // Implementación real para crear una nueva cuenta
  Future<String> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user != null) {
        // Actualizar nombre de usuario
        await userCredential.user!.updateDisplayName(displayName);

        // Guardar información del usuario para persistencia
        await _storeUserInfo(userCredential.user!);
        return 'success';
      } else {
        return 'Erreur de création de compte';
      }
    } on firebase_auth.FirebaseAuthException catch (e) {
      debugPrint('Error en signUp: $e');

      // Mensajes de error específicos basados en los códigos de error de Firebase
      switch (e.code) {
        case 'email-already-in-use':
          return 'Cet email est déjà utilisé par un autre compte';
        case 'invalid-email':
          return 'Format d\'email invalide';
        case 'weak-password':
          return 'Le mot de passe est trop faible. Utilisez au moins 6 caractères';
        case 'operation-not-allowed':
          return 'La création de compte est temporairement désactivée';
        default:
          return 'Erreur: ${e.message}';
      }
    } catch (e) {
      debugPrint('Error en signUp: $e');
      return 'Erreur de création de compte: $e';
    }
  }

  // Implementación real de cierre de sesión
  Future<void> signOut() async {
    try {
      await _firebaseAuth.signOut();
      await _googleSignIn.signOut();
      await _secureStorage.delete(key: 'user_token');
    } catch (e) {
      debugPrint('Error en signOut: $e');
    }
  }

  // En desarrollo: funcionalidad de prueba para mostrar usuario simulado
  Future<app_models.User?> getCurrentUser() async {
    try {
      final firebaseUser = _firebaseAuth.currentUser;

      if (firebaseUser == null) {
        return null;
      }

      // Convertir el usuario de Firebase a nuestro modelo de usuario
      return app_models.User(
        id: firebaseUser.uid,
        email: firebaseUser.email ?? '',
        displayName: firebaseUser.displayName ?? 'Usuario',
        photoUrl: firebaseUser.photoURL ?? '',
        emailVerified: firebaseUser.emailVerified,
        createdAt: firebaseUser.metadata.creationTime ?? DateTime.now(),
        preferences: {
          'theme': 'dark',
          'currency': 'EUR',
          'notifications': true,
        },
      );
    } catch (e) {
      debugPrint('Error en getCurrentUser: $e');
      return null;
    }
  }

  // Método para enviar un correo de verificación al usuario actual
  Future<void> sendEmailVerification() async {
    final user = _firebaseAuth.currentUser;
    if (user != null && !user.emailVerified) {
      await user.sendEmailVerification();
      debugPrint('Email de verificación enviado a: ${user.email}');
    } else if (user == null) {
      throw Exception(
        'No hay usuario autenticado para enviar email de verificación',
      );
    } else if (user.emailVerified) {
      debugPrint('El email ya está verificado: ${user.email}');
    }
  }

  // Método para almacenar la información del usuario (para implementación futura)
  Future<void> _storeUserInfo(firebase_auth.User user) async {
    // Almacenar token y otra información del usuario para persistencia
    await _secureStorage.write(
      key: 'user_token',
      value: await user.getIdToken(),
    );
    // También podríamos almacenar otros datos relevantes
  }

  // Método para actualizar la foto de perfil del usuario
  Future<String> updateProfilePhoto(File imageFile) async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) {
        throw Exception('No hay usuario autenticado');
      }

      // Usar almacenamiento local en lugar de Firebase Storage
      final localImagePath = await _localStorageService.saveProfileImage(
        imageFile,
      );

      // Actualizar el perfil del usuario con la ruta local de la foto
      await user.updatePhotoURL(localImagePath);

      // Limpiar imágenes antiguas
      await _localStorageService.cleanupOldProfileImages(localImagePath);

      debugPrint(
        'Foto de perfil actualizada con almacenamiento local: $localImagePath',
      );
      return localImagePath;
    } catch (e) {
      debugPrint('Error al actualizar la foto de perfil: $e');
      throw Exception('Error al actualizar la foto de perfil: $e');
    }
  }

  // Método para actualizar la foto de perfil usando una URL de imagen directa
  Future<String> updateProfilePhotoFromUrl(String imageUrl) async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) {
        throw Exception('No hay usuario autenticado');
      }

      // Actualizar el perfil del usuario con la URL de la foto
      await user.updatePhotoURL(imageUrl);

      debugPrint('Foto de perfil actualizada con URL: $imageUrl');
      return imageUrl;
    } catch (e) {
      debugPrint('Error al actualizar la foto de perfil: $e');
      throw Exception('Error al actualizar la foto de perfil: $e');
    }
  }
}
