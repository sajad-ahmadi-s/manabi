import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:azmoon_saz/app/l10n/app_localizations.dart';
import 'package:azmoon_saz/app/widgets/app_action.dart';
import 'package:azmoon_saz/app/widgets/app_icon.dart';
import 'package:azmoon_saz/features/authentication/cubit/authentication_cubit.dart';

final class AccessDeniedPage extends StatelessWidget {
  const AccessDeniedPage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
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
                Text(text.accessDeniedDescription, textAlign: TextAlign.center),
                const SizedBox(height: 24),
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
