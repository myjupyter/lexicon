import 'package:flutter/foundation.dart';

@immutable
class AuthAccount {
  const AuthAccount({
    required this.id,
    required this.email,
    this.name,
    this.photoUrl,
  });

  final String id;
  final String email;
  final String? name;
  final String? photoUrl;

  @override
  bool operator ==(Object other) =>
      other is AuthAccount &&
      other.id == id &&
      other.email == email &&
      other.name == name &&
      other.photoUrl == photoUrl;

  @override
  int get hashCode => Object.hash(id, email, name, photoUrl);
}

sealed class AuthException implements Exception {
  const AuthException();
}

final class SignInCancelled extends AuthException {
  const SignInCancelled();
}

final class SignInFailed extends AuthException {
  const SignInFailed();
}

abstract interface class AuthGateway {
  bool get isSupported;

  Future<AuthAccount> signIn();

  Future<void> signOut();
}
