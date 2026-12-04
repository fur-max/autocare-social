import 'package:material_ui/material_ui.dart';

/// Semantic colour tokens exposed as a [ThemeExtension]; screens never use raw hex values.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.surface,
    required this.surfaceRaised,
    required this.surfaceSunken,
    required this.border,
    required this.brand,
    required this.brandSoft,
    required this.onBrand,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.success,
    required this.successSoft,
    required this.warning,
    required this.warningSoft,
    required this.danger,
    required this.dangerSoft,
    required this.neutralSoft,
  });

  final Color background;
  final Color surface;
  final Color surfaceRaised;
  final Color surfaceSunken;
  final Color border;
  final Color brand;
  final Color brandSoft;
  final Color onBrand;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color success;
  final Color successSoft;
  final Color warning;
  final Color warningSoft;
  final Color danger;
  final Color dangerSoft;
  final Color neutralSoft;

  static const dark = AppColors(
    background: Color(0xFF0B0F14),
    surface: Color(0xFF131A22),
    surfaceRaised: Color(0xFF1A2330),
    surfaceSunken: Color(0xFF0F151C),
    border: Color(0xFF222D3B),
    brand: Color(0xFF3B82F6),
    brandSoft: Color(0x263B82F6),
    onBrand: Color(0xFFFFFFFF),
    textPrimary: Color(0xFFF8FAFC),
    textSecondary: Color(0xFF94A3B8),
    textTertiary: Color(0xFF64748B),
    success: Color(0xFF22C55E),
    successSoft: Color(0x2622C55E),
    warning: Color(0xFFF59E0B),
    warningSoft: Color(0x26F59E0B),
    danger: Color(0xFFEF4444),
    dangerSoft: Color(0x26EF4444),
    neutralSoft: Color(0x1F94A3B8),
  );

  static const light = AppColors(
    background: Color(0xFFF3F5F8),
    surface: Color(0xFFFFFFFF),
    surfaceRaised: Color(0xFFF8FAFC),
    surfaceSunken: Color(0xFFE9EDF2),
    border: Color(0xFFDCE2EA),
    brand: Color(0xFF2563EB),
    brandSoft: Color(0x1A2563EB),
    onBrand: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF0B0F14),
    textSecondary: Color(0xFF526172),
    textTertiary: Color(0xFF8593A3),
    success: Color(0xFF15803D),
    successSoft: Color(0x1A16A34A),
    warning: Color(0xFFB45309),
    warningSoft: Color(0x1FD97706),
    danger: Color(0xFFDC2626),
    dangerSoft: Color(0x1ADC2626),
    neutralSoft: Color(0x14526172),
  );

  @override
  AppColors copyWith({Color? brand}) => AppColors(
        background: background,
        surface: surface,
        surfaceRaised: surfaceRaised,
        surfaceSunken: surfaceSunken,
        border: border,
        brand: brand ?? this.brand,
        brandSoft: brandSoft,
        onBrand: onBrand,
        textPrimary: textPrimary,
        textSecondary: textSecondary,
        textTertiary: textTertiary,
        success: success,
        successSoft: successSoft,
        warning: warning,
        warningSoft: warningSoft,
        danger: danger,
        dangerSoft: dangerSoft,
        neutralSoft: neutralSoft,
      );

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      background: l(background, other.background),
      surface: l(surface, other.surface),
      surfaceRaised: l(surfaceRaised, other.surfaceRaised),
      surfaceSunken: l(surfaceSunken, other.surfaceSunken),
      border: l(border, other.border),
      brand: l(brand, other.brand),
      brandSoft: l(brandSoft, other.brandSoft),
      onBrand: l(onBrand, other.onBrand),
      textPrimary: l(textPrimary, other.textPrimary),
      textSecondary: l(textSecondary, other.textSecondary),
      textTertiary: l(textTertiary, other.textTertiary),
      success: l(success, other.success),
      successSoft: l(successSoft, other.successSoft),
      warning: l(warning, other.warning),
      warningSoft: l(warningSoft, other.warningSoft),
      danger: l(danger, other.danger),
      dangerSoft: l(dangerSoft, other.dangerSoft),
      neutralSoft: l(neutralSoft, other.neutralSoft),
    );
  }
}

extension AppColorsX on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
  TextTheme get text => Theme.of(this).textTheme;
  bool get reduceMotion => MediaQuery.maybeDisableAnimationsOf(this) ?? false;
}
