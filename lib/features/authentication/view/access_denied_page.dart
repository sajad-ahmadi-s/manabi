import 'package:manabi/features/authentication/widgets/account_action.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:manabi/app/l10n/app_localizations.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:manabi/app/widgets/app_icon.dart';
import 'package:manabi/features/authentication/cubit/authentication_cubit.dart';

final class AccessDeniedPage extends StatelessWidget {
  const AccessDeniedPage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(UiSpacing.sp6),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AppIcon(kind: AppIconKind.shieldOff, size: 48),
                  const SizedBox(height: 20),
                  Text(
                    text.accessDeniedTitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    text.accessDeniedDescription,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  if (Navigator.canPop(context)) ...[
                    AccountAction(
                      label: text.backToDashboard,
                      onPressed: () =>
                          Navigator.of(context)
                              .popUntil((route) => route.isFirst),
                    ),
                    const SizedBox(height: UiSpacing.sp3),
                  ],
                  AccountAction(
                    secondary: true,
                    label: text.signOut,
                    onPressed: () =>
                        context.read<AuthenticationCubit>().signOut(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
