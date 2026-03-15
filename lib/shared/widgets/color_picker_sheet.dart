import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Color picker bottom sheet matching the Figma Sketch/Colors panel.
class ColorPickerSheet extends StatefulWidget {
  final Color initialColor;
  final ValueChanged<Color> onColorChanged;

  const ColorPickerSheet({
    super.key,
    required this.initialColor,
    required this.onColorChanged,
  });

  @override
  State<ColorPickerSheet> createState() => _ColorPickerSheetState();
}

class _ColorPickerSheetState extends State<ColorPickerSheet> {
  int _tabIndex = 0; // 0=Grid, 1=Spectrum, 2=Sliders
  late Color _selected;
  double _opacity = 1.0;

  final List<Color> _presets = [
    Colors.black,
    const Color(0xFF4285F4),
    Colors.green,
    Colors.amber,
    Colors.red,
  ];

  @override
  void initState() {
    super.initState();
    _selected = widget.initialColor;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF2C2C2E),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Row(
            children: [
              const Icon(Icons.edit, color: Color(0xFF4285F4), size: 20),
              const Spacer(),
              Text('Colors',
                  style: GoogleFonts.inter(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 16)),
              const Spacer(),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 26,
                  height: 26,
                  decoration: const BoxDecoration(
                      shape: BoxShape.circle, color: Color(0xFF3A3A3C)),
                  child: const Icon(Icons.close, color: Colors.white, size: 16),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Tabs
          Container(
            height: 34,
            decoration: BoxDecoration(
              color: const Color(0xFF3A3A3C),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                _Tab(
                    label: 'Grid',
                    index: 0,
                    currentIndex: _tabIndex,
                    onTap: (i) => setState(() => _tabIndex = i)),
                _Tab(
                    label: 'Spectrum',
                    index: 1,
                    currentIndex: _tabIndex,
                    onTap: (i) => setState(() => _tabIndex = i)),
                Container(width: 1, color: Colors.white24),
                _Tab(
                    label: 'Sliders',
                    index: 2,
                    currentIndex: _tabIndex,
                    onTap: (i) => setState(() => _tabIndex = i)),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Color grid (always shown for Grid tab)
          if (_tabIndex == 0) _buildColorGrid(),

          const SizedBox(height: 12),

          // Opacity label
          Text('OPACITY',
              style: GoogleFonts.inter(
                  color: Colors.white54, fontSize: 11, letterSpacing: 1.2)),
          const SizedBox(height: 6),

          // Opacity slider row
          Row(
            children: [
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 20,
                    thumbShape:
                        const RoundSliderThumbShape(enabledThumbRadius: 12),
                    overlayShape: SliderComponentShape.noOverlay,
                  ),
                  child: Slider(
                    value: _opacity,
                    onChanged: (v) => setState(() => _opacity = v),
                    activeColor: Colors.white,
                    inactiveColor: Colors.white24,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 52,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${(_opacity * 100).round()}%',
                  style: GoogleFonts.inter(
                      fontSize: 12,
                      color: Colors.black,
                      fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Preset colors + selected swatch
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: _selected,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(width: 12),
              ..._presets.map((c) => GestureDetector(
                    onTap: () {
                      setState(() => _selected = c);
                      widget.onColorChanged(c);
                    },
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: c,
                          border: _selected == c
                              ? Border.all(color: Colors.white, width: 2)
                              : null,
                        ),
                      ),
                    ),
                  )),
              GestureDetector(
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white38),
                  ),
                  child: const Icon(Icons.add, color: Colors.white54, size: 18),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildColorGrid() {
    // HSL color grid — 12 columns, varied hues and lightness rows
    const cols = 12;
    const rows = 8;
    return SizedBox(
      height: rows * 20.0,
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: cols,
          crossAxisSpacing: 1,
          mainAxisSpacing: 1,
        ),
        itemCount: cols * rows,
        itemBuilder: (_, i) {
          final col = i % cols;
          final row = i ~/ cols;
          Color c;
          if (row == 0) {
            // Greyscale top row
            final v = 1.0 - col / (cols - 1);
            c = Color.fromARGB(
                255, (v * 255).round(), (v * 255).round(), (v * 255).round());
          } else {
            final hue = col / cols * 360.0;
            final lightness = 0.85 - (row - 1) / rows * 0.65;
            c = HSLColor.fromAHSL(1, hue, 0.85, lightness).toColor();
          }
          return GestureDetector(
            onTap: () {
              setState(() => _selected = c);
              widget.onColorChanged(c);
            },
            child: Container(color: c),
          );
        },
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  final String label;
  final int index;
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _Tab({
    required this.label,
    required this.index,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final active = index == currentIndex;
    return Expanded(
      child: GestureDetector(
        onTap: () => onTap(index),
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: active ? Colors.black : Colors.white54,
              fontWeight: active ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}
