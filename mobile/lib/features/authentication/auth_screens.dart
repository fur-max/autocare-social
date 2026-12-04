import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/core_providers.dart';
import '../../core/localization/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/brand.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/feedback.dart';
import '../profile/data/profile_repository.dart';
import 'auth_controller.dart';

/// Shared frame for authentication screens: keyboard-aware scroll, max width on tablets.
class _AuthFrame extends StatelessWidget {
  const _AuthFrame({required this.title, required this.subtitle, required this.children, this.showBack = false});
  final String title;
  final String subtitle;
  final List<Widget> children;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: showBack ? AppBar() : null,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(Space.gutter, Space.xl, Space.gutter, Space.xxl),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              children: [
                if (!showBack) ...[const AppLogo(size: 44), const SizedBox(height: Space.xxl)],
                Text(title, style: context.text.displaySmall),
                const SizedBox(height: Space.xs),
                Text(subtitle, style: context.text.bodyLarge?.copyWith(color: context.colors.textSecondary)),
                const SizedBox(height: Space.xxl),
                ...children,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PasswordField extends StatefulWidget {
  const _PasswordField({required this.controller, required this.label, this.validator, this.action = TextInputAction.done, this.onSubmitted, this.autofill});
  final TextEditingController controller;
  final String label;
  final String? Function(String?)? validator;
  final TextInputAction action;
  final VoidCallback? onSubmitted;
  final String? autofill;
  @override
  State<_PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<_PasswordField> {
  bool _obscure = true;
  @override
  Widget build(BuildContext context) => TextFormField(
        controller: widget.controller,
        obscureText: _obscure,
        textInputAction: widget.action,
        autofillHints: widget.autofill == null ? null : [widget.autofill!],
        onFieldSubmitted: (_) => widget.onSubmitted?.call(),
        validator: widget.validator,
        decoration: InputDecoration(
          labelText: widget.label,
          prefixIcon: const Icon(Icons.lock_outline_rounded),
          suffixIcon: IconButton(
            tooltip: widget.label,
            icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
            onPressed: () => setState(() => _obscure = !_obscure),
          ),
        ),
      );
}

// ---------------------------------------------------------------- login
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});
  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    try {
      await ref.read(authControllerProvider.notifier).signIn(_email.text, _password.text);
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final v = Validators(l);
    return _AuthFrame(
      title: l.authWelcomeBack,
      subtitle: l.authLoginSubtitle,
      children: [
        Form(
          key: _form,
          child: AutofillGroup(
            child: Column(children: [
              TextFormField(
                key: const Key('login-email'),
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                validator: v.email,
                decoration: InputDecoration(labelText: l.authEmail, prefixIcon: const Icon(Icons.alternate_email_rounded)),
              ),
              const SizedBox(height: Space.md),
              _PasswordField(controller: _password, label: l.authPassword, validator: v.required, onSubmitted: _submit, autofill: AutofillHints.password),
            ]),
          ),
        ),
        Align(alignment: Alignment.centerRight, child: TextButton(onPressed: () => context.push('/forgot-password'), child: Text(l.authForgotPassword))),
        const SizedBox(height: Space.sm),
        AppButton(key: const Key('login-submit'), label: l.authLogin, loading: _busy, onPressed: _submit),
        const SizedBox(height: Space.xl),
        Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, children: [
          Text(l.authNoAccount, style: context.text.bodyMedium?.copyWith(color: context.colors.textSecondary)),
          TextButton(onPressed: () => context.push('/register'), child: Text(l.authCreateAccount)),
        ]),
        if (ref.read(appConfigProvider).usesAuthEmulator) ...[
          const SizedBox(height: Space.md),
          Text(l.authVerifyEmulatorHint, textAlign: TextAlign.center, style: context.text.bodySmall?.copyWith(color: context.colors.textTertiary)),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------- register
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});
  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _ProfileFields {
  final first = TextEditingController();
  final last = TextEditingController();
  final username = TextEditingController();
  bool terms = false;
  bool privacy = false;
  bool? usernameAvailable;
  void dispose() {
    first.dispose();
    last.dispose();
    username.dispose();
  }
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _p = _ProfileFields();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _password2 = TextEditingController();
  bool _busy = false;
  bool _showConsentError = false;

  Future<void> _submit() async {
    final ok = _form.currentState!.validate();
    setState(() => _showConsentError = !_p.terms || !_p.privacy);
    if (!ok || !_p.terms || !_p.privacy) return;
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    try {
      await ref.read(authControllerProvider.notifier).register(
            email: _email.text,
            password: _password.text,
            profile: _profilePayload(_p, context.lang),
          );
      if (mounted) context.go('/verify-email');
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _p.dispose();
    _email.dispose();
    _password.dispose();
    _password2.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final v = Validators(l);
    return _AuthFrame(
      title: l.authRegisterTitle,
      subtitle: l.authRegisterSubtitle,
      showBack: true,
      children: [
        Form(
          key: _form,
          child: AutofillGroup(
            child: Column(children: [
              _ProfileFormFields(fields: _p, onChanged: () => setState(() {})),
              const SizedBox(height: Space.md),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.newUsername],
                validator: v.email,
                decoration: InputDecoration(labelText: l.authEmail, prefixIcon: const Icon(Icons.alternate_email_rounded)),
              ),
              const SizedBox(height: Space.md),
              _PasswordField(controller: _password, label: l.authPassword, validator: v.password, action: TextInputAction.next, autofill: AutofillHints.newPassword),
              Padding(
                padding: const EdgeInsets.fromLTRB(Space.md, Space.xxs, Space.md, Space.md),
                child: Align(alignment: Alignment.centerLeft, child: Text(l.authPasswordRules, style: context.text.bodySmall?.copyWith(color: context.colors.textTertiary))),
              ),
              _PasswordField(
                controller: _password2,
                label: l.authPasswordRepeat,
                validator: (s) => s != _password.text ? l.validationPasswordMismatch : null,
                onSubmitted: _submit,
              ),
            ]),
          ),
        ),
        const SizedBox(height: Space.md),
        _ConsentRows(fields: _p, showError: _showConsentError, onChanged: () => setState(() {})),
        const SizedBox(height: Space.lg),
        AppButton(label: l.authCreateAccount, loading: _busy, onPressed: _submit),
        const SizedBox(height: Space.md),
        Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, children: [
          Text(l.authHaveAccount, style: context.text.bodyMedium?.copyWith(color: context.colors.textSecondary)),
          TextButton(onPressed: () => context.pop(), child: Text(l.authLogin)),
        ]),
      ],
    );
  }
}

