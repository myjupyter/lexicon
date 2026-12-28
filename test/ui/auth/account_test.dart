import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/repositories/auth_repository.dart';
import 'package:lexicon/domain/models/auth.dart';
import 'package:lexicon/ui/auth/view_models/account_bloc.dart';
import 'package:lexicon/ui/auth/widgets/account_section.dart';
import 'package:lexicon/ui/core/lexicon_logo.dart';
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
      'forgets an old failure when sign-in is opened again',
      build: () => AccountBloc(repository),
      seed: () => const AccountState(AccountStatus.signInFailed),
      act: (bloc) => bloc.add(const SignInOpened()),
      expect: () => [signedOut],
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
    Future<void> openSettings(WidgetTester tester) async {
      await tester.tap(find.text('Open settings'));
      await tester.pumpAndSettle();
    }

    /// Starts a sign-in that stays pending and closes the sign-in window.
    Future<void> dismissPendingSignIn(WidgetTester tester) async {
      gateway.signInGate = Completer<void>();
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue with Google'));
      await tester.pump();
      await tester.tapAt(const Offset(10, 10));
    }

    Future<void> pumpSection(WidgetTester tester) async {
      await tester.pumpWidget(
        BlocProvider(
          create: (_) => AccountBloc(repository)..add(const AccountOpened()),
          child: MaterialApp(
            home: Builder(
              builder: (context) => TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const Scaffold(body: AccountSection()),
                  ),
                ),
                child: const Text('Open settings'),
              ),
            ),
          ),
        ),
      );
      await openSettings(tester);
    }

    Future<void> openSignIn(WidgetTester tester) async {
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();
    }

    Future<void> chooseGoogle(WidgetTester tester) async {
      await tester.tap(find.text('Continue with Google'));
      await tester.pumpAndSettle();
    }

    NetworkImage? photo(WidgetTester tester) =>
        tester.widget<CircleAvatar>(find.byType(CircleAvatar)).foregroundImage
            as NetworkImage?;

    testWidgets('offers the sign-in methods under the app name', (
      tester,
    ) async {
      await pumpSection(tester);
      expect(photo(tester), isNull);
      expect(find.text('Continue with Google'), findsNothing);

      await openSignIn(tester);

      expect(find.byType(LexiconSymbol), findsOneWidget);
      expect(find.text('Lexicon'), findsOneWidget);
      expect(find.text('Continue with Google'), findsOneWidget);
      expect(gateway.signInCount, 0);
    });

    testWidgets('signs in and out', (tester) async {
      await pumpSection(tester);
      await openSignIn(tester);

      await chooseGoogle(tester);

      expect(find.text('Lexicon'), findsNothing);
      expect(find.text('Ada Lovelace'), findsOneWidget);
      expect(find.text('ada@example.org'), findsOneWidget);
      expect(photo(tester)?.url, sampleAccount.photoUrl);

      await tester.tap(find.text('Sign out'));
      await tester.pumpAndSettle();

      expect(find.text('Sign in'), findsOneWidget);
      expect(find.text('ada@example.org'), findsNothing);
      expect(photo(tester), isNull);
    });

    testWidgets('shows an account without a name or photo', (tester) async {
      gateway.account = const AuthAccount(id: '2', email: 'b@example.org');
      await repository.signIn();

      await pumpSection(tester);

      expect(find.text('b@example.org'), findsOneWidget);
      expect(find.byIcon(Icons.person_outline), findsOneWidget);
      expect(photo(tester), isNull);
    });

    testWidgets('stays open without an error when cancelled', (tester) async {
      gateway.failure = const SignInCancelled();
      await pumpSection(tester);
      await openSignIn(tester);

      await chooseGoogle(tester);

      expect(find.text('Lexicon'), findsOneWidget);
      expect(find.textContaining('failed'), findsNothing);
    });

    testWidgets('tells that sign-in failed until it is reopened', (
      tester,
    ) async {
      const failure = 'Sign-in failed. Check the connection and try again.';
      gateway.failure = const SignInFailed();
      await pumpSection(tester);
      await openSignIn(tester);

      await chooseGoogle(tester);
      expect(find.text(failure), findsOneWidget);

      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      await openSignIn(tester);

      expect(find.text(failure), findsNothing);
    });

    testWidgets('keeps the screen when sign-in ends as the window closes', (
      tester,
    ) async {
      await pumpSection(tester);
      await dismissPendingSignIn(tester);
      await tester.pump(const Duration(milliseconds: 50));

      gateway.signInGate!.complete();
      await tester.pumpAndSettle();

      expect(find.text('ada@example.org'), findsOneWidget);
    });

    testWidgets('keeps a pending sign-in after leaving the screen', (
      tester,
    ) async {
      await pumpSection(tester);
      await dismissPendingSignIn(tester);
      await tester.pump(const Duration(seconds: 1));
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pump(const Duration(seconds: 1));

      // The spinner never settles, so the route transition is pumped by hand.
      await tester.tap(find.text('Open settings'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      gateway.signInGate!.complete();
      await tester.pumpAndSettle();
      expect(find.text('ada@example.org'), findsOneWidget);
      expect(gateway.signInCount, 1);
    });

    testWidgets('is hidden on unsupported platforms', (tester) async {
      repository = fakeAuthRepository(
        gateway: FakeAuthGateway(isSupported: false),
      );

      await pumpSection(tester);

      expect(find.text('Account'), findsNothing);
      expect(find.text('Sign in'), findsNothing);
    });
  });
}
