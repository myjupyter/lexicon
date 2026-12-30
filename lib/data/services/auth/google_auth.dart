import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'package:lexicon/domain/models/auth.dart';

class GoogleAuth implements AuthGateway {
  GoogleAuth(this._google, {this._isConfigured});

  final GoogleSignIn _google;
  final Future<bool> Function()? _isConfigured;
  Future<void>? _initialization;

  @override
  bool get isSupported => true;

  @override
  Future<AuthAccount> signIn() async {
    try {
      if (!(await _isConfigured?.call() ?? true)) {
        throw StateError('No client ID or URL scheme in config/app.env');
      }
      await _initialize();
      final account = await _google.authenticate();
      return AuthAccount(
        id: account.id,
        email: account.email,
        name: account.displayName,
        photoUrl: account.photoUrl,
      );
    } catch (error) {
      _log(error);
      throw _toAuthException(error);
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _initialize();
      await _google.signOut();
    } catch (error) {
      _log(error);
    }
  }

  Future<void> _initialize() async {
    try {
      await (_initialization ??= _google.initialize());
    } catch (_) {
      _initialization = null;
      rethrow;
    }
  }

  AuthException _toAuthException(Object error) => switch (error) {
    GoogleSignInException(code: GoogleSignInExceptionCode.canceled) =>
      const SignInCancelled(),
    _ => const SignInFailed(),
  };

  void _log(Object error) {
    if (kDebugMode) debugPrint('Google sign-in: $error');
  }
}
