import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/auth_provider.dart';

class BiometricButton extends StatefulWidget {
  const BiometricButton({super.key});

  @override
  State<BiometricButton> createState() => _BiometricButtonState();
}

class _BiometricButtonState extends State<BiometricButton> {
  bool _isAuthenticating = false;

  Future<void> _authenticate() async {
    if (_isAuthenticating) return;
    setState(() => _isAuthenticating = true);

    try {
      final authProvider = context.read<AuthProvider>();
      await authProvider.authenticate();
      if (mounted && authProvider.state != AuthState.authenticated) {
        _showResult(
          authProvider.errorMessage ?? 'Authentication failed.',
          success: false,
        );
      }
    } finally {
      if (mounted) setState(() => _isAuthenticating = false);
    }
  }

  void _showResult(String message, {required bool success}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: AppTextStyles.body),
        backgroundColor: success
            ? AppColors.accentTeal.withValues(alpha: 0.85)
            : Colors.red.shade800,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: _authenticate,
      borderRadius: BorderRadius.circular(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.accentTeal, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accentTeal.withValues(alpha: 0.35),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
                  color: AppColors.buttonDark,
                ),
                child: _isAuthenticating
                    ? const Padding(
                        padding: EdgeInsets.all(16),
                        child: CircularProgressIndicator(
                          color: AppColors.accentTeal,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(
                        Icons.fingerprint,
                        color: AppColors.accentTeal,
                        size: 34,
                      ),
              )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .shimmer(
                duration: 2.seconds,
                color: AppColors.accentTeal.withValues(alpha: 0.4),
              ),
          const SizedBox(height: 8),
          Text('Unlock with Biometrics', style: AppTextStyles.bodySecondary),
        ],
      ),
    );
  }
}