Map<String, Object> _profilePayload(_ProfileFields p, String lang) => {
      'firstName': p.first.text.trim(),
      'lastName': p.last.text.trim(),
      'username': p.username.text.trim().toLowerCase(),
      'acceptTerms': p.terms,
      'acceptPrivacy': p.privacy,
      'locale': lang == 'en' ? 'en' : 'tr',
      'timezone': 'Europe/Istanbul',
    };

class _ProfileFormFields extends ConsumerStatefulWidget {
  const _ProfileFormFields({required this.fields, required this.onChanged});
  final _ProfileFields fields;
  final VoidCallback onChanged;
  @override
  ConsumerState<_ProfileFormFields> createState() => _ProfileFormFieldsState();
}

class _ProfileFormFieldsState extends ConsumerState<_ProfileFormFields> {
  Timer? _debounce;

  void _checkUsername(String value) {
    _debounce?.cancel();
    widget.fields.usernameAvailable = null;
    widget.onChanged();
    final s = value.trim().toLowerCase();
    if (Validators.usernameRe.hasMatch(s) == false) return;
    _debounce = Timer(const Duration(milliseconds: 450), () async {
      // Availability check needs a session; before sign-up the server-side check at submit decides.
      if (ref.read(authControllerProvider).session == null) return;
      try {
        final ok = await ref.read(profileRepositoryProvider).usernameAvailable(s);
        if (mounted && widget.fields.username.text.trim().toLowerCase() == s) {
          widget.fields.usernameAvailable = ok;
          widget.onChanged();
        }
      } catch (_) {}
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final v = Validators(l);
    final f = widget.fields;
    final c = context.colors;
    return Column(children: [
      Row(children: [
        Expanded(
          child: TextFormField(
            controller: f.first,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.words,
            autofillHints: const [AutofillHints.givenName],
            validator: v.required,
            decoration: InputDecoration(labelText: l.authFirstName),
          ),
        ),
        const SizedBox(width: Space.sm),
        Expanded(
          child: TextFormField(
            controller: f.last,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.words,
            autofillHints: const [AutofillHints.familyName],
            validator: v.required,
            decoration: InputDecoration(labelText: l.authLastName),
          ),
        ),
      ]),
      const SizedBox(height: Space.md),
      TextFormField(
        controller: f.username,
        textInputAction: TextInputAction.next,
        autocorrect: false,
        onChanged: _checkUsername,
        validator: (s) => v.username(s) ?? (f.usernameAvailable == false ? l.errorUsernameTaken : null),
        decoration: InputDecoration(
          labelText: l.authUsername,
          prefixText: '@',
          helperText: f.usernameAvailable == true ? l.authUsernameAvailable : l.authUsernameHelp,
          helperStyle: f.usernameAvailable == true ? context.text.bodySmall?.copyWith(color: c.success) : null,
          suffixIcon: f.usernameAvailable == null ? null : Icon(f.usernameAvailable! ? Icons.check_circle_rounded : Icons.cancel_rounded, color: f.usernameAvailable! ? c.success : c.danger),
        ),
      ),
    ]);
  }
}

class _ConsentRows extends StatelessWidget {
  const _ConsentRows({required this.fields, required this.showError, required this.onChanged});
  final _ProfileFields fields;
  final bool showError;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    Widget row(bool value, String text, String route, ValueChanged<bool> set) => Row(children: [
          Checkbox(value: value, onChanged: (v) => set(v ?? false), activeColor: c.brand),
          Expanded(child: GestureDetector(onTap: () => set(!value), child: Text(text, style: context.text.bodyMedium))),
          TextButton(onPressed: () => context.push(route), child: Text(l.authRead)),
        ]);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      row(fields.terms, l.authAcceptTerms, '/legal/terms', (v) {
        fields.terms = v;
        onChanged();
      }),
      row(fields.privacy, l.authAcceptPrivacy, '/legal/privacy', (v) {
        fields.privacy = v;
        onChanged();
      }),
      if (showError && (!fields.terms || !fields.privacy))
        Padding(padding: const EdgeInsets.only(left: Space.md), child: Text(l.validationConsent, style: context.text.bodySmall?.copyWith(color: c.danger))),
    ]);
  }
}

