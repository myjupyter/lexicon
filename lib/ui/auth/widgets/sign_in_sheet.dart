import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/adaptive_modal.dart';
import '../../core/lexicon_logo.dart';
import '../view_models/account_bloc.dart';

Future<void> showSignInSheet(BuildContext context) {
  final bloc = context.read<AccountBloc>()..add(const SignInOpened());
  return showAdaptiveModal<void>(
    context,
    showDragHandle: true,
    builder: (context) =>
        BlocProvider.value(value: bloc, child: const _SignInSheet()),
  );
}

class _SignInSheet extends StatelessWidget {
  const _SignInSheet();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BlocConsumer<AccountBloc, AccountState>(
      listenWhen: (_, state) => state.status == AccountStatus.signedIn,
      listener: (context, _) {
        // A sheet that is already closing must not pop the screen below it.
        if (ModalRoute.of(context)?.isCurrent ?? false) Navigator.pop(context);
      },
      builder: (context, state) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            const Center(child: LexiconSymbol(size: 72)),
            Text(
              'Lexicon',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            if (state.status == AccountStatus.signingIn)
              const Center(child: CircularProgressIndicator())
            else
              OutlinedButton.icon(
                onPressed: () =>
                    context.read<AccountBloc>().add(const SignInRequested()),
                icon: Image.asset('assets/images/google_logo.png', width: 20),
                label: const Text('Continue with Google'),
              ),
            if (state.status == AccountStatus.signInFailed)
              Text(
                'Sign-in failed. Check the connection and try again.',
                textAlign: TextAlign.center,
                style: TextStyle(color: theme.colorScheme.error),
              ),
          ],
        ),
      ),
    );
  }
}
