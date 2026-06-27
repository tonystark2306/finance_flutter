// Theme — port of index.css CSS variables (light + dark) to Flutter.
import 'package:flutter/material.dart';

class AppPalette extends ThemeExtension<AppPalette> {
  final Color background;
  final Color foreground;
  final Color card;
  final Color muted;
  final Color mutedForeground;
  final Color primary;
  final Color primaryForeground;
  final Color border;
  final Color ring;
  final Color danger;
  final Color success;
  final Color warning;

  const AppPalette({
    required this.background,
    required this.foreground,
    required this.card,
    required this.muted,
    required this.mutedForeground,
    required this.primary,
    required this.primaryForeground,
    required this.border,
    required this.ring,
    required this.danger,
    required this.success,
    required this.warning,
  });

  static const light = AppPalette(
    background: Color(0xFFFFFFFF),
    foreground: Color(0xFF0F172A),
    card: Color(0xFFFFFFFF),
    muted: Color(0xFFF1F5F9),
    mutedForeground: Color(0xFF64748B),
    primary: Color(0xFF0F172A),
    primaryForeground: Color(0xFFF8FAFC),
    border: Color(0xFFE2E8F0),
    ring: Color(0xFF94A3B8),
    danger: Color(0xFFEF4444),
    success: Color(0xFF22C55E),
    warning: Color(0xFFF59E0B),
  );

  static const dark = AppPalette(
    background: Color(0xFF0B1120),
    foreground: Color(0xFFE2E8F0),
    card: Color(0xFF0F172A),
    muted: Color(0xFF1E293B),
    mutedForeground: Color(0xFF94A3B8),
    primary: Color(0xFFE2E8F0),
    primaryForeground: Color(0xFF0F172A),
    border: Color(0xFF1E293B),
    ring: Color(0xFF475569),
    danger: Color(0xFFEF4444),
    success: Color(0xFF22C55E),
    warning: Color(0xFFF59E0B),
  );

  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) => this;
}

/// Convenience accessor: `context.palette`.
extension PaletteContext on BuildContext {
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;
}

ThemeData buildTheme(Brightness brightness) {
  final p = brightness == Brightness.dark ? AppPalette.dark : AppPalette.light;
  final base = ThemeData(brightness: brightness, useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: p.background,
    canvasColor: p.background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF3B82F6),
      brightness: brightness,
      surface: p.card,
      // ignore: deprecated_member_use
      background: p.background,
      primary: p.primary,
      onPrimary: p.primaryForeground,
      error: p.danger,
    ),
    textTheme: base.textTheme.apply(
      bodyColor: p.foreground,
      displayColor: p.foreground,
      fontFamily: 'Roboto',
    ),
    dividerColor: p.border,
    extensions: [p],
  );
}
