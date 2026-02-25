import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:record/record.dart';

import '../logic/diary_provider.dart';

class AudioRecorderScreen extends StatefulWidget {
  const AudioRecorderScreen({super.key});

  @override
  State<AudioRecorderScreen> createState() => _AudioRecorderScreenState();
}

class _AudioRecorderScreenState extends State<AudioRecorderScreen> {
  final AudioRecorder _audioRecorder = AudioRecorder();

  bool _isRecording = false;
  bool _isEncrypting = false;
  String? _tempAudioPath;

  @override
  void dispose() {
    _audioRecorder.dispose();
    super.dispose();
  }

  Future<void> _startRecording() async {
    try {
      if (await Permission.microphone.request().isGranted) {
        final tempDir = await getTemporaryDirectory();
        _tempAudioPath =
            '${tempDir.path}/temp_record_${DateTime.now().millisecondsSinceEpoch}.m4a';

        await _audioRecorder.start(
          const RecordConfig(encoder: AudioEncoder.aacLc),
          path: _tempAudioPath!,
        );

        setState(() {
          _isRecording = true;
        });
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Microphone permission is required.')),
          );
        }
      }
    } catch (e) {
      debugPrint('Error starting recording: $e');
    }
  }

  Future<void> _stopRecordingAndSave() async {
    try {
      final path = await _audioRecorder.stop();
      setState(() {
        _isRecording = false;
      });

      if (path != null && mounted) {
        await _showSavePasswordPrompt(path);
      }
    } catch (e) {
      debugPrint('Error stopping recording: $e');
    }
  }

  Future<void> _showSavePasswordPrompt(String tempPath) async {
    final passwordController = TextEditingController();
    String? errorMessage;

    await showDialog(
      context: context,
      barrierDismissible: false, // Force them to deal with the file
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Save Audio Entry'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Enter a Chat Password to encrypt this audio memory.',
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: InputDecoration(
                      hintText: 'Password',
                      prefixIcon: const Icon(Icons.key),
                      errorText: errorMessage,
                    ),
                  ),
                  if (_isEncrypting) ...[
                    const SizedBox(height: 16),
                    const CircularProgressIndicator(color: Color(0xFF10B981)),
                    const SizedBox(height: 8),
                    const Text('Encrypting & Destroying temp file...'),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: _isEncrypting
                      ? null
                      : () async {
                          // If they cancel, destroy temp file
                          final tempFile = File(tempPath);
                          if (await tempFile.exists()) await tempFile.delete();
                          if (context.mounted) {
                            Navigator.pop(context); // Close dialog
                            Navigator.pop(context); // Close screen
                          }
                        },
                  child: const Text('Cancel & Discard'),
                ),
                ElevatedButton(
                  onPressed: _isEncrypting
                      ? null
                      : () async {
                          final pwd = passwordController.text.trim();
                          if (pwd.isEmpty) {
                            setDialogState(() {
                              errorMessage = 'Password cannot be empty.';
                            });
                            return;
                          }

                          setDialogState(() {
                            _isEncrypting = true;
                            errorMessage = null;
                          });

                          try {
                            final provider = context.read<DiaryProvider>();
                            await provider.addAudioEncryptedEntry(
                              tempPath,
                              pwd,
                            );

                            if (context.mounted) {
                              Navigator.pop(context); // dialog
                              Navigator.pop(context); // screen
                            }
                          } catch (e) {
                            setDialogState(() {
                              errorMessage = 'Encryption failed. Try again.';
                              _isEncrypting = false;
                            });
                          }
                        },
                  child: const Text('Encrypt & Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('New Audio Entry')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _isRecording ? Icons.mic : Icons.mic_none,
              size: 100,
              color: _isRecording ? Colors.redAccent : Colors.grey,
            ),
            const SizedBox(height: 32),
            Text(
              _isRecording ? 'Recording secure audio...' : 'Tap below to start',
              style: theme.textTheme.titleMedium?.copyWith(
                color: _isRecording ? Colors.redAccent : Colors.white,
              ),
            ),
            const SizedBox(height: 64),
            GestureDetector(
              onTap: _isRecording ? _stopRecordingAndSave : _startRecording,
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _isRecording
                      ? Colors.redAccent
                      : theme.colorScheme.primary,
                  boxShadow: [
                    BoxShadow(
                      color:
                          (_isRecording
                                  ? Colors.redAccent
                                  : theme.colorScheme.primary)
                              .withAlpha(80),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Icon(
                  _isRecording ? Icons.stop : Icons.mic,
                  size: 40,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
