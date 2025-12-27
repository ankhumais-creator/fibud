import 'dart:convert';
import 'dart:math';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Secure storage utility for encryption keys and sensitive data
class SecureStorageService {
  SecureStorageService._();

  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
  );

  static const String _hiveKeyName = 'fibud_hive_key';

  /// Get or generate Hive encryption key
  static Future<List<int>> getHiveEncryptionKey() async {
    try {
      // Try to get existing key
      final existingKey = await _secureStorage.read(key: _hiveKeyName);
      
      if (existingKey != null) {
        return base64Decode(existingKey);
      }
      
      // Generate new key if not exists
      final key = _generateSecureKey();
      await _secureStorage.write(
        key: _hiveKeyName,
        value: base64Encode(key),
      );
      
      return key;
    } catch (e) {
      // Fallback to non-encrypted if secure storage fails
      // This can happen on some devices/emulators
      return _generateSecureKey();
    }
  }

  /// Generate a secure 32-byte key for Hive encryption
  static List<int> _generateSecureKey() {
    final random = Random.secure();
    return List<int>.generate(32, (_) => random.nextInt(256));
  }

  /// Open encrypted Hive box
  static Future<Box<T>> openEncryptedBox<T>(String name, List<int> encryptionKey) async {
    return await Hive.openBox<T>(
      name,
      encryptionCipher: HiveAesCipher(encryptionKey),
    );
  }

  /// Store sensitive string data
  static Future<void> writeSecure(String key, String value) async {
    await _secureStorage.write(key: key, value: value);
  }

  /// Read sensitive string data
  static Future<String?> readSecure(String key) async {
    return await _secureStorage.read(key: key);
  }

  /// Delete sensitive data
  static Future<void> deleteSecure(String key) async {
    await _secureStorage.delete(key: key);
  }

  /// Clear all secure storage
  static Future<void> clearAll() async {
    await _secureStorage.deleteAll();
  }
}
