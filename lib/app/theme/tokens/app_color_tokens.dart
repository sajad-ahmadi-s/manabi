import 'package:flutter/material.dart';

import 'package:azmoon_saz/features/settings/models/app_color_scheme.dart';

final class AppColorTokens {
  const AppColorTokens._({
    required this.seed,
    required this.lightSurface,
    required this.lightBackground,
    required this.darkSurface,
    required this.darkBackground,
  });

  factory AppColorTokens.resolve(AppColorScheme palette) => switch (palette) {
    AppColorScheme.paper => _paper,
    AppColorScheme.sand => _sand,
    AppColorScheme.mist => _mist,
    AppColorScheme.sage => _sage,
    AppColorScheme.lavender => _lavender,
    AppColorScheme.rose => _rose,
    AppColorScheme.porcelain => _porcelain,
    AppColorScheme.midnight => _midnight,
    AppColorScheme.charcoal => _charcoal,
    AppColorScheme.obsidian => _obsidian,
  };

  final Color seed;
  final Color lightSurface;
  final Color lightBackground;
  final Color darkSurface;
  final Color darkBackground;

  static const _paper = AppColorTokens._(
    seed: Color(0xFF3A3A3C),
    lightSurface: Color(0xFFFFFFFF),
    lightBackground: Color(0xFFF5F5F7),
    darkSurface: Color(0xFF1D1D1F),
    darkBackground: Color(0xFF121212),
  );
  static const _sand = AppColorTokens._(
    seed: Color(0xFFB57E2E),
    lightSurface: Color(0xFFFFFDF7),
    lightBackground: Color(0xFFF6F1E8),
    darkSurface: Color(0xFF241F16),
    darkBackground: Color(0xFF19150F),
  );
  static const _mist = AppColorTokens._(
    seed: Color(0xFF3F6FD6),
    lightSurface: Color(0xFFFFFFFF),
    lightBackground: Color(0xFFEEF2F7),
    darkSurface: Color(0xFF141A24),
    darkBackground: Color(0xFF0D1118),
  );
  static const _sage = AppColorTokens._(
    seed: Color(0xFF3FA77B),
    lightSurface: Color(0xFFFFFFFF),
    lightBackground: Color(0xFFEDF2EE),
    darkSurface: Color(0xFF16201A),
    darkBackground: Color(0xFF0F1712),
  );
  static const _lavender = AppColorTokens._(
    seed: Color(0xFF7A4FD6),
    lightSurface: Color(0xFFFFFFFF),
    lightBackground: Color(0xFFEFEBF7),
    darkSurface: Color(0xFF1C1726),
    darkBackground: Color(0xFF130F1B),
  );
  static const _rose = AppColorTokens._(
    seed: Color(0xFFE0557F),
    lightSurface: Color(0xFFFFFFFF),
    lightBackground: Color(0xFFF8EEF1),
    darkSurface: Color(0xFF241720),
    darkBackground: Color(0xFF1A1017),
  );
  static const _porcelain = AppColorTokens._(
    seed: Color(0xFF5B7FB0),
    lightSurface: Color(0xFFFFFFFF),
    lightBackground: Color(0xFFF1F3F5),
    darkSurface: Color(0xFF181A1D),
    darkBackground: Color(0xFF101214),
  );
  static const _midnight = AppColorTokens._(
    seed: Color(0xFF7C6CFF),
    lightSurface: Color(0xFFFFFFFF),
    lightBackground: Color(0xFFF0EFFF),
    darkSurface: Color(0xFF11111A),
    darkBackground: Color(0xFF0B0B11),
  );
  static const _charcoal = AppColorTokens._(
    seed: Color(0xFF6E6E73),
    lightSurface: Color(0xFFFFFFFF),
    lightBackground: Color(0xFFF2F2F4),
    darkSurface: Color(0xFF18181A),
    darkBackground: Color(0xFF101011),
  );
  static const _obsidian = AppColorTokens._(
    seed: Color(0xFF4F8FE0),
    lightSurface: Color(0xFFFFFFFF),
    lightBackground: Color(0xFFF0F5FC),
    darkSurface: Color(0xFF0B0D12),
    darkBackground: Color(0xFF06070A),
  );
}
