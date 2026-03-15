import 'dart:math';
import 'package:flutter/material.dart';

/// Animated audio waveform using CustomPainter.
/// Draws bars with blue (left), red/coral (center), blue-dotted (right).
class AudioWaveformWidget extends StatefulWidget {
  const AudioWaveformWidget({super.key});

  @override
  State<AudioWaveformWidget> createState() => _AudioWaveformWidgetState();
}

class _AudioWaveformWidgetState extends State<AudioWaveformWidget>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  final Random _random = Random(42);
  late List<double> _baseHeights;

  @override
  void initState() {
    super.initState();
    _baseHeights = List.generate(60, (i) => 0.2 + _random.nextDouble() * 0.8);
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return CustomPaint(
          painter: _WaveformPainter(
            heights: _baseHeights,
            animValue: _controller.value,
            random: _random,
          ),
          child: const SizedBox(height: 80, width: double.infinity),
        );
      },
    );
  }
}

class _WaveformPainter extends CustomPainter {
  final List<double> heights;
  final double animValue;
  final Random random;

  _WaveformPainter({
    required this.heights,
    required this.animValue,
    required this.random,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final count = heights.length;
    const double barWidth = 3.0;
    final gap = (size.width - count * barWidth) / (count + 1);

    for (int i = 0; i < count; i++) {
      // Determine color zone
      final Color color;
      if (i < count * 0.35) {
        color = const Color(0xFF2D9CDB); // blue left
      } else if (i < count * 0.65) {
        color = i % 3 == 0
            ? Colors.white70
            : const Color(0xFFE57373); // red/white center
      } else {
        color = const Color(0xFF2D9CDB); // blue right
      }

      final paint = Paint()
        ..color = color
        ..strokeWidth = barWidth
        ..strokeCap = StrokeCap.round;

      // Animate height with slight oscillation
      final phase = i / count * pi * 2;
      final animFactor = 0.85 + 0.15 * sin(phase + animValue * pi * 2);
      final barHeight = (heights[i] * animFactor).clamp(0.1, 1.0) * size.height;

      final x = gap + i * (barWidth + gap) + barWidth / 2;
      final topY = (size.height - barHeight) / 2;
      final bottomY = topY + barHeight;

      if (i >= count * 0.7) {
        // dotted right side
        final dotCount = (barHeight / 5).floor();
        for (int d = 0; d < dotCount; d++) {
          canvas.drawCircle(
            Offset(x, topY + d * 5 + 2),
            1.2,
            paint,
          );
        }
      } else {
        canvas.drawLine(Offset(x, topY), Offset(x, bottomY), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_WaveformPainter old) => old.animValue != animValue;
}
