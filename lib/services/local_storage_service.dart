import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// Servicio para manejar el almacenamiento local de archivos
class LocalStorageService {
  // Singleton
  static final LocalStorageService _instance = LocalStorageService._internal();
  factory LocalStorageService() => _instance;
  LocalStorageService._internal();

  /// Guarda una imagen de perfil localmente
  Future<String> saveProfileImage(File imageFile) async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final profilesDir = Directory('${appDir.path}/profile_images');

      // Crear directorio si no existe
      if (!await profilesDir.exists()) {
        await profilesDir.create(recursive: true);
      }

      // Generar nombre único para el archivo
      final filename = 'profile_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final savedImagePath = '${profilesDir.path}/$filename';

      // Copiar archivo a ubicación permanente
      final savedImage = await imageFile.copy(savedImagePath);

      debugPrint('Imagen de perfil guardada localmente: ${savedImage.path}');
      return savedImage.path;
    } catch (e) {
      debugPrint('Error al guardar imagen de perfil localmente: $e');
      throw Exception('Error al guardar imagen de perfil: $e');
    }
  }

  /// Elimina una imagen de perfil almacenada localmente
  Future<bool> deleteProfileImage(String imagePath) async {
    try {
      final file = File(imagePath);
      if (await file.exists()) {
        await file.delete();
        debugPrint('Imagen de perfil eliminada: $imagePath');
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Error al eliminar imagen de perfil: $e');
      return false;
    }
  }

  /// Limpia imágenes antiguas de perfil (mantiene solo la más reciente)
  Future<void> cleanupOldProfileImages(String currentImagePath) async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final profilesDir = Directory('${appDir.path}/profile_images');

      if (!await profilesDir.exists()) return;

      final files = await profilesDir.list().toList();
      for (final file in files) {
        if (file is File && file.path != currentImagePath) {
          if (file.path.contains('profile_') && file.path.endsWith('.jpg')) {
            await file.delete();
            debugPrint('Imagen de perfil antigua eliminada: ${file.path}');
          }
        }
      }
    } catch (e) {
      debugPrint('Error al limpiar imágenes antiguas: $e');
    }
  }

  /// Determina si una ruta de imagen existe localmente
  Future<bool> imageExists(String? imagePath) async {
    if (imagePath == null || imagePath.isEmpty) return false;

    try {
      final file = File(imagePath);
      return await file.exists();
    } catch (e) {
      debugPrint('Error al verificar si existe la imagen: $e');
      return false;
    }
  }

  /// Convierte una URL a path de archivo local si es necesario
  Future<String?> getValidImagePath(String? imageUrl) async {
    if (imageUrl == null || imageUrl.isEmpty) return null;

    // Si ya es una ruta local, verificar que exista
    if (imageUrl.startsWith('/') || imageUrl.startsWith('file://')) {
      final exists = await imageExists(imageUrl);
      return exists ? imageUrl : null;
    }

    // Si es una URL remota, devolver tal cual
    return imageUrl;
  }
}
