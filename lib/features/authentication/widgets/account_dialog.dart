import 'package:manabi/app/widgets/app_toast.dart';
import 'package:manabi/app/widgets/app_action.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui_kit/ui_kit.dart';

import 'package:manabi/app/l10n/app_localizations.dart';

import 'package:manabi/features/authentication/cubit/authentication_cubit.dart';
import 'package:manabi/features/authentication/data/authentication_repository.dart';
import 'package:manabi/features/authentication/widgets/password_entry.dart';

enum AccountTask { requestReset, confirmReset, profile, password, revoke }

Future<void> showAccountDialog(
  BuildContext context,
  AccountTask task, {
  String initial = '',
}) async {
  final auth = context.read<AuthenticationCubit>();
  final text = AppLocalizations.of(context)!;
  final navigator = Navigator.of(context);
  final completed = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _AccountDialog(task: task, initial: initial, auth: auth),
  );
  if (completed != true || auth.isClosed) return;
  final message = switch (task) {
    AccountTask.requestReset ||
    AccountTask.confirmReset => text.passwordResetCompleted,
    AccountTask.profile => text.profileUpdated,
    AccountTask.password => text.passwordChanged,
    AccountTask.revoke => null,
  };
  if (task == AccountTask.password) await auth.signOut();
  if (message != null && navigator.mounted) {
    showAppToast(navigator.context, message);
  }
}

final class _AccountDialog extends StatefulWidget {
  const _AccountDialog({
    required this.task,
    required this.initial,
    required this.auth,
  });
  final AccountTask task;
  final String initial;
  final AuthenticationCubit auth;

  @override
  State<_AccountDialog> createState() => _AccountDialogState();
}

final class _AccountDialogState extends State<_AccountDialog> {
  late AccountTask _task = widget.task;
  late final _input = TextEditingController(text: widget.initial);
  final _password = TextEditingController();
  bool _busy = false;
  AuthenticationFailure? _failure;

  @override
  void dispose() {
    _input.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _failure = null;
    });
    final auth = widget.auth;
    final failure = await switch (_task) {
      AccountTask.profile => auth.updateProfile(displayName: _input.text),
      AccountTask.password => auth.changePassword(
        currentPassword: _input.text,
        newPassword: _password.text,
      ),
      AccountTask.requestReset => auth.requestPasswordReset(email: _input.text),
      AccountTask.confirmReset => auth.confirmPasswordReset(
        token: _input.text,
        newPassword: _password.text,
      ),
      AccountTask.revoke => auth.revokeAllSessions(),
    };
    if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
    if (failure == null && _task != AccountTask.requestReset) {
      Navigator.pop(context, true);
      return;
    }
    setState(() {
      _busy = false;
      _failure = failure;
      if (failure == null) {
        _input.clear();
        _task = AccountTask.confirmReset;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final title = switch (_task) {
      AccountTask.profile => text.editProfile,
      AccountTask.password => text.changePassword,
      AccountTask.requestReset => text.forgotPassword,
      AccountTask.confirmReset => text.resetPassword,
      AccountTask.revoke => text.signOutAllSessions,
    };
    final error = switch (_failure) {
      null => null,
      AuthenticationRemoteFailure() => text.networkUnavailable,
      SessionNotFoundFailure() => text.sessionExpired,
      InvalidCredentialsFailure() when _task == AccountTask.password =>
        text.wrongCurrentPassword,
      _ => switch (_task) {
        AccountTask.profile => text.invalidName,
        AccountTask.password => text.passwordGuidance,
        AccountTask.requestReset => text.invalidEmail,
        AccountTask.confirmReset => text.resetInvalid,
        AccountTask.revoke => text.networkUnavailable,
      },
    };
    return PopScope(
      canPop: !_busy,
      child: AlertDialog(
        scrollable: true,
        title: Text(title),
        content: SizedBox(
          width: 380,
          child: Column(
            key: ValueKey(_task),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_task == AccountTask.revoke) Text(text.revokeWarning),
              if (_task == AccountTask.requestReset) ...[
                Text(text.resetInstructions),
                const SizedBox(height: UiSpacing.sp4),
                UiTextEntry(
                  label: text.email,
                  controller: _input,
                  enabled: !_busy,
                  maxLines: 1,
                  textInputAction: TextInputAction.done,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  onSubmitted: (_) => _submit(),
                ),
              ],
              if (_task == AccountTask.profile)
                UiTextEntry(
                  label: text.displayName,
                  controller: _input,
                  enabled: !_busy,
                  maxLines: 1,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submit(),
                ),
              if (_task == AccountTask.confirmReset) ...[
                Text(text.passwordResetEmailSent),
                const SizedBox(height: UiSpacing.sp4),
                UiTextEntry(
                  label: text.resetToken,
                  controller: _input,
                  enabled: !_busy,
                  autocorrect: false,
                  enableSuggestions: false,
                  obscureText: true,
                  textInputAction: TextInputAction.next,
                ),
              ],
              if (_task == AccountTask.password)
                PasswordEntry(
                  label: text.currentPassword,
                  controller: _input,
                  enabled: !_busy,
                ),
              if (_task == AccountTask.password ||
                  _task == AccountTask.confirmReset) ...[
                const SizedBox(height: UiSpacing.sp4),
                PasswordEntry(
                  label: text.newPassword,
                  controller: _password,
                  enabled: !_busy,
                  newPassword: true,
                  onSubmit: _submit,
                ),
                const SizedBox(height: UiSpacing.sp2),
                UiText.small(text.passwordGuidance),
              ],
              if (error != null) ...[
                const SizedBox(height: UiSpacing.sp3),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    error,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          AppAction(
            variant: AppActionVariant.quiet,
            onPressed: _busy ? null : () => Navigator.pop(context),
            label: text.cancel,
          ),
          AppAction(
            variant: AppActionVariant.primary,
            onPressed: _busy ? null : _submit,
            isLoading: _busy,
            label: _task == AccountTask.requestReset
                ? text.sendResetLink
                : _task == AccountTask.revoke
                ? text.confirm
                : title,
          ),
        ],
      ),
    );
  }
}
