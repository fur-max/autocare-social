

import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/services.dart';

import 'app_colors.dart';
import 'tokens.dart';

/// Builds the AutoCare design system on top of Material 3. Material widgets are kept for
/// accessibility and platform behaviour, but every visual default is overridden here.
abstract final class AppTheme {
  static const _family = 'Manrope';

  static TextStyle _t(double size, FontWeight weight, {double height = 1.3, double spacing = 0}) => TextStyle(
        fontFamily: _family,
        fontSize: size,
        fontWeight: weight,
        // Manrope ships as a variable font: drive the weight axis explicitly.
        fontVariations: [FontVariation.weight(weight.value.toDouble())],
        height: height,
        letterSpacing: spacing,
      );

  static TextTheme _textTheme(AppColors c) {
    final base = TextTheme(
      displayLarge: _t(44, FontWeight.w800, height: 1.05, spacing: -1.2),
      displayMedium: _t(34, FontWeight.w800, height: 1.1, spacing: -0.8),
      displaySmall: _t(28, FontWeight.w700, height: 1.15, spacing: -0.5),
      headlineMedium: _t(24, FontWeight.w700, height: 1.2, spacing: -0.4),
      headlineSmall: _t(20, FontWeight.w700, height: 1.25, spacing: -0.2),
      titleLarge: _t(18, FontWeight.w700, height: 1.3, spacing: -0.1),
      titleMedium: _t(16, FontWeight.w600, height: 1.35),
      titleSmall: _t(14, FontWeight.w600, height: 1.35),
      bodyLarge: _t(16, FontWeight.w500, height: 1.5),
      bodyMedium: _t(14, FontWeight.w500, height: 1.5),
      bodySmall: _t(12.5, FontWeight.w500, height: 1.45),
      labelLarge: _t(15, FontWeight.w700, height: 1.2, spacing: 0.1),
      labelMedium: _t(12.5, FontWeight.w600, height: 1.2, spacing: 0.2),
      labelSmall: _t(11, FontWeight.w700, height: 1.2, spacing: 0.6),
    );
    return base.apply(bodyColor: c.textPrimary, displayColor: c.textPrimary);
  }

  /// Tabular figures so animated numbers do not jitter.
  static const tabular = [FontFeature.tabularFigures()];

  static ThemeData light() => _build(Brightness.light, AppColors.light);
  static ThemeData dark() => _build(Brightness.dark, AppColors.dark);

  static ThemeData _build(Brightness brightness, AppColors c) {
    final text = _textTheme(c);
    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.brand,
      onPrimary: c.onBrand,
      secondary: c.brand,
      onSecondary: c.onBrand,
      error: c.danger,
      onError: Colors.white,
      surface: c.surface,
      onSurface: c.textPrimary,
      surfaceContainerHighest: c.surfaceRaised,
      outline: c.border,
      outlineVariant: c.border,
    );
    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(Radii.sm),
      borderSide: BorderSide(color: c.border),
    );
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: c.background,
      fontFamily: _family,
      textTheme: text,
      extensions: [c],
      splashFactory: InkSparkle.splashFactory,
      visualDensity: VisualDensity.standard,
      appBarTheme: AppBarTheme(
        backgroundColor: c.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge,
        foregroundColor: c.textPrimary,
        systemOverlayStyle: brightness == Brightness.dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      ),
      dividerTheme: DividerThemeData(color: c.border, thickness: 1, space: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surfaceSunken,
        contentPadding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: 15),
        border: inputBorder,
        enabledBorder: inputBorder.copyWith(borderSide: BorderSide(color: c.surfaceSunken)),
        focusedBorder: inputBorder.copyWith(borderSide: BorderSide(color: c.brand, width: 1.6)),
        errorBorder: inputBorder.copyWith(borderSide: BorderSide(color: c.danger)),
        focusedErrorBorder: inputBorder.copyWith(borderSide: BorderSide(color: c.danger, width: 1.6)),
        labelStyle: text.bodyMedium?.copyWith(color: c.textSecondary),
        floatingLabelStyle: text.bodyMedium?.copyWith(color: c.brand, fontWeight: FontWeight.w600),
        hintStyle: text.bodyMedium?.copyWith(color: c.textTertiary),
        helperStyle: text.bodySmall?.copyWith(color: c.textTertiary),
        errorStyle: text.bodySmall?.copyWith(color: c.danger),
        prefixIconColor: c.textSecondary,
        suffixIconColor: c.textSecondary,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.brand,
          foregroundColor: c.onBrand,
          disabledBackgroundColor: c.neutralSoft,
          disabledForegroundColor: c.textTertiary,
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.md)),
          textStyle: text.labelLarge,
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.textPrimary,
          minimumSize: const Size.fromHeight(54),
          side: BorderSide(color: c.border),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.md)),
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: c.brand, textStyle: text.labelLarge, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.sm))),
      ),
      iconButtonTheme: IconButtonThemeData(style: IconButton.styleFrom(foregroundColor: c.textPrimary)),
      chipTheme: ChipThemeData(
        backgroundColor: c.surfaceRaised,
        selectedColor: c.brandSoft,
        side: BorderSide(color: c.border),
        labelStyle: text.labelMedium?.copyWith(color: c.textPrimary),
        secondaryLabelStyle: text.labelMedium?.copyWith(color: c.brand),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.sm)),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        showCheckmark: false,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: c.surface,
        showDragHandle: true,
        dragHandleColor: c.border,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.lg))),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.lg)),
        titleTextStyle: text.titleLarge,
        contentTextStyle: text.bodyMedium?.copyWith(color: c.textSecondary),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.textPrimary,
        contentTextStyle: text.bodyMedium?.copyWith(color: c.background),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.sm)),
        insetPadding: const EdgeInsets.fromLTRB(Space.md, 0, Space.md, Space.md),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.onBrand : c.textTertiary),
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.brand : c.surfaceSunken),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: c.brand, linearTrackColor: c.surfaceSunken, circularTrackColor: c.surfaceSunken),
      listTileTheme: ListTileThemeData(
        iconColor: c.textSecondary,
        textColor: c.textPrimary,
        titleTextStyle: text.titleSmall,
        subtitleTextStyle: text.bodySmall?.copyWith(color: c.textSecondary),
        contentPadding: const EdgeInsets.symmetric(horizontal: Space.md),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android: CupertinoPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      }),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(color: c.textPrimary, borderRadius: BorderRadius.circular(Radii.sm)),
        textStyle: text.bodySmall?.copyWith(color: c.background),
      ),
    );
  }
}
