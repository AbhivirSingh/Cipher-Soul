import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// A list item for the "Featured for you" section on the Home screen.
class FeaturedListItem extends StatelessWidget {
  final String title;
  final List<String> tags;
  final bool isHighlighted; // white card variant

  const FeaturedListItem({
    super.key,
    required this.title,
    required this.tags,
    this.isHighlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isHighlighted ? Colors.white : const Color(0xFF1E1E2A),
        borderRadius: BorderRadius.circular(16),
        boxShadow: isHighlighted
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isHighlighted ? Colors.black87 : Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  children: tags
                      .map((tag) => _TagChip(
                            label: tag,
                            isHighlighted: isHighlighted,
                          ))
                      .toList(),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isHighlighted
                  ? const Color(0xFF6C5CE7)
                  : Colors.white.withValues(alpha: 0.15),
            ),
            child: const Icon(Icons.play_arrow_rounded,
                color: Colors.white, size: 22),
          ),
        ],
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  final String label;
  final bool isHighlighted;

  const _TagChip({required this.label, required this.isHighlighted});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: isHighlighted
            ? const Color(0xFFE8E8F0)
            : Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: isHighlighted
            ? null
            : Border.all(
                color: Colors.white.withValues(alpha: 0.2), width: 0.5),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 11,
          color: isHighlighted ? const Color(0xFF6C5CE7) : Colors.white70,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
