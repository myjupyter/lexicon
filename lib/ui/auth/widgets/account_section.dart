import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:lexicon/domain/models/auth.dart';
import 'package:lexicon/ui/core/section_title.dart';
import 'package:lexicon/ui/auth/view_models/account_bloc.dart';
import 'package:lexicon/ui/auth/widgets/account_avatar.dart';
import 'package:lexicon/ui/auth/widgets/sign_in_sheet.dart';

class AccountSection extends StatelessWidget {
  const AccountSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AccountBloc, AccountState>(
      builder: (context, state) {
        if (!context.read<AccountBloc>().isSupported) {
          return const SizedBox.shrink();
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SectionTitle('Account'),
            switch (state.account) {
              final account? => _SignedIn(account: account),
              null => _SignedOut(status: state.status),
            },
            const Divider(),
          ],
        );
      },
    );
  }
}

class _SignedOut extends StatelessWidget {
  const _SignedOut({required this.status});

  final AccountStatus status;

  @override
  Widget build(BuildContext context) {
    final isBusy =
        status == AccountStatus.loading || status == AccountStatus.signingIn;
    return ListTile(
      leading: const AccountAvatar(),
      title: const Text('Sign in'),
      trailing: isBusy
          ? const SizedBox.square(
              dimension: 24,
              child: CircularProgressIndicator(),
            )
          : null,
      enabled: !isBusy,
      onTap: () => showSignInSheet(context),
    );
  }
}

class _SignedIn extends StatelessWidget {
  const _SignedIn({required this.account});

  final AuthAccount account;

  @override
  Widget build(BuildContext context) {
    final name = account.name;
    return ListTile(
      leading: AccountAvatar(photoUrl: account.photoUrl),
      title: Text(name ?? account.email),
      subtitle: name == null ? null : Text(account.email),
      trailing: TextButton(
        onPressed: () =>
            context.read<AccountBloc>().add(const SignOutRequested()),
        child: const Text('Sign out'),
      ),
    );
  }
}
