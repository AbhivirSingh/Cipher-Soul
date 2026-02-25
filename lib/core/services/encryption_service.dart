import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class EncryptionService {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  static const String _masterKeyName = 'Master_Key';

  /// Generates the final 256-bit AES Key by hashing (SHA-256)
  /// the Master Key concatenated with the Chat Password.
  Future<encrypt.Key> _deriveAESKey(String chatPassword) async {
    final masterKeyBase64 = await _storage.read(key: _masterKeyName);
    if (masterKeyBase64 == null) {
      throw Exception('Master Key not found. Please re-authenticate.');
    }

    final combinedString = masterKeyBase64 + chatPassword;
    final bytes = utf8.encode(combinedString);
    final digest = sha256.convert(bytes);

    return encrypt.Key(Uint8List.fromList(digest.bytes));
  }

  Future<String> encryptData(String rawText, String chatPassword) async {
    final key = await _deriveAESKey(chatPassword);

    final iv = encrypt.IV.fromSecureRandom(16);
    final encrypter = encrypt.Encrypter(encrypt.AES(key));

    final encrypted = encrypter.encrypt(rawText, iv: iv);

    final ivBytes = iv.bytes;
    final cipherBytes = encrypted.bytes;

    final payload = Uint8List(ivBytes.length + cipherBytes.length);
    payload.setRange(0, ivBytes.length, ivBytes);
    payload.setRange(ivBytes.length, payload.length, cipherBytes);

    return base64Encode(payload);
  }

  Future<String> decryptData(String combinedBase64, String chatPassword) async {
    final key = await _deriveAESKey(chatPassword);
    final payloadBytes = base64Decode(combinedBase64);

    if (payloadBytes.length < 16) {
      throw Exception('Invalid encrypted payload (too short).');
    }

    final ivBytes = payloadBytes.sublist(0, 16);
    final cipherBytes = payloadBytes.sublist(16);

    final iv = encrypt.IV(Uint8List.fromList(ivBytes));
    final encrypted = encrypt.Encrypted(Uint8List.fromList(cipherBytes));
    final encrypter = encrypt.Encrypter(encrypt.AES(key));

    return encrypter.decrypt(encrypted, iv: iv);
  }

  Future<String> encryptBytesData(
    Uint8List rawBytes,
    String chatPassword,
  ) async {
    final key = await _deriveAESKey(chatPassword);

    final iv = encrypt.IV.fromSecureRandom(16);
    final encrypter = encrypt.Encrypter(encrypt.AES(key));

    final encrypted = encrypter.encryptBytes(rawBytes, iv: iv);

    final ivBytes = iv.bytes;
    final cipherBytes = encrypted.bytes;

    final payload = Uint8List(ivBytes.length + cipherBytes.length);
    payload.setRange(0, ivBytes.length, ivBytes);
    payload.setRange(ivBytes.length, payload.length, cipherBytes);

    return base64Encode(payload);
  }

  Future<Uint8List> decryptBytesData(
    String combinedBase64,
    String chatPassword,
  ) async {
    final key = await _deriveAESKey(chatPassword);
    final payloadBytes = base64Decode(combinedBase64);

    if (payloadBytes.length < 16) {
      throw Exception('Invalid encrypted payload (too short).');
    }

    final ivBytes = payloadBytes.sublist(0, 16);
    final cipherBytes = payloadBytes.sublist(16);

    final iv = encrypt.IV(Uint8List.fromList(ivBytes));
    final encrypted = encrypt.Encrypted(Uint8List.fromList(cipherBytes));
    final encrypter = encrypt.Encrypter(encrypt.AES(key));

    final decryptedBytes = encrypter.decryptBytes(encrypted, iv: iv);
    return Uint8List.fromList(decryptedBytes);
  }
}
