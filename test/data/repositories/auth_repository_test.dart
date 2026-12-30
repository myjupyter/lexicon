import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/repositories/auth_repository.dart';
import 'package:lexicon/domain/models/auth.dart';

import '../../../testing/fakes.dart';

void main() {
  late FakePreferences preferences;
  late FakeAuthGateway gateway;

  setUp(() {
    preferences = FakePreferences();
    gateway = FakeAuthGateway();
  });

  AuthRepository createRepository() =>
      fakeAuthRepository(gateway: gateway, preferences: preferences);

  test('has no account before signing in', () async {
    expect(await createRepository().account(), isNull);
    expect(gateway.signInCount, 0);
  });

  test('reads the stored account without calling the provider', () async {
    await createRepository().signIn();

    expect(await createRepository().account(), sampleAccount);
    expect(gateway.signInCount, 1);
  });

  test('stores an account without a name', () async {
    gateway.account = const AuthAccount(id: '2', email: 'b@example.org');

    await createRepository().signIn();

    expect(await createRepository().account(), gateway.account);
  });

  for (final failure in const [SignInCancelled(), SignInFailed()]) {
    test('stores nothing on ${failure.runtimeType}', () async {
      gateway.failure = failure;

      await expectLater(createRepository().signIn(), throwsA(failure));

      expect(await createRepository().account(), isNull);
    });
  }

  for (final stored in ['not json', '[]', '{"id":1}']) {
    test('reads $stored as signed out', () async {
      preferences.values['account'] = stored;

      expect(await createRepository().account(), isNull);
    });
  }

  test('fails sign-in when the account cannot be stored', () async {
    final repository = fakeAuthRepository(
      gateway: gateway,
      preferences: _ReadOnlyPreferences(),
    );

    await expectLater(repository.signIn(), throwsA(isA<SignInFailed>()));
  });

  test('sign-out forgets only the account', () async {
    preferences.values['native_lang'] = 'en';
    final repository = createRepository();
    await repository.signIn();

    await repository.signOut();

    expect(gateway.signOutCount, 1);
    expect(preferences.values, {'native_lang': 'en'});
  });
}

class _ReadOnlyPreferences extends FakePreferences {
  @override
  Future<void> setString(String key, String value) async => throw Exception();
}
