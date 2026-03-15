import 'package:bip39/bip39.dart' as bip39;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_theme.dart';

class SeedPhraseSheet extends StatefulWidget {
  const SeedPhraseSheet({super.key});

  @override
  State<SeedPhraseSheet> createState() => _SeedPhraseSheetState();
}

class _SeedPhraseSheetState extends State<SeedPhraseSheet> {
  final List<String> _words = bip39.generateMnemonic().split(' ');
  bool _confirmed = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF041020), Color(0xFF020D1A)],
        ),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(top: BorderSide(color: AppColors.glassBorder, width: 1)),
      ),
      padding: EdgeInsets.fromLTRB(
        24,
        16,
        24,
        MediaQuery.of(context).padding.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.glassBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),

            // Warning icon + title
            const Icon(Icons.shield_outlined,
                color: AppColors.accentTeal, size: 36),
            const SizedBox(height: 12),
            Text('Master Seed Phrase', style: AppTextStyles.headingLarge),
            const SizedBox(height: 8),
            Text(
              'Write these 12 words down and store them safely.\nThis is the ONLY way to recover your vault.',
              style: AppTextStyles.bodySecondary.copyWith(height: 1.5),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),

            // 4x3 word grid
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 12,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 2.5,
              ),
              itemBuilder: (ctx, i) => _WordChip(index: i + 1, word: _words[i]),
            ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1),

            const SizedBox(height: 24),

            // Confirmation checkbox
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Checkbox(
                  value: _confirmed,
                  onChanged: (v) => setState(() => _confirmed = v ?? false),
                  activeColor: AppColors.accentTeal,
                  checkColor: Colors.white,
                  side: const BorderSide(
                      color: AppColors.glassBorder, width: 1.5),
                ),
                Expanded(
                  child: Text(
                    'I have safely stored my seed phrase',
                    style: AppTextStyles.bodySecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Continue button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _confirmed ? () => Navigator.pop(context) : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      _confirmed ? AppColors.accentTeal : AppColors.buttonDark,
                  disabledBackgroundColor: AppColors.buttonDark,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(50)),
                ),
                child: Text('Continue', style: AppTextStyles.buttonLabel),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WordChip extends StatelessWidget {
  final int index;
  final String word;

  const _WordChip({required this.index, required this.word});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.inputFill,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.glassBorder, width: 1),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$index. ',
            style: AppTextStyles.bodySecondary.copyWith(
              fontSize: 10,
              color: AppColors.accentTeal,
              fontWeight: FontWeight.w700,
            ),
          ),
          Expanded(
            child: Text(
              word,
              style: AppTextStyles.body.copyWith(fontSize: 12),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
