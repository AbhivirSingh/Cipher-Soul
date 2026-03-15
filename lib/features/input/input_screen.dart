import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../shared/widgets/cipher_bottom_nav.dart';
import '../../shared/widgets/glass_list_tile.dart';
import '../notes/notes_screen.dart';
import '../voice/voice_input_screen.dart';

class InputScreen extends StatelessWidget {
  const InputScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ── Night sky background
          Image.asset('assets/images/night_sky_bg.png', fit: BoxFit.cover),
          Container(color: Colors.black.withValues(alpha: 0.5)),

          SafeArea(
            bottom: false,
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const SizedBox(height: 16),

                        // ── Heading
                        Text(
                          'What Notes\nDo you Want??',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.inter(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            height: 1.2,
                          ),
                        )
                            .animate()
                            .fadeIn(duration: 400.ms)
                            .slideY(begin: -0.1),

                        const SizedBox(height: 20),

                        // ── Search bar
                        Container(
                          height: 48,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.92),
                            borderRadius: BorderRadius.circular(50),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.search,
                                  color: Colors.grey[500], size: 20),
                              const SizedBox(width: 10),
                              Text('Search...',
                                  style: GoogleFonts.inter(
                                      color: Colors.grey[500], fontSize: 14)),
                            ],
                          ),
                        ).animate(delay: 100.ms).fadeIn(),

                        const SizedBox(height: 24),

                        // ── Option tiles
                        GlassListTile(
                          icon: Icons.camera_alt_outlined,
                          label: 'Camera',
                          onTap: () {},
                        ).animate(delay: 150.ms).fadeIn().slideX(begin: 0.05),

                        GlassListTile(
                          icon: Icons.gesture,
                          label: 'Drawing Sketch',
                          onTap: () => Navigator.push(
                            context,
                            _slide(const NotesScreen()),
                          ),
                        ).animate(delay: 200.ms).fadeIn().slideX(begin: 0.05),

                        GlassListTile(
                          icon: Icons.mic_outlined,
                          label: 'Audio File',
                          onTap: () => Navigator.push(
                            context,
                            _slide(const VoiceInputScreen()),
                          ),
                        ).animate(delay: 250.ms).fadeIn().slideX(begin: 0.05),

                        // 4th option renamed "Text Diary" per directive
                        GlassListTile(
                          icon: Icons.attach_file_rounded,
                          label: 'Text Diary',
                          onTap: () => Navigator.push(
                            context,
                            _slide(const NotesScreen()),
                          ),
                        ).animate(delay: 300.ms).fadeIn().slideX(begin: 0.05),

                        GlassListTile(
                          icon: Icons.lock_outline_rounded,
                          label: 'Private Notes',
                          onTap: () {},
                        ).animate(delay: 350.ms).fadeIn().slideX(begin: 0.05),

                        const SizedBox(height: 28),

                        // ── Notes / Task pill buttons
                        Row(
                          children: [
                            _PillButton(
                              icon: Icons.crop_square_rounded,
                              label: 'Notes',
                              onTap: () {},
                            ),
                            const SizedBox(width: 12),
                            _PillButton(
                              icon: Icons.format_list_bulleted_rounded,
                              label: 'Task',
                              onTap: () {},
                            ),
                          ],
                        ).animate(delay: 400.ms).fadeIn(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Bottom Nav
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: CipherBottomNav(
              currentIndex: 2, // + is active
              onTap: (i) {
                if (i != 2) Navigator.pop(context);
              },
            ),
          ),
        ],
      ),
    );
  }

  PageRoute _slide(Widget page) => PageRouteBuilder(
        pageBuilder: (_, a, __) => page,
        transitionsBuilder: (_, anim, __, child) => SlideTransition(
          position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
              .animate(CurvedAnimation(parent: anim, curve: Curves.easeOut)),
          child: child,
        ),
        transitionDuration: const Duration(milliseconds: 350),
      );
}

class _PillButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _PillButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 48,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(50),
            border: Border.all(color: Colors.white24),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white70, size: 18),
              const SizedBox(width: 8),
              Text(label,
                  style: GoogleFonts.inter(
                      color: Colors.white70,
                      fontSize: 14,
                      fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ),
    );
  }
}
