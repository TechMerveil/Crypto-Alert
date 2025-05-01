import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:encrypt/encrypt.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class EncryptionService {
  static final EncryptionService _instance = EncryptionService._internal();
  factory EncryptionService() => _instance;
  EncryptionService._internal();

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  static const String _encryptionKeyName = 'encryption_key';
  static const String _encryptionIvName = 'encryption_iv';

  // Inicializar el servicio de encriptación
  Future<void> init() async {
    // Verificar si ya existe una clave de encriptación
    final hasKey = await _secureStorage.containsKey(key: _encryptionKeyName);
    final hasIv = await _secureStorage.containsKey(key: _encryptionIvName);

    // Si no existe, generar y guardar una nueva
    if (!hasKey || !hasIv) {
      await _generateAndStoreKeys();
    }
  }

  // Generar y almacenar nuevas claves de encriptación
  Future<void> _generateAndStoreKeys() async {
    // Generar clave aleatoria de 32 bytes (256 bits)
    final key = Key.fromSecureRandom(32).base64;
    final iv = IV.fromSecureRandom(16).base64;

    // Guardar en el almacenamiento seguro
    await _secureStorage.write(key: _encryptionKeyName, value: key);
    await _secureStorage.write(key: _encryptionIvName, value: iv);
  }

  // Obtener la clave de encriptación almacenada
  Future<Key> _getEncryptionKey() async {
    final keyString = await _secureStorage.read(key: _encryptionKeyName);
    if (keyString == null) {
      throw Exception('No se encontró la clave de encriptación');
    }
    return Key.fromBase64(keyString);
  }

  // Obtener el vector de inicialización almacenado
  Future<IV> _getEncryptionIV() async {
    final ivString = await _secureStorage.read(key: _encryptionIvName);
    if (ivString == null) {
      throw Exception('No se encontró el vector de inicialización');
    }
    return IV.fromBase64(ivString);
  }

  // Encriptar datos
  Future<String> encrypt(String plainText) async {
    try {
      final key = await _getEncryptionKey();
      final iv = await _getEncryptionIV();

      final encrypter = Encrypter(AES(key, mode: AESMode.cbc));
      final encrypted = encrypter.encrypt(plainText, iv: iv);

      return encrypted.base64;
    } catch (e) {
      throw Exception('Error al encriptar datos: $e');
    }
  }

  // Desencriptar datos
  Future<String> decrypt(String encryptedText) async {
    try {
      final key = await _getEncryptionKey();
      final iv = await _getEncryptionIV();

      final encrypter = Encrypter(AES(key, mode: AESMode.cbc));
      final decrypted = encrypter.decrypt64(encryptedText, iv: iv);

      return decrypted;
    } catch (e) {
      throw Exception('Error al desencriptar datos: $e');
    }
  }

  // Generar un hash SHA-256 (para contraseñas, etc.)
  String hashString(String input) {
    final bytes = utf8.encode(input);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  // Verificar si un input coincide con un hash almacenado
  bool verifyHash(String input, String storedHash) {
    final inputHash = hashString(input);
    return inputHash == storedHash;
  }
}
