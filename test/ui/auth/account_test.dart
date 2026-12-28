import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/repositories/auth_repository.dart';
import 'package:lexicon/domain/models/auth.dart';
import 'package:lexicon/ui/auth/view_models/account_bloc.dart';
import 'package:lexicon/ui/auth/widgets/account_section.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/fakes.dart';

void main() {
  late FakePreferences preferences;
  late FakeAuthGateway gateway;
  late AuthRepository repository;

  const signedOut = AccountState(AccountStatus.signedOut);
  const signingIn = AccountState(AccountStatus.signingIn);
  const signedIn = AccountState(AccountStatus.signedIn, account: sampleAccount);

  setUp(() {
    preferences = FakePreferences();
    gateway = FakeAuthGateway();
    repository = fakeAuthRepository(gateway: gateway, preferences: preferences);
  });

  group('AccountBloc', () {
    blocTest(
      'starts signed out without calling the provider',
      build: () => AccountBloc(repository),
      act: (bloc) => bloc.add(const AccountOpened()),
      expect: () => [signedOut],
      verify: (_) => expect(gateway.signInCount, 0),
    );

    blocTest(
      'restores the remembered account without calling the provider',
      setUp: () => repository.signIn(),
      build: () => AccountBloc(repository),
      act: (bloc) => bloc.add(const AccountOpened()),
      expect: () => [signedIn],
      verify: (_) => expect(gateway.signInCount, 1),
    );

    blocTest(
      'stays silent on unsupported platforms',
      build: () => AccountBloc(
        fakeAuthRepository(gateway: FakeAuthGateway(isSupported: false)),
      ),
      act: (bloc) => bloc.add(const AccountOpened()),
      expect: () => <AccountState>[],
    );

    blocTest(
      'signs in',
      build: () => AccountBloc(repository),
      seed: () => signedOut,
      act: (bloc) => bloc.add(const SignInRequested()),
      expect: () => [signingIn, signedIn],
    );

    blocTest(
      'stays signed out without an error when cancelled',
      setUp: () => gateway.failure = const SignInCancelled(),
      build: () => AccountBloc(repository),
      seed: () => signedOut,
      act: (bloc) => bloc.add(const SignInRequested()),
      expect: () => [signingIn, signedOut],
    );

    blocTest(
      'reports a failed sign-in',
      setUp: () => gateway.failure = const SignInFailed(),
      build: () => AccountBloc(repository),
      seed: () => signedOut,
      act: (bloc) => bloc.add(const SignInRequested()),
      expect: () => [signingIn, const AccountState(AccountStatus.signInFailed)],
    );

    blocTest(
      'opens one sign-in window at a time',
      setUp: () => gateway.signInGate = Completer<void>(),
      build: () => AccountBloc(repository),
      seed: () => signedOut,
      act: (bloc) async {
        bloc
          ..add(const SignInRequested())
          ..add(const SignInRequested());
        await pumpEventQueue();
        gateway.signInGate!.complete();
      },
      expect: () => [signingIn, signedIn],
      verify: (_) => expect(gateway.signInCount, 1),
    );

    blocTest(
      'signs out and keeps other local data',
      setUp: () async {
        preferences.values['native_lang'] = 'en';
        await repository.signIn();
      },
      build: () => AccountBloc(repository),
      seed: () => signedIn,
      act: (bloc) => bloc.add(const SignOutRequested()),
      expect: () => [signedOut],
      verify: (_) => expect(preferences.values, {'native_lang': 'en'}),
    );
  });

  group('AccountSection', () {
    Future<void> pumpSection(WidgetTester tester) async {
      await tester.pumpWidget(
        RepositoryProvider.value(
          value: repository,
          child: const MaterialApp(home: Scaffold(body: AccountSection())),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('signs in and out', (tester) async {
      await pumpSection(tester);
      expect(find.text('Account'), findsOneWidget);
      expect(find.text('Sign out'), findsNothing);

      await tester.tap(find.text('Sign in with Google'));
      await tester.pumpAndSettle();

      expect(find.text('Ada Lovelace'), findsOneWidget);
      expect(find.text('ada@example.org'), findsOneWidget);

      await tester.tap(find.text('Sign out'));
      await tester.pumpAndSettle();

      expect(find.text('Sign in with Google'), findsOneWidget);
      expect(find.text('ada@example.org'), findsNothing);
    });

    testWidgets('shows the email of an account without a name', (tester) async {
      gateway.account = const AuthAccount(id: '2', email: 'b@example.org');
      await repository.signIn();

      await pumpSection(tester);

      expect(find.text('b@example.org'), findsOneWidget);
      expect(find.text('Sign out'), findsOneWidget);
    });

    testWidgets('tells that sign-in failed', (tester) async {
      gateway.failure = const SignInFailed();
      await pumpSection(tester);

      await tester.tap(find.text('Sign in with Google'));
      await tester.pumpAndSettle();

      expect(
        find.text('Sign-in failed. Check the connection and try again.'),
        findsOneWidget,
      );
    });

    testWidgets('is hidden on unsupported platforms', (tester) async {
      repository = fakeAuthRepository(
        gateway: FakeAuthGateway(isSupported: false),
      );

      await pumpSection(tester);

      expect(find.text('Account'), findsNothing);
      expect(find.text('Sign in with Google'), findsNothing);
    });
  });
}
