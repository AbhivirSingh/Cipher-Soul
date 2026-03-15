import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'signup_screen.dart';
import 'widgets/glass_card.dart';
import 'widgets/cipher_text_field.dart';
import 'widgets/cipher_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _userController = TextEditingController();
  final _passController = TextEditingController();
  bool _rememberMe = false;

  @override
  void dispose() {
    _userController.dispose();
    _passController.dispose();
    super.dispose();
  }

  void _onSignIn() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    authProvider.authenticate();
  }

  void _onGoogleSignIn() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Google Sign-In — Coming Soon!',
          style: AppTextStyles.body,
        ),
        backgroundColor: const Color(0xFF3A3A3C),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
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
                  const SizedBox(height: 80),
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Heading
                        Text('SIGN IN..', style: AppTextStyles.headingLarge)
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

                        // Password field
                        CipherTextField(
                              hintText: 'Password',
                              prefixIcon: Icons.lock_outline_rounded,
                              isPassword: true,
                              controller: _passController,
                            )
                            .animate(delay: 180.ms)
                            .fadeIn(duration: 400.ms)
                            .slideX(begin: 0.08),

                        const SizedBox(height: 10),

                        // Remember me
                        Row(
                          children: [
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: Checkbox(
                                value: _rememberMe,
                                onChanged: (v) =>
                                    setState(() => _rememberMe = v ?? false),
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
                            Text(
                              'Remember me',
                              style: AppTextStyles.caption.copyWith(
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ).animate(delay: 240.ms).fadeIn(duration: 300.ms),

                        const SizedBox(height: 18),

                        // SIGN IN button
                        CipherButton(
                          label: 'SIGN IN',
                          onPressed: _onSignIn,
                        ).animate(delay: 300.ms).fadeIn(duration: 400.ms),

                        const SizedBox(height: 10),

                        // Forgot Password
                        Center(
                          child: TextButton(
                            onPressed: () {},
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Text(
                              'Forgot Password ?',
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ).animate(delay: 340.ms).fadeIn(duration: 300.ms),

                        const SizedBox(height: 14),

                        // ── or divider
                        Row(
                          children: [
                            const Expanded(
                              child: Divider(
                                color: AppColors.glassBorder,
                                height: 1,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              child: Text(
                                'or',
                                style: AppTextStyles.caption.copyWith(
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            const Expanded(
                              child: Divider(
                                color: AppColors.glassBorder,
                                height: 1,
                              ),
                            ),
                          ],
                        ).animate(delay: 370.ms).fadeIn(duration: 300.ms),

                        const SizedBox(height: 14),

                        // Google Sign-In row
                        _GoogleSignInRow(
                          onTap: _onGoogleSignIn,
                        ).animate(delay: 400.ms).fadeIn(duration: 400.ms),

                        const SizedBox(height: 24),

                        // Sign up navigation
                        Center(
                          child: GestureDetector(
                            onTap: () => Navigator.push(
                              context,
                              PageRouteBuilder(
                                pageBuilder: (_, a, __) => const SignupScreen(),
                                transitionsBuilder: (_, anim, __, child) =>
                                    SlideTransition(
                                      position: Tween<Offset>(
                                        begin: const Offset(1, 0),
                                        end: Offset.zero,
                                      ).animate(anim),
                                      child: child,
                                    ),
                                transitionDuration: const Duration(
                                  milliseconds: 400,
                                ),
                              ),
                            ),
                            child: RichText(
                              text: TextSpan(
                                style: AppTextStyles.caption.copyWith(
                                  fontSize: 12,
                                ),
                                children: [
                                  const TextSpan(
                                    text: "Don't have an account? ",
                                  ),
                                  TextSpan(
                                    text: 'Sign Up',
                                    style: AppTextStyles.link.copyWith(
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ).animate(delay: 440.ms).fadeIn(duration: 300.ms),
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

// ── Google Sign-In Row Widget
class _GoogleSignInRow extends StatelessWidget {
  final VoidCallback onTap;
  const _GoogleSignInRow({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Google G icon — rendered as colored text logo
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Center(
              child: Text(
                'G',
                style: TextStyle(
                  fontFamily: 'sans-serif',
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF4285F4), // Google blue
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            'Sign in with Google',
            style: AppTextStyles.bodySecondary.copyWith(fontSize: 14),
          ),
        ],
      ),
    );
  }
}
