import 'package:manabi/app/widgets/app_action.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:manabi/features/authentication/widgets/account_action.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:manabi/app/l10n/app_localizations.dart';

import 'package:manabi/features/authentication/cubit/authentication_cubit.dart';
import 'package:manabi/features/authentication/models/account_role.dart';
import 'package:manabi/features/authentication/widgets/account_dialog.dart';
import 'package:manabi/features/authentication/widgets/password_entry.dart';

final class EntryForm extends StatefulWidget {
  const EntryForm({super.key});
  @override
  State<EntryForm> createState() => _EntryFormState();
}

final class _EntryFormState extends State<EntryForm> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _name = TextEditingController();
  final _registrationEmail = TextEditingController();
  final _registrationPassword = TextEditingController();
  bool _register = false;
  AccountRole _role = AccountRole.student;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _registrationEmail.dispose();
    _registrationPassword.dispose();
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    final auth = context.read<AuthenticationCubit>();
    if (_register) {
      auth.register(
        email: _registrationEmail.text,
        password: _registrationPassword.text,
        role: _role,
        displayName: _name.text,
      );
    } else {
      auth.signIn(email: _email.text, password: _password.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuthenticationCubit>().state;
    final busy = state.status == AuthenticationStatus.loading;
    final text = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _EntryChoice(
          filled: true,
          enabled: !busy,
          value: _register ? 'register' : 'login',
          options: [
            UiSegmentedChoiceOption(value: 'login', label: text.signIn),
            UiSegmentedChoiceOption(
              value: 'register',
              label: text.createAccount,
            ),
          ],
          onChanged: (mode) {
            if (_register == (mode == 'register')) return;

            context.read<AuthenticationCubit>().clearEntryError();
            setState(() => _register = mode == 'register');
          },
        ),
        const SizedBox(height: UiSpacing.sp5),
        AutofillGroup(
          key: ValueKey(_register),
          onDisposeAction: AutofillContextAction.cancel,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_register) ...[
                UiTextEntry(
                  label: text.optionalName,
                  controller: _name,
                  enabled: !busy,
                  maxLines: 1,
                  autofillHints: const [AutofillHints.name],
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: UiSpacing.sp4),
              ],
              UiTextEntry(
                label: text.email,
                controller: _register ? _registrationEmail : _email,
                enabled: !busy,
                leadingIcon: UiIconKind.mail,
                maxLines: 1,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autocorrect: false,
                enableSuggestions: false,
                autofillHints: [
                  _register
                      ? AutofillHints.newUsername
                      : AutofillHints.username,
                  AutofillHints.email,
                ],
              ),
              const SizedBox(height: UiSpacing.sp4),
              PasswordEntry(
                label: text.password,
                controller: _register ? _registrationPassword : _password,
                enabled: !busy,
                newPassword: _register,
                onSubmit: _submit,
              ),
            ],
          ),
        ),
        if (_register) ...[
          const SizedBox(height: UiSpacing.sp2),
          UiText.small(
            text.passwordGuidance,
            color: UiTheme.of(context).colors.ink2,
          ),
          const SizedBox(height: UiSpacing.sp4),
          UiText.small(text.accountRole),
          const SizedBox(height: UiSpacing.sp2),
          _EntryChoice(
            enabled: !busy,
            value: _role.name,
            options: [
              UiSegmentedChoiceOption(
                value: AccountRole.student.name,
                label: text.student,
              ),
              UiSegmentedChoiceOption(
                value: AccountRole.organizer.name,
                label: text.organizer,
              ),
            ],
            onChanged: (role) =>
                setState(() => _role = AccountRole.values.byName(role)),
          ),
        ] else
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: AppAction(
              variant: AppActionVariant.quiet,
              onPressed: busy
                  ? null
                  : () => showAccountDialog(
                      context,
                      AccountTask.requestReset,
                      initial: _email.text,
                    ),
              label: text.forgotPassword,
            ),
          ),
        if (state.errorMessage case final code?) ...[
          const SizedBox(height: UiSpacing.sp3),
          Semantics(
            liveRegion: true,
            child: UiInlineMessage(
              title: _register ? text.createAccount : text.signIn,
              message: switch (code) {
                'invalid_credentials' => text.invalidCredentials,
                'invalid_name' => text.invalidName,
                'account_exists' => text.accountAlreadyExists,
                'invalid_account_details' => text.invalidAccountDetails,
                'session_missing' => text.sessionExpired,
                _ => text.networkUnavailable,
              },
              tone: UiFeedbackTone.danger,
            ),
          ),
        ],
        const SizedBox(height: UiSpacing.sp4),
        AccountAction(
          label: _register ? text.createAccount : text.signIn,
          isLoading: busy,
          onPressed: busy ? null : _submit,
        ),
      ],
    );
  }
}

/// One keyboard stop per switch. Arrow keys follow the visual reading order.
final class _EntryChoice extends StatelessWidget {
  const _EntryChoice({
    required this.enabled,
    required this.options,
    required this.value,
    required this.onChanged,
    this.filled = false,
  });
  final bool enabled;
  final List<UiSegmentedChoiceOption> options;
  final String value;
  final ValueChanged<String> onChanged;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    void toggle() => onChanged(
      options.first.value == value ? options.last.value : options.first.value,
    );
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
            onChanged((rtl ? options.last : options.first).value),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
            onChanged((rtl ? options.first : options.last).value),
        const SingleActivator(LogicalKeyboardKey.space): toggle,
        const SingleActivator(LogicalKeyboardKey.enter): toggle,
      },
      child: Focus(
        canRequestFocus: enabled,
        child: Builder(
          builder: (context) => DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              border: Focus.of(context).hasFocus
                  ? Border.all(
                      color: UiTheme.of(context).colors.primary,
                      width: 2,
                    )
                  : null,
            ),
            child: ExcludeFocus(
              child: UiSegmentedChoice(
                height: 56,
                filled: filled,
                value: value,
                enabled: enabled,
                options: options,
                onChanged: onChanged,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
