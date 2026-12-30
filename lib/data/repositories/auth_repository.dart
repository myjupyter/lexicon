import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:lexicon/domain/models/auth.dart';

class AuthRepository {
  AuthRepository({required this._gateway, required this._preferences});

  static const _accountEntry = 'account';

  final AuthGateway _gateway;
  final SharedPreferencesAsync _preferences;

  bool get isSupported => _gateway.isSupported;

  /// An account that cannot be read counts as signed out.
  Future<AuthAccount?> account() async {
    try {
      return await _readAccount();
    } catch (_) {
      return null;
    }
  }

  Future<AuthAccount?> _readAccount() async {
    final stored = await _preferences.getString(_accountEntry);
    if (stored == null) return null;
    final json = jsonDecode(stored) as Map<String, dynamic>;
    return AuthAccount(
      id: json['id'] as String,
      email: json['email'] as String,
      name: json['name'] as String?,
      photoUrl: json['photoUrl'] as String?,
    );
  }

  Future<AuthAccount> signIn() async {
    final account = await _gateway.signIn();
    try {
      await _preferences.setString(
        _accountEntry,
        jsonEncode({
          'id': account.id,
          'email': account.email,
          'name': account.name,
          'photoUrl': account.photoUrl,
        }),
      );
    } catch (_) {
      throw const SignInFailed();
    }
    return account;
  }

  Future<void> signOut() async {
    await _gateway.signOut();
    await _preferences.remove(_accountEntry);
  }
}
