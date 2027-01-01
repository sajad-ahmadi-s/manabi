import 'package:manabi/app/widgets/app_action.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:manabi/app/l10n/app_localizations.dart';
import 'package:manabi/app/widgets/azmoon_saz_logo.dart';
import 'package:manabi/features/demo/widgets/demo_panel.dart';

final class StartupPage extends StatelessWidget {
  const StartupPage({super.key, this.onRetry});

  final Future<void> Function()? onRetry;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(UiSpacing.sp4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const AzmoonSazLogo(),
                  const SizedBox(height: UiSpacing.sp6),
                  Text(
                    text.appTitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    text.splashTagline,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: UiSpacing.sp8),
                  if (onRetry != null) ...[
                    Text(
                      text.offlineSplashTitle,
                      style: Theme.of(context).textTheme.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      text.offlineSplashDescription,
                      style: Theme.of(context).textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    AppAction(
                      onPressed: onRetry,
                      icon: UiIconKind.refresh,
                      label: text.offlineRetry,
                    ),
                    const DemoEntry(),
                  ] else ...[
                    if (!MediaQuery.disableAnimationsOf(context))
                      const Padding(
                        padding: EdgeInsets.only(bottom: UiSpacing.sp3),
                        child: SizedBox.square(
                          dimension: 24,
                          child: CircularProgressIndicator(strokeWidth: 3),
                        ),
                      ),
                    Text(text.startupLoading, textAlign: TextAlign.center),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
