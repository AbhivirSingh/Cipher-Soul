import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../shared/widgets/audio_waveform_widget.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import '../../shared/widgets/password_dialog.dart';
import '../notes/providers/diary_provider.dart';

class VoiceRecordingScreen extends StatefulWidget {
  const VoiceRecordingScreen({super.key});

  @override
  State<VoiceRecordingScreen> createState() => _VoiceRecordingScreenState();
}

class _VoiceRecordingScreenState extends State<VoiceRecordingScreen> {
  final TextEditingController _titleController = TextEditingController(
    text: 'Add Title',
  );
  Timer? _timer;
  int _seconds = 602; // 00:10:02 as starting display value
  bool _isRunning = true;

  final _audioRecorder = AudioRecorder();
  String? _audioPath;

  @override
  void initState() {
    super.initState();
    _startRecording();
  }

  Future<void> _startRecording() async {
    if (await _audioRecorder.hasPermission()) {
      final dir = await getTemporaryDirectory();
      _audioPath =
          '${dir.path}/temp_${DateTime.now().millisecondsSinceEpoch}.m4a';
      await _audioRecorder.start(const RecordConfig(), path: _audioPath!);
      setState(() {
        _seconds = 0;
        _isRunning = true;
      });
      _startTimer();
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_isRunning) {
        setState(() => _seconds++);
      }
    });
  }

  Future<void> _toggleTimer() async {
    if (_isRunning) {
      await _audioRecorder.pause();
    } else {
      await _audioRecorder.resume();
    }
    setState(() => _isRunning = !_isRunning);
  }

  Future<void> _onSave() async {
    if (_isRunning) {
      await _toggleTimer();
    }
    await _audioRecorder.stop();
    if (_audioPath == null || !mounted) return;

    final pwd = await showPasswordDialog(context, title: 'Enter Vault Key');
    if (pwd != null && pwd.isNotEmpty && mounted) {
      await context.read<DiaryProvider>().addAudioEncryptedEntry(
        _audioPath!,
        pwd,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Audio encrypted and saved.')),
        );
        Navigator.pop(context); // Pop recording screen
        Navigator.pop(context); // Pop input screen
      }
    }
  }

  String get _formattedTime {
    final h = _seconds ~/ 3600;
    final m = (_seconds % 3600) ~/ 60;
    final s = _seconds % 60;
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _timer?.cancel();
    _audioRecorder.dispose();
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),

              // ── Back arrow
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: const Icon(
                  Icons.arrow_back,
                  color: Colors.white,
                  size: 24,
                ),
              ),

              const SizedBox(height: 20),

              // ── Editable title
              TextField(
                controller: _titleController,
                style: GoogleFonts.inter(
                  fontSize: 32,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                  isDense: true,
                ),
                onTap: () {
                  if (_titleController.text == 'Add Title') {
                    _titleController.clear();
                  }
                },
              ),

              const SizedBox(height: 32),

              // ── Waveform
              const AudioWaveformWidget(),

              const SizedBox(height: 32),

              // ── Timer
              Center(
                child: Text(
                  _formattedTime,
                  style: GoogleFonts.inter(
                    fontSize: 44,
                    fontWeight: FontWeight.w300,
                    color: const Color(0xFF8E8E93),
                    letterSpacing: 2,
                  ),
                ),
              ),

              const Spacer(),

              // ── Controls row
              Padding(
                padding: const EdgeInsets.only(bottom: 40),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // ✓ Confirm
                    _CircleControl(
                      icon: Icons.check_rounded,
                      color: const Color(0xFF1E3A5F),
                      iconColor: const Color(0xFF4285F4),
                      size: 56,
                      onTap: _onSave,
                    ),

                    const SizedBox(width: 20),

                    // Resume / Pause pill button (center)
                    GestureDetector(
                      onTap: _toggleTimer,
                      child: Container(
                        width: 120,
                        height: 56,
                        decoration: BoxDecoration(
                          color: const Color(0xFF4285F4),
                          borderRadius: BorderRadius.circular(50),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          _isRunning ? 'Pause' : 'Resume',
                          style: GoogleFonts.inter(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 20),

                    // × Cancel
                    _CircleControl(
                      icon: Icons.close_rounded,
                      color: const Color(0xFF1E3A5F),
                      iconColor: const Color(0xFFE57373),
                      size: 56,
                      onTap: () async {
                        await _audioRecorder.stop();
                        if (mounted) Navigator.pop(context);
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CircleControl extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color iconColor;
  final double size;
  final VoidCallback onTap;

  const _CircleControl({
    required this.icon,
    required this.color,
    required this.iconColor,
    required this.size,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        child: Icon(icon, color: iconColor, size: size * 0.45),
      ),
    );
  }
}
