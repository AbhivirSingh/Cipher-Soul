import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/services/auth_service.dart';
import 'core/theme.dart';
import 'logic/auth_provider.dart';
import 'logic/diary_provider.dart';
import 'ui/auth_gate.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize services
  final authService = AuthService();

  runApp(PrivacyVaultApp(authService: authService));
}

class PrivacyVaultApp extends StatelessWidget {
  final AuthService authService;

  const PrivacyVaultApp({super.key, required this.authService});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthService>.value(value: authService),
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(authService),
        ),
        ChangeNotifierProvider<DiaryProvider>(create: (_) => DiaryProvider()),
      ],
      child: MaterialApp(
        title: 'Privacy Vault',
        theme: AppTheme.darkTheme,
        debugShowCheckedModeBanner: false,
        home: const AuthGate(),
      ),
    );
  }
}
