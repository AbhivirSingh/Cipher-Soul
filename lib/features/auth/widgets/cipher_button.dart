import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class CipherButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isOutlined;
  final double? width;

  const CipherButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isOutlined = false,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width ?? double.infinity,
      height: 52,
      child: isOutlined
          ? OutlinedButton(
              onPressed: onPressed,
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.accentTeal, width: 1.5),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(50)),
              ),
              child: Text(label,
                  style: AppTextStyles.buttonLabel
                      .copyWith(color: AppColors.accentTeal)),
            )
          : ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: onPressed != null
                    ? AppColors.accentTeal
                    : AppColors.accentTeal.withValues(alpha: 0.4),
                foregroundColor: AppColors.textPrimary,
                disabledBackgroundColor:
                    AppColors.accentTeal.withValues(alpha: 0.35),
                elevation: 0,
                shadowColor: AppColors.accentTeal.withValues(alpha: 0.3),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(50)),
              ),
              child: Text(label, style: AppTextStyles.buttonLabel),
            ),
    );
  }
}
