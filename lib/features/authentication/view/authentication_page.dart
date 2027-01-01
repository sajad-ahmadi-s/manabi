import 'package:manabi/app/widgets/app_action.dart';
import 'package:flutter/services.dart' show TextInput;
import 'package:manabi/features/authentication/widgets/account_action.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui_kit/ui_kit.dart';

import 'package:manabi/app/l10n/app_localizations.dart';
import 'package:manabi/app/widgets/app_back_button.dart';
import 'package:manabi/app/widgets/azmoon_saz_logo.dart';
import 'package:manabi/features/demo/widgets/demo_panel.dart';

import 'package:manabi/features/authentication/cubit/authentication_cubit.dart';
import 'package:manabi/features/authentication/models/account_role.dart';
import 'package:manabi/features/authentication/models/auth_session.dart';
import 'package:manabi/features/authentication/widgets/account_dialog.dart';
import 'package:manabi/features/authentication/widgets/entry_form.dart';

final class AuthenticationPage extends StatelessWidget {
  const AuthenticationPage({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.select((AuthenticationCubit c) => c.state.session);
    final text = AppLocalizations.of(context)!;
    final canPop = Navigator.canPop(context);
    return BlocListener<AuthenticationCubit, AuthenticationState>(
      listenWhen: (before, after) =>
          before.session == null && after.session != null,
      listener: (context, _) {
        TextInput.finishAutofillContext();
        if (ModalRoute.of(context)?.isCurrent == true &&
            Navigator.canPop(context)) {
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        appBar: session != null || canPop
            ? AppBar(
                automaticallyImplyLeading: false,
                leading: canPop ? const AppBackButton() : null,
                title: session == null ? null : Text(text.account),
              )
            : null,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: SingleChildScrollView(
                padding: EdgeInsets.all(
                  MediaQuery.sizeOf(context).width < 600
                      ? UiSpacing.sp4
                      : UiSpacing.sp6,
                ),
                child: session == null
                    ? const _Entry()
                    : _Account(session: session),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

final class _Entry extends StatelessWidget {
  const _Entry();

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final busy = context.select(
      (AuthenticationCubit c) => c.state.status == AuthenticationStatus.loading,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Center(child: AzmoonSazLogo(size: 56)),
        const SizedBox(height: UiSpacing.sp3),
        UiText.h2(text.accountTitle, textAlign: TextAlign.center),
        const SizedBox(height: UiSpacing.sp2),
        UiText.body(
          text.accountDescription,
          textAlign: TextAlign.center,
          color: UiTheme.of(context).colors.ink2,
        ),
        const SizedBox(height: UiSpacing.sp5),
        const UiSurface(
          padding: EdgeInsets.all(UiSpacing.sp4),
          child: EntryForm(),
        ),
        const SizedBox(height: UiSpacing.sp4),
        DemoEntry(enabled: !busy),
      ],
    );
  }
}

final class _Account extends StatelessWidget {
  const _Account({required this.session});
  final AuthSession session;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final colors = UiTheme.of(context).colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        UiSurface(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  UiAvatar(
                    name: session.displayName.isEmpty
                        ? session.email
                        : session.displayName,
                    size: 48,
                    color: colors.primaryFill,
                  ),
                  const SizedBox(width: UiSpacing.sp3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        UiText.h3(session.displayName),
                        UiText.body(session.email),
                        UiText.small(
                          session.role == AccountRole.organizer
                              ? text.organizer
                              : text.student,
                          color: colors.ink2,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: UiSpacing.sp5),
              AccountAction(
                secondary: true,
                label: text.editProfile,
                onPressed: () => showAccountDialog(
                  context,
                  AccountTask.profile,
                  initial: session.displayName,
                ),
              ),
              const SizedBox(height: UiSpacing.sp3),
              AccountAction(
                secondary: true,
                label: text.changePassword,
                onPressed: () =>
                    showAccountDialog(context, AccountTask.password),
              ),
            ],
          ),
        ),
        const SizedBox(height: UiSpacing.sp5),
        const DemoEntry(),
        const SizedBox(height: UiSpacing.sp5),
        const Divider(),
        const SizedBox(height: UiSpacing.sp3),
        AccountAction(
          secondary: true,
          label: text.signOut,
          onPressed: context.read<AuthenticationCubit>().signOut,
        ),
        const SizedBox(height: UiSpacing.sp2),
        AppAction(
          variant: AppActionVariant.danger,
          onPressed: () => showAccountDialog(context, AccountTask.revoke),
          label: text.signOutAllSessions,
        ),
      ],
    );
  }
}
