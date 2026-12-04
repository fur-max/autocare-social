import '../localization/l10n.dart';
import 'format.dart';

/// Form validators mirroring the server-side rules (the server re-validates everything).
class Validators {
  Validators(this.l);
  final AppLocalizations l;

  static final emailRe = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');
  static final usernameRe = RegExp(r'^[a-z0-9_.]{3,20}$');

  String? required(String? v) => (v == null || v.trim().isEmpty) ? l.validationRequired : null;

  String? email(String? v) {
    if (v == null || v.trim().isEmpty) return l.validationRequired;
    return emailRe.hasMatch(v.trim()) ? null : l.validationEmail;
  }

  String? password(String? v) {
    if (v == null || v.isEmpty) return l.validationRequired;
    if (v.length < 8) return l.validationPasswordShort;
    if (!RegExp(r'[A-Za-zÇĞİÖŞÜçğıöşü]').hasMatch(v) || !RegExp(r'\d').hasMatch(v)) return l.validationPasswordWeak;
    return null;
  }

  String? username(String? v) {
    final s = (v ?? '').trim().toLowerCase();
    if (s.isEmpty) return l.validationRequired;
    if (!usernameRe.hasMatch(s) || s.startsWith('.') || s.endsWith('.')) return l.validationUsername;
    return null;
  }

  String? minLength(String? v, int min) {
    if (v == null || v.trim().isEmpty) return l.validationRequired;
    return v.trim().length < min ? l.validationMinLength(min) : null;
  }

  String? mileage(String? v, {bool optional = false}) {
    if (v == null || v.trim().isEmpty) return optional ? null : l.validationRequired;
    final n = parseIntLoose(v);
    if (n == null) return l.validationNumber;
    if (n < 0 || n > 2000000) return l.validationMileageRange;
    return null;
  }

  String? decimal(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    final n = parseDecimal(v);
    return n == null || n < 0 ? l.validationNumber : null;
  }
}
