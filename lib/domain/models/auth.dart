import 'package:flutter/foundation.dart';

@immutable
class AuthAccount {
  const AuthAccount({required this.id, required this.email, this.name});

  final String id;
  final String email;
  final String? name;

  @override
  bool operator ==(Object other) =>
      other is AuthAccount &&
      other.id == id &&
      other.email == email &&
      other.name == name;

  @override
  int get hashCode => Object.hash(id, email, name);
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
