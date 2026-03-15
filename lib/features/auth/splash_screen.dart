import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import 'auth_gate.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  double _dragPosition = 0;
  final double _maxDrag = 200;
  bool _navigating = false;

  void _onDragUpdate(DragUpdateDetails d) {
    setState(() {
      _dragPosition = (_dragPosition + d.delta.dx).clamp(0, _maxDrag);
    });
    if (_dragPosition >= _maxDrag && !_navigating) {
      _navigating = true;
      HapticFeedback.heavyImpact();
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (_, a, __) => const AuthGate(),
          transitionsBuilder: (_, anim, __, child) =>
              FadeTransition(opacity: anim, child: child),
          transitionDuration: const Duration(milliseconds: 600),
        ),
      );
    }
  }

  void _onDragEnd(DragEndDetails _) {
    if (_dragPosition < _maxDrag) {
      setState(() => _dragPosition = 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final progress = _dragPosition / _maxDrag;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SizedBox(
          width: double.infinity,
          height: double.infinity,
          child: Column(
            children: [
              // ── Top spacer
              SizedBox(height: screenHeight * 0.06),

              // ── 3D Padlock
              Image.asset(
                    'assets/images/padlock_3d.png',
                    width: 220,
                    height: 220,
                    fit: BoxFit.contain,
                  )
                  .animate()
                  .fadeIn(duration: 900.ms)
                  .scale(
                    begin: const Offset(0.85, 0.85),
                    duration: 900.ms,
                    curve: Curves.easeOutBack,
                  ),

              SizedBox(height: screenHeight * 0.05),

              // ── Brand Name
              Text('CIPHER-SOUL', style: AppTextStyles.brandTitle(28))
                  .animate(delay: 400.ms)
                  .fadeIn(duration: 700.ms)
                  .shimmer(
                    delay: 1200.ms,
                    duration: 2200.ms,
                    color: AppColors.accentTeal.withValues(alpha: 0.5),
                  ),

              SizedBox(height: screenHeight * 0.01),

              // ── Tagline
              Text(
                'Your private vault, encrypted.',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w300,
                  letterSpacing: 0.5,
                ),
              ).animate(delay: 700.ms).fadeIn(duration: 600.ms),

              const Spacer(),

              // ── Slide to Start
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 36),
                child: _SlideToStart(
                  progress: progress,
                  maxDrag: _maxDrag,
                  dragPosition: _dragPosition,
                  onDragUpdate: _onDragUpdate,
                  onDragEnd: _onDragEnd,
                ),
              ).animate(delay: 1000.ms).fadeIn(duration: 600.ms),

              SizedBox(height: screenHeight * 0.06),
            ],
          ),
        ),
      ),
    );
  }
}

class _SlideToStart extends StatelessWidget {
  final double progress;
  final double maxDrag;
  final double dragPosition;
  final GestureDragUpdateCallback onDragUpdate;
  final GestureDragEndCallback onDragEnd;

  const _SlideToStart({
    required this.progress,
    required this.maxDrag,
    required this.dragPosition,
    required this.onDragUpdate,
    required this.onDragEnd,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 58,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(50),
        color: const Color(0xFF2C2C2E),
        border: Border.all(color: AppColors.glassBorder, width: 1),
      ),
      child: Stack(
        alignment: Alignment.centerLeft,
        children: [
          // Fill track
          AnimatedContainer(
            duration: const Duration(milliseconds: 50),
            width: 58 + dragPosition,
            height: 58,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(50),
              gradient: LinearGradient(
                colors: [
                  AppColors.accentTeal.withValues(alpha: 0.25),
                  Colors.transparent,
                ],
              ),
            ),
          ),

          // Label
          Center(
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 200),
              opacity: 1 - (progress * 1.5).clamp(0.0, 1.0),
              child: Text(
                'Slide to start',
                style: AppTextStyles.bodySecondary.copyWith(
                  fontSize: 14,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),

          // Draggable thumb
          GestureDetector(
            onHorizontalDragUpdate: onDragUpdate,
            onHorizontalDragEnd: onDragEnd,
            child: Padding(
              padding: EdgeInsets.only(left: dragPosition + 4),
              child: Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF3A3A3C),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.15),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.chevron_right_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
