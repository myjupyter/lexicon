import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../domain/models/auth.dart';

class GoogleAuth implements AuthGateway {
  GoogleAuth(this._google);

  final GoogleSignIn _google;
  Future<void>? _initialization;

  @override
  bool get isSupported => true;

  @override
  Future<AuthAccount> signIn() async {
    try {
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