// ---------------------------------------------------------------- profile setup (account exists, profile missing)
class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});
  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _form = GlobalKey<FormState>();
  final _p = _ProfileFields();
  bool _busy = false;
  bool _showConsentError = false;

  Future<void> _submit() async {
    final ok = _form.currentState!.validate();
    setState(() => _showConsentError = !_p.terms || !_p.privacy);
    if (!ok || !_p.terms || !_p.privacy) return;
    setState(() => _busy = true);
    try {
      await ref.read(authControllerProvider.notifier).createProfile(_profilePayload(_p, context.lang));
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _p.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return _AuthFrame(
      title: l.authProfileSetupTitle,
      subtitle: l.authProfileSetupSubtitle,
      children: [
        Form(key: _form, child: _ProfileFormFields(fields: _p, onChanged: () => setState(() {}))),
        const SizedBox(height: Space.md),
        _ConsentRows(fields: _p, showError: _showConsentError, onChanged: () => setState(() {})),
        const SizedBox(height: Space.lg),
        AppButton(label: l.commonContinue, loading: _busy, onPressed: _submit),
        AppButton(label: l.authSignOut, style: AppButtonStyle.ghost, onPressed: () => ref.read(authControllerProvider.notifier).signOut()),
      ],
    );
  }
}

// ---------------------------------------------------------------- forgot password
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});
  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _busy = false;
  bool _sent = false;

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await ref.read(authControllerProvider.notifier).sendPasswordReset(_email.text);
      // Same confirmation whether or not the account exists (no account enumeration).
      if (mounted) setState(() => _sent = true);
    } catch (e) {
      if (mounted && isOfflineError(e)) {
        showError(context, e);
      } else if (mounted) {
        setState(() => _sent = true);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    return _AuthFrame(
      title: l.authResetTitle,
      subtitle: l.authResetSubtitle,
      showBack: true,
      children: [
        AnimatedSwitcher(
          duration: Motion.medium,
          child: _sent
              ? Container(
                  key: const ValueKey('sent'),
                  padding: const EdgeInsets.all(Space.md),
                  decoration: BoxDecoration(color: c.successSoft, borderRadius: BorderRadius.circular(Radii.md)),
                  child: Row(children: [
                    Icon(Icons.mark_email_read_rounded, color: c.success),
                    const SizedBox(width: Space.sm),
                    Expanded(child: Text(l.authResetSent, style: context.text.bodyMedium)),
                  ]),
                )
              : Form(
                  key: _form,
                  child: TextFormField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    validator: Validators(l).email,
                    onFieldSubmitted: (_) => _submit(),
                    decoration: InputDecoration(labelText: l.authEmail, prefixIcon: const Icon(Icons.alternate_email_rounded)),
                  ),
                ),
        ),
        const SizedBox(height: Space.lg),
        if (!_sent) AppButton(label: l.authResetSend, loading: _busy, onPressed: _submit) else AppButton(label: l.authLogin, onPressed: () => context.go('/login')),
      ],
    );
  }
}

