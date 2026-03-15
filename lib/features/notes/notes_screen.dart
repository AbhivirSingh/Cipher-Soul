import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../shared/widgets/color_picker_sheet.dart';
import 'dart:convert';
import 'package:provider/provider.dart';
import '../../shared/widgets/password_dialog.dart';
import 'providers/diary_provider.dart';

class NotesScreen extends StatefulWidget {
  final String? initialData;
  const NotesScreen({super.key, this.initialData});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  Color _penColor = Colors.white;
  int _selectedTool =
      0; // 0=pen, 1=ink, 2=highlight-yellow, 3=highlight-pink, 4=marker, 5=ruler, 6=blue-pen
  final List<_Stroke> _strokes = [];
  _Stroke? _current;

  @override
  void initState() {
    super.initState();
    if (widget.initialData != null) {
      _loadStrokes(widget.initialData!);
    }
  }

  void _loadStrokes(String data) {
    try {
      final list = jsonDecode(data) as List;
      for (final item in list) {
        final color = Color(item['c'] as int);
        final pointsList = item['p'] as List;
        final points = pointsList
            .map(
              (p) => Offset(
                (p['x'] as num).toDouble(),
                (p['y'] as num).toDouble(),
              ),
            )
            .toList();
        _strokes.add(_Stroke(color: color, points: points));
      }
    } catch (e) {
      debugPrint('Failed to load strokes: $e');
    }
  }

  String _saveStrokes() {
    final list = _strokes
        .map(
          (s) => {
            'c': s.color.value,
            'p': s.points.map((p) => {'x': p.dx, 'y': p.dy}).toList(),
          },
        )
        .toList();
    return jsonEncode(list);
  }

  void _onSave() async {
    final pwd = await showPasswordDialog(context, title: 'Enter Vault Key');
    if (pwd != null && pwd.isNotEmpty && mounted) {
      final data = _saveStrokes();
      await context.read<DiaryProvider>().addEncryptedEntry(data, pwd);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Note encrypted and saved.')),
        );
        Navigator.pop(context);
      }
    }
  }

  void _onPanStart(DragStartDetails d) {
    setState(() {
      _current = _Stroke(color: _penColor, points: [d.localPosition]);
      _strokes.add(_current!);
    });
  }

  void _onPanUpdate(DragUpdateDetails d) {
    setState(() => _current?.points.add(d.localPosition));
  }

  void _onPanEnd(DragEndDetails _) {
    setState(() => _current = null);
  }

  void _openColorPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => ColorPickerSheet(
        initialColor: _penColor,
        onColorChanged: (c) => setState(() => _penColor = c),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Night sky background
          Image.asset('assets/images/night_sky_bg.png', fit: BoxFit.cover),
          Container(color: Colors.black.withValues(alpha: 0.6)),

          SafeArea(
            child: Column(
              children: [
                // ── AppBar row
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.chevron_left_rounded,
                              color: Colors.white,
                              size: 28,
                            ),
                            Text(
                              'Notes',
                              style: GoogleFonts.inter(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                        onPressed: widget.initialData == null ? _onSave : null,
                      ),
                    ],
                  ),
                ),

                // ── Canvas
                Expanded(
                  child: GestureDetector(
                    onPanStart: _onPanStart,
                    onPanUpdate: _onPanUpdate,
                    onPanEnd: _onPanEnd,
                    child: CustomPaint(
                      painter: _CanvasPainter(_strokes),
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),

                // ── Bottom toolbar
                Container(
                  height: 64,
                  color: Colors.black.withValues(alpha: 0.8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // Tool icons
                      ..._toolIcons.asMap().entries.map((e) {
                        final active = _selectedTool == e.key;
                        return GestureDetector(
                          onTap: () => setState(() {
                            _selectedTool = e.key;
                            _penColor = _toolColors[e.key];
                          }),
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              color: active
                                  ? Colors.white.withValues(alpha: 0.15)
                                  : Colors.transparent,
                            ),
                            child: Icon(
                              e.value,
                              color: active
                                  ? _toolColors[e.key]
                                  : Colors.white60,
                              size: 22,
                            ),
                          ),
                        );
                      }),

                      // Color circle
                      GestureDetector(
                        onTap: _openColorPicker,
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _penColor,
                            border: Border.all(
                              color: Colors.white54,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),

                      // + button
                      const Icon(Icons.add, color: Colors.white70, size: 24),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static const _toolIcons = [
    Icons.edit_outlined, // pen
    Icons.create_outlined, // ink pen
    Icons.highlight, // highlighter yellow
    Icons.brush_outlined, // highlighter pink
    Icons.format_paint_outlined, // marker
    Icons.straighten_outlined, // ruler
    Icons.draw_outlined, // blue pen
  ];

  static const _toolColors = [
    Colors.white,
    Colors.white70,
    Colors.amber,
    Colors.pinkAccent,
    Colors.orangeAccent,
    Colors.white54,
    Color(0xFF4285F4),
  ];
}

class _Stroke {
  final Color color;
  final List<Offset> points;
  _Stroke({required this.color, required this.points});
}

class _CanvasPainter extends CustomPainter {
  final List<_Stroke> strokes;
  _CanvasPainter(this.strokes);

  @override
  void paint(Canvas canvas, Size size) {
    for (final stroke in strokes) {
      if (stroke.points.length < 2) continue;
      final paint = Paint()
        ..color = stroke.color
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;
      final path = Path()..moveTo(stroke.points[0].dx, stroke.points[0].dy);
      for (final p in stroke.points.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_CanvasPainter old) => true;
}
