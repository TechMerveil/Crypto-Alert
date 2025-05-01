import 'dart:convert';
import 'dart:math';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'encryption_service.dart';

class TwoFactorAuthService {
  static final TwoFactorAuthService _instance =
      TwoFactorAuthService._internal();
  factory TwoFactorAuthService() => _instance;
  TwoFactorAuthService._internal();

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  final EncryptionService _encryptionService = EncryptionService();

  static const String _secretKeyName = 'totp_secret';
  static const String _backupCodesName = 'backup_codes';
  static const String _is2faEnabledName = 'is_2fa_enabled';

  // Generar un secreto para TOTP (Time-based One-Time Password)
  String _generateSecret() {
    // Caracteres para la clave secreta (base32)
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567';
    final random = Random.secure();
    final secretChars = List.generate(
      16,
      (_) => chars[random.nextInt(chars.length)],
    );
    return secretChars.join();
  }

  // Verificar si 2FA está habilitado
  Future<bool> isTwoFactorEnabled() async {
    final enabled = await _secureStorage.read(key: _is2faEnabledName);
    return enabled == 'true';
  }

  // Habilitar 2FA
  Future<String> enableTwoFactor() async {
    // Generar un secreto único para el usuario
    final secret = _generateSecret();

    // Encriptar y guardar el secreto
    final encryptedSecret = await _encryptionService.encrypt(secret);
    await _secureStorage.write(key: _secretKeyName, value: encryptedSecret);

    // Generar códigos de respaldo
    final backupCodes = _generateBackupCodes();
    final encryptedBackupCodes = await _encryptionService.encrypt(
      json.encode(backupCodes),
    );
    await _secureStorage.write(
      key: _backupCodesName,
      value: encryptedBackupCodes,
    );

    // Marcar 2FA como habilitado
    await _secureStorage.write(key: _is2faEnabledName, value: 'true');

    // Devolver el secreto para que la aplicación pueda mostrar el QR
    return secret;
  }

  // Deshabilitar 2FA
  Future<void> disableTwoFactor() async {
    await _secureStorage.delete(key: _secretKeyName);
    await _secureStorage.delete(key: _backupCodesName);
    await _secureStorage.write(key: _is2faEnabledName, value: 'false');
  }

  // Generar códigos de respaldo
  List<String> _generateBackupCodes() {
    final random = Random.secure();
    const chars = '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ';

    return List.generate(8, (_) {
      final codeChars = List.generate(
        10,
        (_) => chars[random.nextInt(chars.length)],
      );
      return codeChars.join();
    });
  }

  // Obtener códigos de respaldo
  Future<List<String>> getBackupCodes() async {
    final encryptedCodes = await _secureStorage.read(key: _backupCodesName);
    if (encryptedCodes == null) {
      return [];
    }

    final decodedCodes = await _encryptionService.decrypt(encryptedCodes);
    return List<String>.from(json.decode(decodedCodes));
  }

  // Regenerar códigos de respaldo
  Future<List<String>> regenerateBackupCodes() async {
    final backupCodes = _generateBackupCodes();
    final encryptedBackupCodes = await _encryptionService.encrypt(
      json.encode(backupCodes),
    );
    await _secureStorage.write(
      key: _backupCodesName,
      value: encryptedBackupCodes,
    );
    return backupCodes;
  }

  // Verificar código TOTP
  Future<bool> verifyTOTP(String code) async {
    // En una implementación real, aquí verificaríamos el código TOTP
    // contra el secreto almacenado
    // Simplificado para este ejemplo
    final encryptedSecret = await _secureStorage.read(key: _secretKeyName);
    if (encryptedSecret == null) {
      return false;
    }

    // En una implementación real, deberíamos:
    // 1. Desencriptar el secreto
    // 2. Generar el código actual basado en el tiempo
    // 3. Comparar con el código proporcionado
    // (Aquí simplemente aceptamos "123456" como prueba)
    return code == '123456';
  }

  // Verificar código de respaldo
  Future<bool> verifyBackupCode(String code) async {
    final encryptedCodes = await _secureStorage.read(key: _backupCodesName);
    if (encryptedCodes == null) {
      return false;
    }

    final decodedCodes = await _encryptionService.decrypt(encryptedCodes);
    final backupCodes = List<String>.from(json.decode(decodedCodes));

    if (backupCodes.contains(code)) {
      // Eliminar el código usado
      backupCodes.remove(code);
      final encryptedBackupCodes = await _encryptionService.encrypt(
        json.encode(backupCodes),
      );
      await _secureStorage.write(
        key: _backupCodesName,
        value: encryptedBackupCodes,
      );
      return true;
    }

    return false;
  }
}
