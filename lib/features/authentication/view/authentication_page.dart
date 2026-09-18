import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui_kit/ui_kit.dart';

import 'package:azmoon_saz/app/l10n/app_localizations.dart';
import 'package:azmoon_saz/app/widgets/app_back_button.dart';
import 'package:azmoon_saz/features/authentication/cubit/authentication_cubit.dart';
import 'package:azmoon_saz/features/authentication/models/account_role.dart';
import 'package:azmoon_saz/features/authentication/models/auth_session.dart';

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
              title: Text(text.accountTitle),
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
                                        onForgotPassword: () =>
                                            _showPasswordResetDialog(context),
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
        title: Text(text.accountTitle),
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
                            UiText.body(session.displayName),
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
                const SizedBox(height: 12),
                const _ChangePasswordAction(),
                const SizedBox(height: 12),
                UiAction.secondary(
                  label: text.editProfile,
                  onPressed: () async {
                    final name = await showDialog<String>(
                      context: context,
                      builder: (context) {
                        final controller = TextEditingController();
                        return AlertDialog(
                          title: Text(text.editProfile),
                          content: UiTextEntry(
                            label: text.displayName,
                            controller: controller,
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(),
                              child: Text(text.cancel),
                            ),
                            FilledButton(
                              onPressed: () =>
                                  Navigator.of(context).pop(controller.text),
                              child: Text(text.editProfile),
                            ),
                          ],
                        );
                      },
                    );
                    if (!context.mounted ||
                        name == null ||
                        name.trim().isEmpty) {
                      return;
                    }
                    final failure = await context
                        .read<AuthenticationCubit>()
                        .updateProfile(displayName: name);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          failure == null
                              ? text.profileUpdated
                              : text.networkUnavailable,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                UiAction.secondary(
                  label: text.signOutAllSessions,
                  onPressed: () async {
                    final failure = await context
                        .read<AuthenticationCubit>()
                        .revokeAllSessions();
                    if (!context.mounted || failure == null) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(text.networkUnavailable)),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

final class _ChangePasswordAction extends StatefulWidget {
  const _ChangePasswordAction();

  @override
  State<_ChangePasswordAction> createState() => _ChangePasswordActionState();
}

final class _ChangePasswordActionState extends State<_ChangePasswordAction> {
  final _current = TextEditingController();
  final _next = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return UiAction.secondary(
      label: text.changePassword,
      onPressed: () async {
        final changed = await showDialog<bool>(
          context: context,
          builder: (dialogContext) {
            var obscureCurrent = true;
            var obscureNext = true;
            return StatefulBuilder(
              builder: (context, setDialogState) => AlertDialog(
                title: Text(text.changePassword),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    UiTextEntry(
                      label: text.currentPassword,
                      controller: _current,
                      obscureText: obscureCurrent,
                      suffix: _PasswordVisibilityToggle(
                        obscureText: obscureCurrent,
                        onToggle: () => setDialogState(
                          () => obscureCurrent = !obscureCurrent,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    UiTextEntry(
                      label: text.newPassword,
                      controller: _next,
                      obscureText: obscureNext,
                      suffix: _PasswordVisibilityToggle(
                        obscureText: obscureNext,
                        onToggle: () =>
                            setDialogState(() => obscureNext = !obscureNext),
                      ),
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(text.cancel),
                  ),
                  FilledButton(
                    onPressed: () async {
                      final result = await dialogContext
                          .read<AuthenticationCubit>()
                          .changePassword(
                            currentPassword: _current.text,
                            newPassword: _next.text,
                          );
                      if (dialogContext.mounted) {
                        Navigator.of(dialogContext).pop(result == null);
                      }
                    },
                    child: Text(text.changePassword),
                  ),
                ],
              ),
            );
          },
        );
        if (!context.mounted) return;
        if (changed == true) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(text.passwordChanged)));
          await context.read<AuthenticationCubit>().signOut();
        } else if (changed == false) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(text.invalidCredentials)));
        }
      },
    );
  }
}

final class _PasswordVisibilityToggle extends StatelessWidget {
  const _PasswordVisibilityToggle({
    required this.obscureText,
    required this.onToggle,
  });

  final bool obscureText;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return Semantics(
      button: true,
      label: obscureText ? text.showPassword : text.hidePassword,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onToggle,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: UiIcon(
            kind: obscureText ? UiIconKind.eye : UiIconKind.eyeOff,
            size: 18,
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
    this.onForgotPassword,
    this.showRoleSelector = false,
  });

  final String buttonLabel;
  final String passwordLabel;
  final String emailLabel;
  final String helper;
  final void Function(String email, String password, AccountRole role) onSubmit;
  final VoidCallback? onForgotPassword;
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
  Widget build(BuildContext context) =>
      BlocBuilder<AuthenticationCubit, AuthenticationState>(
        builder: (context, state) => Padding(
          padding: const EdgeInsets.only(top: 24, bottom: 16),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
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
                          kind: _obscurePassword
                              ? UiIconKind.eye
                              : UiIconKind.eyeOff,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                if (widget.onForgotPassword != null)
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TextButton(
                      onPressed: widget.onForgotPassword,
                      child: Text(AppLocalizations.of(context)!.forgotPassword),
                    ),
                  ),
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
                    onChanged: (value) => setState(
                      () => _role = AccountRole.values.byName(value),
                    ),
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
                  UiText.small(
                    widget.helper,
                    color: UiTheme.of(context).colors.ink2,
                  ),
                const SizedBox(height: 24),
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
        ),
      );
}

Future<void> _showPasswordResetDialog(BuildContext context) async {
  final emailController = TextEditingController();
  final text = AppLocalizations.of(context)!;
  try {
    final requested = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(text.forgotPassword),
        content: UiTextEntry(label: text.email, controller: emailController),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(text.cancel),
          ),
          FilledButton(
            onPressed: () async {
              final failure = await context
                  .read<AuthenticationCubit>()
                  .requestPasswordReset(email: emailController.text);
              if (dialogContext.mounted) {
                Navigator.of(dialogContext).pop(failure == null);
              }
            },
            child: Text(text.sendResetLink),
          ),
        ],
      ),
    );
    if (!context.mounted || requested != true) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(text.passwordResetEmailSent)));

    final tokenController = TextEditingController();
    final passwordController = TextEditingController();
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(text.resetPassword),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              UiTextEntry(label: text.resetToken, controller: tokenController),
              const SizedBox(height: 12),
              UiTextEntry(
                label: text.newPassword,
                obscureText: true,
                controller: passwordController,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(text.cancel),
            ),
            FilledButton(
              onPressed: () async {
                final failure = await context
                    .read<AuthenticationCubit>()
                    .confirmPasswordReset(
                      token: tokenController.text,
                      newPassword: passwordController.text,
                    );
                if (dialogContext.mounted) {
                  Navigator.of(dialogContext).pop(failure == null);
                }
              },
              child: Text(text.resetPassword),
            ),
          ],
        ),
      );
      if (context.mounted && confirmed == true) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(text.passwordResetCompleted)));
      }
    } finally {
      tokenController.dispose();
      passwordController.dispose();
    }
  } finally {
    emailController.dispose();
  }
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
