import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/widgets.dart';

class SecureStorageService {
  static const String _keyBiometricEnabled = 'biometric_enabled';

  final FlutterSecureStorage _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
  );

  // Check if biometric login is enabled
  Future<bool> isBiometricEnabled() async {
    try {
      final enabledStr = await _storage.read(key: _keyBiometricEnabled);
      return enabledStr == 'true';
    } catch (e) {
      debugPrint('SecureStorage read error: $e');
      return false;
    }
  }

  // Same as above - convenience name
  Future<bool> getBiometricEnabled() async => isBiometricEnabled();

  // Enable biometric login
  Future<void> enableBiometric() async {
    try {
      await _storage.write(key: _keyBiometricEnabled, value: 'true');
    } catch (e) {
      debugPrint('SecureStorage write error (enableBiometric): $e');
    }
  }

  // Disable biometric login
  Future<void> disableBiometric() async {
    try {
      await _storage.write(key: _keyBiometricEnabled, value: 'false');
    } catch (e) {
      debugPrint('SecureStorage write error (disableBiometric): $e');
    }
  }

  // Clear biometric preference (e.g., on logout)
  Future<void> clearPreferences() async {
    try {
      await _storage.delete(key: _keyBiometricEnabled);
    } catch (e) {
      debugPrint('SecureStorage delete error (clearPreferences): $e');
    }
  }
}