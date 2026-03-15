import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'widgets/glass_card.dart';
import 'widgets/cipher_text_field.dart';
import 'widgets/cipher_button.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _userController = TextEditingController();
  final _emailController = TextEditingController();
  final _passController = TextEditingController();
  bool _termsAccepted = false;

  @override
  void dispose() {
    _userController.dispose();
    _emailController.dispose();
    _passController.dispose();
    super.dispose();
  }

  void _onSignUp() async {
    // Show seed phrase first, then sign up when they close it?
    // For now we just sign up and authGate will transition the screen automatically.
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    await authProvider.signup(true); // Enable biometrics by default

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Account created!', style: AppTextStyles.body),
          backgroundColor: AppColors.accentTeal.withValues(alpha: 0.9),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: AppColors.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ── Decorative blurred padlock behind card
          Positioned(
            top: -40,
            left: 0,
            right: 0,
            child: Center(
              child: Opacity(
                opacity: 0.18,
                child: Image.asset(
                  'assets/images/padlock_3d.png',
                  width: 340,
                  height: 340,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),

          // ── Main content
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Column(
                children: [
                  // Back button
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: AppColors.textSecondary,
                        size: 20,
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Heading
                        Text(
                              'Welcomes\nBack..',
                              style: AppTextStyles.headingLarge,
                            )
                            .animate()
                            .fadeIn(duration: 500.ms)
                            .slideY(begin: -0.2),

                        const SizedBox(height: 24),

                        // Username field
                        CipherTextField(
                              hintText: 'User name',
                              prefixIcon: Icons.person_outline_rounded,
                              controller: _userController,
                            )
                            .animate(delay: 100.ms)
                            .fadeIn(duration: 400.ms)
                            .slideX(begin: 0.08),

                        const SizedBox(height: 12),

                        // Email field
                        CipherTextField(
                              hintText: 'Email',
                              prefixIcon: Icons.mail_outline_rounded,
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                            )
                            .animate(delay: 180.ms)
                            .fadeIn(duration: 400.ms)
                            .slideX(begin: 0.08),

                        const SizedBox(height: 12),

                        // Password field
                        CipherTextField(
                              hintText: 'Password',
                              prefixIcon: Icons.lock_outline_rounded,
                              isPassword: true,
                              controller: _passController,
                            )
                            .animate(delay: 260.ms)
                            .fadeIn(duration: 400.ms)
                            .slideX(begin: 0.08),

                        const SizedBox(height: 12),

                        // Terms checkbox
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: Checkbox(
                                value: _termsAccepted,
                                onChanged: (v) =>
                                    setState(() => _termsAccepted = v ?? false),
                                activeColor: AppColors.accentTeal,
                                side: const BorderSide(
                                  color: AppColors.glassBorder,
                                  width: 1.5,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: RichText(
                                text: TextSpan(
                                  style: AppTextStyles.caption.copyWith(
                                    fontSize: 12,
                                  ),
                                  children: [
                                    const TextSpan(text: 'I agree with '),
                                    TextSpan(
                                      text: 'Terms & Conditions',
                                      style: AppTextStyles.link.copyWith(
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ).animate(delay: 310.ms).fadeIn(),

                        const SizedBox(height: 20),

                        // SIGN UP button
                        CipherButton(
                          label: 'SIGN UP',
                          onPressed: _termsAccepted ? _onSignUp : null,
                        ).animate(delay: 360.ms).fadeIn(duration: 400.ms),

                        const SizedBox(height: 24),

                        // Sign In navigation
                        Center(
                          child: GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: RichText(
                              text: TextSpan(
                                style: AppTextStyles.caption.copyWith(
                                  fontSize: 12,
                                ),
                                children: [
                                  const TextSpan(
                                    text: 'Already have an account? ',
                                  ),
                                  TextSpan(
                                    text: 'Sign In',
                                    style: AppTextStyles.link.copyWith(
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ).animate(delay: 420.ms).fadeIn(duration: 300.ms),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
