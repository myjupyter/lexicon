import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:lexicon/data/services/auth/google_auth.dart';
import 'package:lexicon/data/services/auth/unsupported_auth.dart';
import 'package:lexicon/domain/models/auth.dart';
import 'package:mocktail/mocktail.dart';

class MockGoogleSignIn extends Mock implements GoogleSignIn {}

class MockGoogleAccount extends Mock implements GoogleSignInAccount {}

void main() {
  late MockGoogleSignIn google;
  late MockGoogleAccount account;

  setUp(() {
    google = MockGoogleSignIn();
    account = MockGoogleAccount();
    when(() => account.id).thenReturn('1');
    when(() => account.email).thenReturn('ada@example.org');
    when(() => account.displayName).thenReturn('Ada Lovelace');
    when(() => account.photoUrl).thenReturn('https://example.org/ada.png');
    when(() => google.initialize()).thenAnswer((_) async {});
    when(() => google.authenticate()).thenAnswer((_) async => account);
    when(() => google.signOut()).thenAnswer((_) async {});
  });

  test('returns the account without requesting scopes', () async {
    expect(
      await GoogleAuth(google).signIn(),
      const AuthAccount(
        id: '1',
        email: 'ada@example.org',
        name: 'Ada Lovelace',
        photoUrl: 'https://example.org/ada.png',
      ),
    );
    verify(() => google.authenticate()).called(1);
    verifyNever(() => google.authorizationClient);
  });

  test('initializes the provider once', () async {
    final auth = GoogleAuth(google);

    await auth.signIn();
    await auth.signOut();

    verify(() => google.initialize()).called(1);
  });

  test('initializes again after a failed initialization', () async {
    final auth = GoogleAuth(google);
    when(() => google.initialize()).thenAnswer((_) async => throw Exception());
    await expectLater(auth.signIn(), throwsA(isA<SignInFailed>()));

    when(() => google.initialize()).thenAnswer((_) async {});

    expect((await auth.signIn()).id, '1');
  });

  for (final code in GoogleSignInExceptionCode.values) {
    final isCancellation = code == GoogleSignInExceptionCode.canceled;
    test('maps ${code.name} to a domain error', () async {
      when(() => google.authenticate())
          .thenThrow(GoogleSignInException(code: code));

      await expectLater(
        GoogleAuth(google).signIn(),
        throwsA(isCancellation ? isA<SignInCancelled>() : isA<SignInFailed>()),
      );
    });
  }

  test('maps any other error to a failure', () async {
    when(() => google.authenticate()).thenThrow(StateError('broken'));

    await expectLater(
      GoogleAuth(google).signIn(),
      throwsA(isA<SignInFailed>()),
    );
  });

  test('does not fail sign-out when the provider does', () async {
    when(() => google.signOut()).thenThrow(Exception());

    await expectLater(GoogleAuth(google).signOut(), completes);
  });

  test('does not reach the provider without a configured client', () async {
    final auth = GoogleAuth(google, isConfigured: () async => false);

    await expectLater(auth.signIn(), throwsA(isA<SignInFailed>()));
    verifyNever(() => google.authenticate());
  });

  test('unsupported platforms cannot sign in', () async {
    const auth = UnsupportedAuth();

    expect(auth.isSupported, isFalse);
    await expectLater(auth.signIn(), throwsA(isA<SignInFailed>()));
  });
}
