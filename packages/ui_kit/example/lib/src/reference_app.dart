import 'package:ui_kit/ui_kit.dart';
import 'package:material_ui/material_ui.dart';

import 'reference_shell/reference_footer.dart';
import 'reference_shell/reference_hero.dart';
import 'reference_shell/reference_top_bar.dart';
import 'reference_theme_controller.dart';
import 'sections/color_tokens_section.dart';
import 'sections/components_section.dart';
import 'sections/for_developers_section.dart';
import 'sections/iconography_section.dart';
import 'sections/space_radius_elevation_section.dart';
import 'sections/themes_section.dart';
import 'sections/typography_section.dart';

final class ElvaDesignKitReferenceApp extends StatefulWidget {
  const ElvaDesignKitReferenceApp({super.key});

  @override
  State<ElvaDesignKitReferenceApp> createState() {
    return _ElvaDesignKitReferenceAppState();
  }
}

final class _ElvaDesignKitReferenceAppState
    extends State<ElvaDesignKitReferenceApp> {
  ReferenceThemeMode _mode = ReferenceThemeMode.paper;
  bool _isRtl = false;

  @override
  Widget build(BuildContext context) {
    final themeData = _mode.themeData;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'The Apple Era UI Kit',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: themeData.colors.cream0,
        colorScheme: ColorScheme.fromSeed(
          seedColor: themeData.colors.ai4,
          brightness: _mode.isDark ? Brightness.dark : Brightness.light,
        ),
      ),
      home: ElvaTheme(
        data: themeData,
        child: Directionality(
          textDirection: _isRtl ? TextDirection.rtl : TextDirection.ltr,
          child: DefaultTextStyle.merge(
            style: TextStyle(
              fontFamily: _isRtl ? 'Vazirmatn' : null,
              package: _isRtl ? 'ui_kit' : null,
            ),
            child: ReferenceDesignKitPage(
              mode: _mode,
              isRtl: _isRtl,
              onModeChanged: _setMode,
              onDirectionChanged: _setDirection,
            ),
          ),
        ),
      ),
    );
  }

  void _setMode(ReferenceThemeMode mode) {
    setState(() {
      _mode = mode;
    });
  }

  void _setDirection(bool isRtl) {
    setState(() {
      _isRtl = isRtl;
    });
  }
}

final class ReferenceDesignKitPage extends StatelessWidget {
  const ReferenceDesignKitPage({
    required this.mode,
    required this.isRtl,
    required this.onModeChanged,
    required this.onDirectionChanged,
    super.key,
  });

  final ReferenceThemeMode mode;
  final bool isRtl;
  final ValueChanged<ReferenceThemeMode> onModeChanged;
  final ValueChanged<bool> onDirectionChanged;

  @override
  Widget build(BuildContext context) {
    final theme = ElvaTheme.of(context);

    return Scaffold(
      backgroundColor: theme.colors.cream0,
      body: ColoredBox(
        color: theme.colors.cream0,
        child: SafeArea(
          bottom: false,
          child: Column(
            children: <Widget>[
              ReferenceTopBar(
                mode: mode,
                isRtl: isRtl,
                onModeChanged: onModeChanged,
                onDirectionChanged: onDirectionChanged,
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 90),
                  child: ReferencePageWidth(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        ReferenceHero(mode: mode),
                        const ColorTokensSection(),
                        const TypographySection(),
                        const SpaceRadiusElevationSection(),
                        const ComponentsSection(),
                        const IconographySection(),
                        ThemesSection(
                          activeMode: mode,
                          onModeChanged: onModeChanged,
                        ),
                        const ForDevelopersSection(),
                        const ReferenceFooter(),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class ReferencePageWidth extends StatelessWidget {
  const ReferencePageWidth({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final horizontalPadding = width < 720 ? 20.0 : 40.0;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1180),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          child: child,
        ),
      ),
    );
  }
}
