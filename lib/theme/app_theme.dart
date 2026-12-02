import 'package:flutter/material.dart';

/// Semantic colors for price movement, tuned per brightness.
@immutable
class MarketColors extends ThemeExtension<MarketColors> {
  const MarketColors({required this.up, required this.down});

  final Color up;
  final Color down;

  Color forChange(double? change) => (change ?? 0) >= 0 ? up : down;

  @override
  MarketColors copyWith({Color? up, Color? down}) =>
      MarketColors(up: up ?? this.up, down: down ?? this.down);

  @override
  MarketColors lerp(MarketColors? other, double t) {
    if (other == null) return this;
    return MarketColors(
      up: Color.lerp(up, other.up, t)!,
      down: Color.lerp(down, other.down, t)!,
    );
  }
}

extension MarketColorsX on BuildContext {
  MarketColors get marketColors => Theme.of(this).extension<MarketColors>()!;
}

class AppTheme {
  AppTheme._();

  static const _seed = Color(0xFF3D7BFF);

  static ThemeData light() => _build(
        ColorScheme.fromSeed(seedColor: _seed).copyWith(
          surface: const Color(0xFFF7F8FB),
          surfaceContainerLow: Colors.white,
          surfaceContainer: const Color(0xFFEFF1F6),
          surfaceContainerHigh: const Color(0xFFE7EAF1),
        ),
        const MarketColors(up: Color(0xFF0E9F6E), down: Color(0xFFE02D3C)),
      );

  static ThemeData dark() => _build(
        ColorScheme.fromSeed(seedColor: _seed, brightness: Brightness.dark)
            .copyWith(
          surface: const Color(0xFF0B0E14),
          surfaceContainerLow: const Color(0xFF131722),
          surfaceContainer: const Color(0xFF1A1F2C),
          surfaceContainerHigh: const Color(0xFF222837),
        ),
        const MarketColors(up: Color(0xFF2EBD85), down: Color(0xFFF6465D)),
      );

  static ThemeData _build(ColorScheme scheme, MarketColors market) {
    final base = ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      scaffoldBackgroundColor: scheme.surface,
      extensions: [market],
    );
    return base.copyWith(
      textTheme: base.textTheme.apply(
        bodyColor: scheme.onSurface,
        displayColor: scheme.onSurface,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLow,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.4)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainer,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.6)),
        showCheckmark: false,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
      ),
      snackBarTheme:
          const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    );
  }
}
