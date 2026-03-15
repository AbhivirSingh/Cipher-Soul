import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'voice_recording_screen.dart';

class VoiceInputScreen extends StatefulWidget {
  const VoiceInputScreen({super.key});

  @override
  State<VoiceInputScreen> createState() => _VoiceInputScreenState();
}

class _VoiceInputScreenState extends State<VoiceInputScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.92, end: 1.08).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      body: SafeArea(
        child: Column(
          children: [
            // ── AppBar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.arrow_back,
                        color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'CIPHER-SOUL',
                    style: GoogleFonts.orbitron(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 2,
                    ),
                  ),
                  const Spacer(),
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: const Color(0xFF2A2A3A),
                    child: Text('A',
                        style: GoogleFonts.inter(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 14)),
                  ),
                ],
              ),
            ),

            const Spacer(),

            // ── "I'm listening" subtitle
            Text(
              "I'm listening",
              style: GoogleFonts.inter(
                fontSize: 18,
                color: Colors.white70,
                fontWeight: FontWeight.w300,
              ),
            ).animate().fadeIn(duration: 600.ms),

            const SizedBox(height: 36),

            // ── Glowing orb with pulse animation
            AnimatedBuilder(
              animation: _pulseAnimation,
              builder: (_, child) => Transform.scale(
                scale: _pulseAnimation.value,
                child: child,
              ),
              child: Image.asset(
                'assets/images/glowing_orb.png',
                width: 220,
                height: 220,
                fit: BoxFit.contain,
              ),
            ).animate().fadeIn(duration: 800.ms).scale(
                  begin: const Offset(0.8, 0.8),
                  duration: 800.ms,
                  curve: Curves.easeOutBack,
                ),

            const SizedBox(height: 40),

            // ── Transcript text
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 36),
              child: RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: GoogleFonts.inter(fontSize: 18, height: 1.5),
                  children: const [
                    TextSpan(
                      text:
                          "I'm having anxiety about my\ncareer, can you help me\n",
                      style: TextStyle(color: Colors.white),
                    ),
                    TextSpan(
                      text: 'dealing with it ?',
                      style: TextStyle(color: Colors.white38),
                    ),
                  ],
                ),
              ),
            ).animate(delay: 300.ms).fadeIn(duration: 600.ms),

            const Spacer(),

            // ── Bottom controls
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 32),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Transcript icon
                  _ControlButton(
                    icon: Icons.text_snippet_outlined,
                    onTap: () {},
                    size: 48,
                  ),

                  // Mic button with ripple rings
                  GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      PageRouteBuilder(
                        pageBuilder: (_, a, __) => const VoiceRecordingScreen(),
                        transitionsBuilder: (_, anim, __, child) =>
                            FadeTransition(opacity: anim, child: child),
                        transitionDuration: const Duration(milliseconds: 400),
                      ),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Outer rings
                        for (double r in [70, 55])
                          Container(
                            width: r,
                            height: r,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border:
                                  Border.all(color: Colors.white12, width: 1),
                            ),
                          ),
                        // Mic button
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.12),
                            border:
                                Border.all(color: Colors.white30, width: 1.5),
                          ),
                          child: const Icon(Icons.mic_rounded,
                              color: Colors.white, size: 26),
                        ),
                      ],
                    ),
                  ),

                  // Cancel button
                  _ControlButton(
                    icon: Icons.close_rounded,
                    onTap: () => Navigator.pop(context),
                    size: 48,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final double size;

  const _ControlButton({
    required this.icon,
    required this.onTap,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFF1E2A3A),
          border: Border.all(color: Colors.white12),
        ),
        child: Icon(icon, color: Colors.white70, size: size * 0.45),
      ),
    );
  }
}
