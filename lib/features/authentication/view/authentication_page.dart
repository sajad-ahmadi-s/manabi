import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/widgets/app_action.dart';
import '../../../app/widgets/app_icon.dart';
import '../cubit/authentication_cubit.dart';
import '../models/account_role.dart';
import '../models/auth_session.dart';

final class AuthenticationPage extends StatelessWidget {
  const AuthenticationPage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final session = context.watch<AuthenticationCubit>().state.session;
    if (session != null) return _SignedInAccountPage(session: session);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const AppIcon(kind: AppIconKind.right),
        ),
        title: Text(text.account),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _AccountIntro(),
                    const SizedBox(height: 28),
                    DefaultTabController(
                      length: 2,
                      child: Column(
                        children: [
                          TabBar(
                            tabs: [
                              Tab(text: text.signIn),
                              Tab(text: text.createAccount),
                            ],
                          ),
                          SizedBox(
                            height: 330,
                            child: TabBarView(
                              children: [
                                _AuthForm(
                                  buttonLabel: text.signIn,
                                  passwordLabel: text.password,
                                  emailLabel: text.email,
                                  helper: text.accountDemoDescription,
                                  onSubmit: (email, password, role) => context
                                      .read<AuthenticationCubit>()
                                      .signIn(email: email, password: password),
                                ),
                                _AuthForm(
                                  buttonLabel: text.createAccount,
                                  passwordLabel: text.password,
                                  emailLabel: text.email,
                                  helper: text.accountDemoDescription,
                                  onSubmit: (email, password, role) => context
                                      .read<AuthenticationCubit>()
                                      .register(
                                        email: email,
                                        password: password,
                                        role: role,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

final class _SignedInAccountPage extends StatelessWidget {
  const _SignedInAccountPage({required this.session});

  final AuthSession session;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final role = switch (session.role) {
      AccountRole.organizer => text.organizer,
      AccountRole.student => text.student,
    };
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const AppIcon(kind: AppIconKind.right),
        ),
        title: Text(text.account),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  text.signedIn,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 20),
                Card(
                  child: ListTile(
                    leading: const AppIcon(kind: AppIconKind.user),
                    title: Text(session.email),
                    subtitle: Text(role),
                  ),
                ),
                const SizedBox(height: 20),
                AppAction(
                  label: text.signOut,
                  variant: AppActionVariant.secondary,
                  onPressed: () =>
                      context.read<AuthenticationCubit>().signOut(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

final class _AccountIntro extends StatelessWidget {
  const _AccountIntro();

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    return Column(
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            shape: BoxShape.circle,
          ),
          child: const Padding(
            padding: EdgeInsets.all(18),
            child: AppIcon(kind: AppIconKind.user, size: 34),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          text.accountTitle,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text(
          text.accountDescription,
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(color: colors.onSurfaceVariant),
        ),
      ],
    );
  }
}

final class _AuthForm extends StatefulWidget {
  const _AuthForm({
    required this.buttonLabel,
    required this.passwordLabel,
    required this.emailLabel,
    required this.helper,
    required this.onSubmit,
  });

  final String buttonLabel;
  final String passwordLabel;
  final String emailLabel;
  final String helper;
  final void Function(String email, String password, AccountRole role) onSubmit;

  @override
  State<_AuthForm> createState() => _AuthFormState();
}

final class _AuthFormState extends State<_AuthForm> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  AccountRole _role = AccountRole.organizer;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<AuthenticationCubit, AuthenticationState>(
    builder: (context, state) => Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            keyboardType: TextInputType.emailAddress,
            controller: _emailController,
            decoration: InputDecoration(labelText: widget.emailLabel),
          ),
          const SizedBox(height: 16),
          TextField(
            obscureText: true,
            controller: _passwordController,
            decoration: InputDecoration(labelText: widget.passwordLabel),
          ),
          const SizedBox(height: 12),
          Text(
            state.errorMessage == 'invalid_credentials'
                ? AppLocalizations.of(context)!.invalidCredentials
                : state.errorMessage == 'account_exists'
                ? AppLocalizations.of(context)!.accountAlreadyExists
                : widget.helper,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const Spacer(),
          if (widget.buttonLabel == AppLocalizations.of(context)!.createAccount)
            DropdownButtonFormField<AccountRole>(
              initialValue: _role,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.accountRole,
              ),
              items: [
                DropdownMenuItem(
                  value: AccountRole.organizer,
                  child: Text(AppLocalizations.of(context)!.organizer),
                ),
                DropdownMenuItem(
                  value: AccountRole.student,
                  child: Text(AppLocalizations.of(context)!.student),
                ),
              ],
              onChanged: (value) => setState(() {
                if (value != null) _role = value;
              }),
            ),
          if (widget.buttonLabel == AppLocalizations.of(context)!.createAccount)
            const SizedBox(height: 12),
          AppAction(
            label: widget.buttonLabel,
            onPressed: state.status == AuthenticationStatus.loading
                ? null
                : () => widget.onSubmit(
                    _emailController.text,
                    _passwordController.text,
                    _role,
                  ),
          ),
        ],
      ),
    ),
  );
}
