import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

class AuthService {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  final LocalAuthentication _localAuth = LocalAuthentication();

  static const String _masterKeyName = 'Master_Key';
  static const String _biometricsEnabledKey = 'Biometrics_Enabled';

  /// Checks if a master key exists in secure storage.
  Future<bool> hasMasterKey() async {
    final key = await _storage.read(key: _masterKeyName);
    return key != null && key.isNotEmpty;
  }

  /// Checks if biometrics are enabled by the user.
  Future<bool> isBiometricsEnabled() async {
    final enabled = await _storage.read(key: _biometricsEnabledKey);
    return enabled == 'true';
  }

  /// Generates a random 256-bit (32 byte) key, encodes it in base64,
  /// and saves it securely along with biometrics preference.
  Future<void> generateAndStoreMasterKey(bool enableBiometrics) async {
    final random = Random.secure();
    final keyBytes = List<int>.generate(32, (i) => random.nextInt(256));
    final base64Key = base64UrlEncode(keyBytes);

    await _storage.write(key: _masterKeyName, value: base64Key);
    await _storage.write(
      key: _biometricsEnabledKey,
      value: enableBiometrics.toString(),
    );
  }

  /// Attempts to authenticate the user using biometrics if available.
  Future<bool> authenticateBiometric({
    String reason = 'Authenticate to unlock your vault',
  }) async {
    try {
      final canCheckBiometrics = await _localAuth.canCheckBiometrics;
      final isDeviceSupported = await _localAuth.isDeviceSupported();

      if (!canCheckBiometrics || !isDeviceSupported) {
        return false;
      }

      final authenticated = await _localAuth.authenticate(
        localizedReason: reason,
      );

      return authenticated;
    } on PlatformException catch (_) {
      // Log or handle specific PlatformExceptions (e.g., locked out)
      return false;
    }
  }

  /// Optional: Deletes the vaulted data (useful for a reset feature later).
  Future<void> clearVault() async {
    await _storage.deleteAll();
  }
}