// ---------------------------------------------------------------- verify e-mail
class VerifyEmailScreen extends ConsumerStatefulWidget {
  const VerifyEmailScreen({super.key});
  @override
  ConsumerState<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends ConsumerState<VerifyEmailScreen> {
  bool _checking = false;
  bool _resending = false;

  Future<void> _check() async {
    setState(() => _checking = true);
    try {
      final ok = await ref.read(authControllerProvider.notifier).checkEmailVerified();
      if (!mounted) return;
      if (ok) {
        showSuccess(context, context.l10n.authVerifyDone);
        context.go('/home');
      } else {
        showError(context, context.l10n.authVerifyNotYet);
      }
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _resend() async {
    setState(() => _resending = true);
    try {
      await ref.read(authControllerProvider.notifier).resendVerification();
      if (mounted) showSuccess(context, context.l10n.authVerifyResent);
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final email = ref.watch(authControllerProvider).session?.email ?? '';
    return _AuthFrame(
      title: l.authVerifyTitle,
      subtitle: l.authVerifyBody(email),
      children: [
        AppButton(label: l.authVerifyCheck, loading: _checking, onPressed: _check, icon: Icons.verified_rounded),
        const SizedBox(height: Space.sm),
        AppButton(label: l.authVerifyResend, loading: _resending, style: AppButtonStyle.secondary, onPressed: _resend),
        const SizedBox(height: Space.sm),
        AppButton(label: l.authVerifyLater, style: AppButtonStyle.ghost, onPressed: () => context.go('/home')),
        if (ref.read(appConfigProvider).usesAuthEmulator) ...[
          const SizedBox(height: Space.lg),
          Text(l.authVerifyEmulatorHint, textAlign: TextAlign.center, style: context.text.bodySmall?.copyWith(color: context.colors.textTertiary)),
        ],
      ],
    );
  }
}
