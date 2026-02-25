import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../logic/auth_provider.dart';
import 'biometric_screen.dart';
import 'dashboard_screen.dart';
import 'signup_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        Widget currentScreen;

        switch (authProvider.state) {
          case AuthState.loading:
            currentScreen = _buildLoadingScreen(context);
            break;
          case AuthState.firstRun:
            currentScreen = const SignupScreen();
            break;
          case AuthState.needsBiometric:
            currentScreen = const BiometricScreen();
            break;
          case AuthState.authenticated:
            currentScreen = const DashboardScreen();
            break;
          case AuthState.error:
            currentScreen = _buildErrorScreen(
              context,
              authProvider.errorMessage,
            );
            break;
        }

        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 600),
          switchInCurve: Curves.easeOutExpo,
          switchOutCurve: Curves.easeInExpo,
          transitionBuilder: (Widget child, Animation<double> animation) {
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.0, 0.05),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            );
          },
          child: KeyedSubtree(
            key: ValueKey<AuthState>(authProvider.state),
            child: currentScreen,
          ),
        );
      },
    );
  }

  Widget _buildLoadingScreen(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator(color: Color(0xFF10B981))),
    );
  }

  Widget _buildErrorScreen(BuildContext context, String? message) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                color: Color(0xFFCF6679),
                size: 64,
              ),
              const SizedBox(height: 16),
              Text(
                'Initialization Error',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                message ?? 'Unknown error occurred.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () {
                  // Optional: implement a retry mechanism if appropriate
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
