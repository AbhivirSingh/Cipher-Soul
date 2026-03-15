import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../shared/widgets/cipher_bottom_nav.dart';
import '../../shared/widgets/featured_card.dart';
import '../../shared/widgets/featured_list_item.dart';
import '../../shared/widgets/password_dialog.dart';
import '../input/input_screen.dart';
import '../notes/notes_screen.dart';
import '../voice/voice_player_screen.dart';
import 'package:provider/provider.dart';
import '../notes/providers/diary_provider.dart';
import '../../data/diary_model.dart';
import 'package:intl/intl.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _navIndex = 0;

  void _onNavTap(int index) {
    if (index == 2) {
      // Center + FAB → Input screen
      Navigator.push(
        context,
        PageRouteBuilder(
          pageBuilder: (_, a, __) => const InputScreen(),
          transitionsBuilder: (_, anim, __, child) => SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOut)),
            child: child,
          ),
          transitionDuration: const Duration(milliseconds: 380),
        ),
      );
      return;
    }
    setState(() => _navIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0C1E),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ── Night sky background
          Image.asset('assets/images/night_sky_bg.png', fit: BoxFit.cover),
          Container(color: const Color(0x990A0C1E)),

          // ── Main scroll content
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Top row: avatar + bell
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            CircleAvatar(
                              radius: 22,
                              backgroundColor: const Color(0xFF4A4A6A),
                              child: Text(
                                'A',
                                style: GoogleFonts.inter(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 18,
                                ),
                              ),
                            ),
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withValues(alpha: 0.1),
                                border: Border.all(
                                  color: Colors.white24,
                                  width: 1,
                                ),
                              ),
                              child: const Icon(
                                Icons.notifications_outlined,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ],
                        ).animate().fadeIn(duration: 500.ms),

                        const SizedBox(height: 16),

                        // ── Greeting
                        Text(
                          'Hello, Abhivir!',
                          style: GoogleFonts.inter(
                            fontSize: 32,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ).animate(delay: 100.ms).fadeIn().slideY(begin: 0.1),

                        const SizedBox(height: 16),

                        // ── Search bar
                        Container(
                          height: 46,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(50),
                            border: Border.all(color: Colors.white12),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.search,
                                color: Colors.white38,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'Search...',
                                style: GoogleFonts.inter(
                                  color: Colors.white38,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ).animate(delay: 150.ms).fadeIn(),

                        const SizedBox(height: 20),

                        // ── Continue / Reading cards
                        const Row(
                          children: [
                            FeaturedCard(
                              title: 'Continue to\nWritee !',
                              duration: '15 min',
                              isPrimary: true,
                            ),
                            SizedBox(width: 12),
                            FeaturedCard(
                              title: 'Get Back\nto Reading',
                              duration: '10 min',
                            ),
                          ],
                        ).animate(delay: 200.ms).fadeIn().slideY(begin: 0.08),

                        const SizedBox(height: 24),

                        // ── Entries List header
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Vault Entries',
                              style: GoogleFonts.inter(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              'See all',
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                color: const Color(0xFF9B8FF5),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ).animate(delay: 250.ms).fadeIn(),

                        const SizedBox(height: 12),

                        // ── Vault entries mapping
                        Consumer<DiaryProvider>(
                          builder: (context, diaryProvider, child) {
                            if (diaryProvider.isLoading) {
                              return const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(20),
                                  child: CircularProgressIndicator(
                                    color: Color(0xFF9B8FF5),
                                  ),
                                ),
                              );
                            }

                            if (diaryProvider.entries.isEmpty) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 20,
                                ),
                                child: Center(
                                  child: Text(
                                    'No secure entries yet.',
                                    style: GoogleFonts.inter(
                                      color: Colors.white54,
                                    ),
                                  ),
                                ),
                              ).animate().fadeIn();
                            }

                            return Column(
                              children: diaryProvider.entries.map<Widget>((
                                DiaryModel entry,
                              ) {
                                String title = entry.isAudio
                                    ? 'Encrypted Audio Info'
                                    : 'Encrypted Note Session';
                                String dateLabel = DateFormat(
                                  'MMM d, h:mm a',
                                ).format(entry.createdAt);

                                return GestureDetector(
                                  onTap: () async {
                                    final pwd = await showPasswordDialog(
                                      context,
                                      title: 'Enter Vault Key to Decrypt',
                                    );
                                    if (pwd != null &&
                                        pwd.isNotEmpty &&
                                        context.mounted) {
                                      try {
                                        if (entry.isAudio) {
                                          final rawBytes = await context
                                              .read<DiaryProvider>()
                                              .decryptAudioEntry(entry, pwd);
                                          if (context.mounted) {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    VoicePlayerScreen(
                                                      audioBytes: rawBytes,
                                                    ),
                                              ),
                                            );
                                          }
                                        } else {
                                          final rawData = await context
                                              .read<DiaryProvider>()
                                              .decryptEntry(entry, pwd);
                                          if (context.mounted) {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) => NotesScreen(
                                                  initialData: rawData,
                                                ),
                                              ),
                                            );
                                          }
                                        }
                                      } catch (e) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'Decryption failed. Invalid Key?',
                                            ),
                                          ),
                                        );
                                      }
                                    }
                                  },
                                  child: FeaturedListItem(
                                    title: title,
                                    tags: [
                                      dateLabel,
                                      entry.isAudio ? 'Audio' : 'Note',
                                    ],
                                    isHighlighted: entry.isAudio,
                                  ),
                                ).animate().fadeIn();
                              }).toList(),
                            );
                          },
                        ),
                      ].animate(interval: 50.ms).fadeIn(duration: 400.ms),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Bottom Nav pinned
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: CipherBottomNav(currentIndex: _navIndex, onTap: _onNavTap),
          ),
        ],
      ),
    );
  }
}
