import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexicon/data/repositories/auth_repository.dart';
import 'package:lexicon/domain/models/auth.dart';

sealed class AccountEvent {
  const AccountEvent();
}

final class AccountOpened extends AccountEvent {
  const AccountOpened();
}

final class SignInOpened extends AccountEvent {
  const SignInOpened();
}

final class SignInRequested extends AccountEvent {
  const SignInRequested();
}

final class SignOutRequested extends AccountEvent {
  const SignOutRequested();
}

enum AccountStatus { loading, signedOut, signingIn, signInFailed, signedIn }

@immutable
class AccountState {
  const AccountState(this.status, {this.account});

  final AccountStatus status;
  final AuthAccount? account;

  @override
  bool operator ==(Object other) =>
      other is AccountState &&
      other.status == status &&
      other.account == account;

  @override
  int get hashCode => Object.hash(status, account);
}

class AccountBloc extends Bloc<AccountEvent, AccountState> {
  AccountBloc(this._auth) : super(const AccountState(AccountStatus.loading)) {
    on<AccountOpened>(_onOpened);
    on<SignInOpened>(_onSignInOpened);
    on<SignInRequested>(_onSignInRequested);
    on<SignOutRequested>(_onSignOutRequested);
  }

  final AuthRepository _auth;

  bool get isSupported => _auth.isSupported;

  Future<void> _onOpened(
    AccountOpened event,
    Emitter<AccountState> emit,
  ) async {
    if (!isSupported) return;
    final account = await _auth.account();
    emit(
      account == null
          ? const AccountState(AccountStatus.signedOut)
          : AccountState(AccountStatus.signedIn, account: account),
    );
  }

  void _onSignInOpened(SignInOpened event, Emitter<AccountState> emit) {
    if (state.status == AccountStatus.signInFailed) {
      emit(const AccountState(AccountStatus.signedOut));
    }
  }

  Future<void> _onSignInRequested(
    SignInRequested event,
    Emitter<AccountState> emit,
  ) async {
    if (state.status == AccountStatus.signingIn) return;
    emit(const AccountState(AccountStatus.signingIn));
    try {
      final account = await _auth.signIn();
      emit(AccountState(AccountStatus.signedIn, account: account));
    } on SignInCancelled {
      emit(const AccountState(AccountStatus.signedOut));
    } on SignInFailed {
      emit(const AccountState(AccountStatus.signInFailed));
    }
  }

  Future<void> _onSignOutRequested(
    SignOutRequested event,
    Emitter<AccountState> emit,
  ) async {
    await _auth.signOut();
    emit(const AccountState(AccountStatus.signedOut));
  }
}
