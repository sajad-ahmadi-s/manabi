import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/widgets/app_back_button.dart';
import '../cubit/authentication_cubit.dart';
import '../models/account_role.dart';
import '../models/auth_session.dart';

final class AuthenticationPage extends StatelessWidget {
  const AuthenticationPage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final session = context.watch<AuthenticationCubit>().state.session;
    final page = session != null
        ? _SignedInAccountPage(session: session)
        : Scaffold(
            backgroundColor: UiTheme.of(context).colors.cream0,
            appBar: AppBar(
              automaticallyImplyLeading: false,
              leading: const AppBackButton(),
              backgroundColor: UiTheme.of(context).colors.cream0,
              surfaceTintColor: const Color(0x00000000),
              title: UiText.h2(text.accountTitle),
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
                                  height: 390,
                                  child: TabBarView(
                                    children: [
                                      _AuthForm(
                                        buttonLabel: text.signIn,
                                        passwordLabel: text.password,
                                        emailLabel: text.email,
                                        helper: text.accountDemoDescription,
                                        onSubmit: (email, password, _) =>
                                            context
                                                .read<AuthenticationCubit>()
                                                .signIn(
                                                  email: email,
                                                  password: password,
                                                ),
                                      ),
                                      _AuthForm(
                                        buttonLabel: text.createAccount,
                                        passwordLabel: text.password,
                                        emailLabel: text.email,
                                        helper: text.accountDemoDescription,
                                        showRoleSelector: true,
                                        onSubmit: (email, password, role) =>
                                            context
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
    return BlocListener<AuthenticationCubit, AuthenticationState>(
      listenWhen: (previous, current) => previous.session != current.session,
      listener: (context, state) {
        if (state.session != null && Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
      },
      child: page,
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
      backgroundColor: UiTheme.of(context).colors.cream0,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: const AppBackButton(),
        backgroundColor: UiTheme.of(context).colors.cream0,
        surfaceTintColor: const Color(0x00000000),
        title: UiText.h2(text.accountTitle),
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
                UiText.h2(text.signedIn),
                const SizedBox(height: 20),
                UiSurface(
                  child: Row(
                    children: [
                      const UiIcon(kind: UiIconKind.user, size: 24),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            UiText.body(session.email),
                            UiText.small(role, color: const Color(0xFF5D6470)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                UiAction.secondary(
                  label: text.signOut,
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
    final theme = UiTheme.of(context);
    return Column(
      children: [
        UiAvatar(name: 'UI', size: 72, color: theme.colors.ai4),
        const SizedBox(height: 18),
        UiText.h1(text.accountTitle, textAlign: TextAlign.center),
        const SizedBox(height: 8),
        UiText.body(
          text.accountDescription,
          textAlign: TextAlign.center,
          color: theme.colors.ink2,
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
    this.showRoleSelector = false,
  });

  final String buttonLabel;
  final String passwordLabel;
  final String emailLabel;
  final String helper;
  final void Function(String email, String password, AccountRole role) onSubmit;
  final bool showRoleSelector;

  @override
  State<_AuthForm> createState() => _AuthFormState();
}

final class _AuthFormState extends State<_AuthForm> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  AccountRole _role = AccountRole.student;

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
          UiTextEntry(
            label: widget.emailLabel,
            placeholder: widget.emailLabel,
            keyboardType: TextInputType.emailAddress,
            controller: _emailController,
            leadingIcon: UiIconKind.mail,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 16),
          UiTextEntry(
            label: widget.passwordLabel,
            placeholder: widget.passwordLabel,
            obscureText: _obscurePassword,
            controller: _passwordController,
            leadingIcon: UiIconKind.lock,
            suffix: Semantics(
              button: true,
              label: _obscurePassword
                  ? AppLocalizations.of(context)!.showPassword
                  : AppLocalizations.of(context)!.hidePassword,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: UiIcon(
                    kind: _obscurePassword ? UiIconKind.eye : UiIconKind.eyeOff,
                    size: 18,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (widget.showRoleSelector) ...[
            UiSelect(
              label: AppLocalizations.of(context)!.accountRole,
              value: _role.name,
              options: [
                UiSelectOption(
                  value: AccountRole.organizer.name,
                  label: AppLocalizations.of(context)!.organizer,
                ),
                UiSelectOption(
                  value: AccountRole.student.name,
                  label: AppLocalizations.of(context)!.student,
                ),
              ],
              onChanged: (value) =>
                  setState(() => _role = AccountRole.values.byName(value)),
            ),
            const SizedBox(height: 12),
          ],
          if (state.errorMessage != null)
            UiInlineMessage(
              title: AppLocalizations.of(context)!.account,
              message: _errorMessage(context, state.errorMessage!),
              tone: UiFeedbackTone.danger,
            )
          else
            UiText.small(widget.helper, color: UiTheme.of(context).colors.ink2),
          const Spacer(),
          ClipRect(
            child: UiAction.primary(
              label: widget.buttonLabel,
              isLoading: state.status == AuthenticationStatus.loading,
              onPressed: () => widget.onSubmit(
                _emailController.text,
                _passwordController.text,
                _role,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

String _errorMessage(BuildContext context, String code) {
  final text = AppLocalizations.of(context)!;
  return switch (code) {
    'invalid_credentials' => text.invalidCredentials,
    'account_exists' => text.accountAlreadyExists,
    'invalid_account_details' => text.invalidAccountDetails,
    'network_unavailable' => text.networkUnavailable,
    _ => text.accountDemoDescription,
  };
}
