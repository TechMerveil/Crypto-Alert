import 'package:flutter/foundation.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class ImageOptimizer {
  static const int _maxCacheSize = 100; // MB
  static const int _maxCacheItems = 100;
  static bool _initialized = false;

  static void initialize() {
    if (_initialized) return;

    // Configurar caché de imágenes
    PaintingBinding.instance.imageCache.maximumSize = _maxCacheItems;
    PaintingBinding.instance.imageCache.maximumSizeBytes =
        _maxCacheSize * 1024 * 1024;

    _initialized = true;
  }

  static ImageProvider getOptimizedImage(String url) {
    if (kIsWeb) {
      // En web usamos NetworkImage directamente para evitar dependencias innecesarias
      return NetworkImage(url);
    }

    // En móvil usamos CachedNetworkImage para mejor rendimiento
    return CachedNetworkImageProvider(
      url,
      maxWidth: 200, // Limitar tamaño máximo de imagen
      maxHeight: 200,
    );
  }

  static Widget buildOptimizedImage({
    required String url,
    double? width,
    double? height,
    BoxFit fit = BoxFit.cover,
    Widget? placeholder,
    Widget? errorWidget,
  }) {
    if (kIsWeb) {
      return Image.network(
        url,
        width: width,
        height: height,
        fit: fit,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return placeholder ?? const CircularProgressIndicator();
        },
        errorBuilder: (context, error, stackTrace) {
          return errorWidget ?? const Icon(Icons.error);
        },
      );
    }

    return CachedNetworkImage(
      imageUrl: url,
      width: width,
      height: height,
      fit: fit,
      memCacheWidth: width?.toInt(),
      memCacheHeight: height?.toInt(),
      placeholder:
          (context, url) => placeholder ?? const CircularProgressIndicator(),
      errorWidget:
          (context, url, error) => errorWidget ?? const Icon(Icons.error),
    );
  }

  // Método para limpiar caché de imágenes
  static void clearCache() {
    if (!kIsWeb) {
      CachedNetworkImage.evictFromCache('');
    }
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();
  }

  // Método para precarga de imágenes críticas
  static Future<void> precacheImages(
    List<String> urls,
    BuildContext context,
  ) async {
    if (urls.isEmpty) return;

    for (final url in urls) {
      try {
        await precacheImage(getOptimizedImage(url), context);
      } catch (e) {
        debugPrint('Error precaching image: $e');
      }
    }
  }
}
