import 'package:lexicon/domain/models/auth.dart';

class UnsupportedAuth implements AuthGateway {
  const UnsupportedAuth();

  @override
  bool get isSupported => false;

  @override
  Future<AuthAccount> signIn() async => throw const SignInFailed();

  @override
  Future<void> signOut() async {}
}
