import 'package:flutter/material.dart';
import '../../../core/services/auth_service.dart';

enum AuthState { loading, firstRun, needsBiometric, authenticated, error }

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;

  AuthState _state = AuthState.loading;
  String? _errorMessage;

  AuthProvider(this._authService) {
    _initialize();
  }

  AuthState get state => _state;
  String? get errorMessage => _errorMessage;

  Future<void> _initialize() async {
    _state = AuthState.loading;
    notifyListeners();

    try {
      final hasKey = await _authService.hasMasterKey();

      if (!hasKey) {
        _state = AuthState.firstRun;
      } else {
        final biometricsEnabled = await _authService.isBiometricsEnabled();
        if (biometricsEnabled) {
          _state = AuthState.needsBiometric;
          // Optionally auto-trigger, but better to let UI do it to ensure context is ready
        } else {
          // If returning user but no biometrics enabled... fallback to password later?
          // For now, if no biometrics, just authenticate (or expand to handle password entry)
          _state = AuthState.authenticated;
        }
      }
    } catch (e) {
      _state = AuthState.error;
      _errorMessage = 'Failed to initialize Vault: \${e.toString()}';
    } finally {
      notifyListeners();
    }
  }

  /// Called by the Signup screen to generate the master key and proceed.
  Future<void> signup(bool enableBiometrics) async {
    _state = AuthState.loading;
    notifyListeners();

    try {
      await _authService.generateAndStoreMasterKey(enableBiometrics);
      _state = AuthState.authenticated;
    } catch (e) {
      _state = AuthState.error;
      _errorMessage = 'Failed to generate Secure Key: \${e.toString()}';
    } finally {
      notifyListeners();
    }
  }

  /// Triggers biometric prompt
  Future<void> authenticate() async {
    _state = AuthState.loading;
    _errorMessage = null; // Clear previous errors
    notifyListeners();

    try {
      final success = await _authService.authenticateBiometric();

      if (success) {
        _state = AuthState.authenticated;
      } else {
        _state = AuthState.needsBiometric;
        _errorMessage = 'Biometric authentication failed or was canceled.';
      }
    } catch (e) {
      _state = AuthState.needsBiometric;
      _errorMessage = 'An error occurred during authentication.';
    } finally {
      notifyListeners();
    }
  }

  /// Helper to clear error state
  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }
}
