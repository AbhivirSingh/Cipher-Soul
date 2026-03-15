import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/services/encryption_service.dart';
import '../../../data/diary_model.dart';

class DiaryProvider extends ChangeNotifier {
  final EncryptionService _encryptionService = EncryptionService();

  List<DiaryModel> _entries = [];
  bool _isLoading = true;

  List<DiaryModel> get entries => _entries;
  bool get isLoading => _isLoading;

  DiaryProvider() {
    _loadLocalEntries();
  }

  /// Scans the local app documents directory for encrypted entry files
  Future<void> _loadLocalEntries() async {
    _isLoading = true;
    notifyListeners();

    try {
      final docDir = await getApplicationDocumentsDirectory();
      final vaultDir = Directory('${docDir.path}/vault');

      if (!await vaultDir.exists()) {
        await vaultDir.create();
      }

      final files = vaultDir.listSync();
      final loadedEntries = <DiaryModel>[];

      for (var fileEntity in files) {
        if (fileEntity is File && fileEntity.path.endsWith('.enc')) {
          final isAudio = fileEntity.path.contains('audio_');

          // File name format: entry_<timestamp>.enc OR entry_audio_<timestamp>.enc
          final filename = fileEntity.uri.pathSegments.last;
          final timestampStr = filename
              .replaceAll('entry_audio_', '')
              .replaceAll('entry_', '')
              .replaceAll('.enc', '');

          final timestamp = int.tryParse(timestampStr);
          if (timestamp != null) {
            final encryptedContent = await fileEntity.readAsString();
            loadedEntries.add(
              DiaryModel(
                id: timestampStr,
                createdAt: DateTime.fromMillisecondsSinceEpoch(timestamp),
                encryptedContent: encryptedContent,
                isAudio: isAudio,
              ),
            );
          }
        }
      }

      // Sort newest first
      loadedEntries.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      _entries = loadedEntries;
    } catch (e) {
      // Handle or log error appropriately
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Encrypts raw text and saves the payload to the local file system
  Future<void> addEncryptedEntry(String rawContent, String chatPassword) async {
    // 1. Generate encrypted payload (IV + Ciphertext)
    final encryptedPayload = await _encryptionService.encryptData(
      rawContent,
      chatPassword,
    );

    // 2. Determine file path
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final docDir = await getApplicationDocumentsDirectory();
    final vaultDir = Directory('${docDir.path}/vault');
    if (!await vaultDir.exists()) {
      await vaultDir.create();
    }

    final file = File('${vaultDir.path}/entry_$timestamp.enc');

    // 3. Write purely the encrypted payload to disk (raw Text never touches disk here)
    await file.writeAsString(encryptedPayload);

    // 4. Update memory state immediately for UI
    final newEntry = DiaryModel(
      id: timestamp.toString(),
      createdAt: DateTime.fromMillisecondsSinceEpoch(timestamp),
      encryptedContent: encryptedPayload,
    );
    _entries.insert(0, newEntry);
    notifyListeners();
  }

  /// Encrypts raw file bytes (audio) directly to '.enc', then actively deletes the original file.
  Future<void> addAudioEncryptedEntry(
    String tempAudioPath,
    String chatPassword,
  ) async {
    final tempFile = File(tempAudioPath);
    if (!await tempFile.exists()) {
      throw Exception('Recording file not found.');
    }

    final rawBytes = await tempFile.readAsBytes();

    // 1. Generate encrypted payload for audio bytes
    final encryptedPayload = await _encryptionService.encryptBytesData(
      rawBytes,
      chatPassword,
    );

    // 2. Determine file path and name convention
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final docDir = await getApplicationDocumentsDirectory();
    final vaultDir = Directory('${docDir.path}/vault');
    if (!await vaultDir.exists()) {
      await vaultDir.create();
    }

    final secureFile = File('${vaultDir.path}/entry_audio_$timestamp.enc');

    // 3. Write encrypted string payload to vault
    await secureFile.writeAsString(encryptedPayload);

    // 4. DESTROY raw unencrypted audio immediately.
    await tempFile.delete();

    // 5. Update UI
    final newEntry = DiaryModel(
      id: timestamp.toString(),
      createdAt: DateTime.fromMillisecondsSinceEpoch(timestamp),
      encryptedContent: encryptedPayload,
      isAudio: true,
    );

    _entries.insert(0, newEntry);
    notifyListeners();
  }

  /// Decrypts a specific entry's payload and returns the raw string in-memory
  Future<String> decryptEntry(DiaryModel entry, String chatPassword) async {
    return await _encryptionService.decryptData(
      entry.encryptedContent,
      chatPassword,
    );
  }

  /// Decrypts a specific embedded audio payload to purely raw Uint8List in-memory.
  Future<Uint8List> decryptAudioEntry(
    DiaryModel entry,
    String chatPassword,
  ) async {
    return await _encryptionService.decryptBytesData(
      entry.encryptedContent,
      chatPassword,
    );
  }
}
