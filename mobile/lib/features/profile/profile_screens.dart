import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/localization/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/format.dart';
import '../../core/utils/labels.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/feedback.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/surfaces.dart';
import '../authentication/auth_controller.dart';
import '../community/post_card.dart';
import '../garage/data/garage_repository.dart';
import 'data/profile_repository.dart';
import 'data/user_profile.dart';

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.stats});
  final UserStats stats;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    Widget cell(int v, String label) => Expanded(
          child: Column(children: [
            Text('$v', style: context.text.headlineSmall?.copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
            Text(label, style: context.text.labelMedium?.copyWith(color: c.textSecondary)),
          ]),
        );
    return Panel(
      padding: const EdgeInsets.symmetric(vertical: Space.md),
      child: Row(children: [
        cell(stats.posts, l.profilePosts),
        cell(stats.solved, l.profileSolved),
        cell(stats.replies, l.profileReplies),
        cell(stats.helpfulReceived, l.profileHelpful),
      ]),
    );
  }
}

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = context.colors;
    final auth = ref.watch(authControllerProvider);
    final p = auth.profile;
    final garage = ref.watch(garageProvider);
    if (p == null) {
      return Scaffold(body: ErrorState(error: Exception(), onRetry: () => ref.read(authControllerProvider.notifier).refreshProfile()));
    }
    final lang = context.lang;
    Widget nav(IconData icon, String label, String route, {Color? color}) => ListTile(
          leading: Icon(icon, color: color),
          title: Text(label, style: color == null ? null : TextStyle(color: color)),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => context.push(route),
        );
    return Scaffold(
      appBar: AppBar(
        title: Text(l.profileTitle, style: context.text.headlineSmall),
        actions: [IconAction(icon: Icons.settings_outlined, tooltip: l.settingsTitle, onPressed: () => context.go('/profile/settings')), const SizedBox(width: Space.xs)],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(authControllerProvider.notifier).refreshProfile(),
        child: ListView(padding: const EdgeInsets.fromLTRB(Space.gutter, Space.xs, Space.gutter, Space.xxxl), children: [
          if (auth.offline) const OfflineBanner(),
          Row(children: [
            UserAvatar(name: p.fullName, photoUrl: p.photoUrl, size: 72),
            const SizedBox(width: Space.md),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(p.fullName, style: context.text.headlineSmall),
                Text('@${p.username}', style: context.text.bodyMedium?.copyWith(color: c.textSecondary)),
                if (p.isStaff) ...[
                  const SizedBox(height: Space.xxs),
                  Pill(p.role == 'admin' ? l.profileRoleAdmin : l.profileRoleModerator, fg: c.brand, bg: c.brandSoft, icon: Icons.verified_user_outlined, dense: true),
                ],
              ]),
            ),
          ]),
          if (p.bio != null && p.bio!.isNotEmpty) ...[const SizedBox(height: Space.md), Text(p.bio!, style: context.text.bodyMedium)],
          if (p.createdAt != null) ...[const SizedBox(height: Space.xs), Text(l.profileMemberSince(formatMonthYear(p.createdAt!, lang)), style: context.text.bodySmall?.copyWith(color: c.textTertiary))],
          if (p.isRestricted) ...[
            const SizedBox(height: Space.md),
            Panel(color: c.dangerSoft, child: Text(l.profileRestricted, style: context.text.bodyMedium)),
          ],
          if (!p.emailVerified) ...[
            const SizedBox(height: Space.md),
            Panel(
              color: c.brandSoft,
              onTap: () => context.push('/verify-email'),
              child: Row(children: [
                Icon(Icons.mark_email_unread_outlined, color: c.brand),
                const SizedBox(width: Space.sm),
                Expanded(child: Text(l.homeVerifyBanner, style: context.text.bodySmall)),
              ]),
            ),
          ],
          const SizedBox(height: Space.lg),
          _StatsRow(stats: p.stats),
          const SizedBox(height: Space.md),
          AppButton(label: l.profileEdit, icon: Icons.edit_outlined, style: AppButtonStyle.secondary, onPressed: () => context.go('/profile/edit')),
          SectionHeader(l.profileVehicles, padding: const EdgeInsets.fromLTRB(0, Space.xl, 0, Space.sm)),
          garage.when(
            data: (g) => Column(children: [
              for (final v in g.vehicles)
                Padding(
                  padding: const EdgeInsets.only(bottom: Space.xs),
                  child: Panel(
                    onTap: () => context.go('/garage/${v.id}'),
                    child: Row(children: [
                      Icon(Icons.directions_car_filled_rounded, color: v.id == g.active?.id ? c.brand : c.textTertiary),
                      const SizedBox(width: Space.sm),
                      Expanded(child: Text('${v.displayName} · ${v.year}', style: context.text.titleSmall)),
                      Text(l.commonKm(formatKm(v.mileage, lang)), style: context.text.bodySmall?.copyWith(color: c.textSecondary)),
                    ]),
                  ),
                ),
              if (g.vehicles.isEmpty) Text(l.garageEmpty, style: context.text.bodyMedium?.copyWith(color: c.textSecondary)),
            ]),
            loading: () => const Skeleton(height: 56, radius: Radii.md),
            error: (e, _) => ErrorState(error: e, compact: true, onRetry: () => ref.invalidate(garageProvider)),
          ),
          SectionHeader(l.profileContributions, padding: const EdgeInsets.fromLTRB(0, Space.xl, 0, Space.sm)),
          Panel(
            padding: const EdgeInsets.symmetric(vertical: Space.xs),
            child: Column(children: [
              nav(Icons.article_outlined, l.profileMyPosts, '/profile/posts'),
              nav(Icons.bookmark_border_rounded, l.profileSavedPosts, '/profile/saved'),
              nav(Icons.public_rounded, l.profilePublicInfo, '/users/${p.id}'),
              if (p.isStaff) nav(Icons.admin_panel_settings_outlined, l.profileModeration, '/moderation', color: c.brand),
            ]),
          ),
          const SizedBox(height: Space.xl),
          AppButton(
            label: l.authSignOut,
            style: AppButtonStyle.ghost,
            icon: Icons.logout_rounded,
            onPressed: () async {
              final ok = await confirmDialog(context, title: l.authSignOut, body: l.authSignOutConfirm, confirm: l.authSignOut);
              if (ok) await ref.read(authControllerProvider.notifier).signOut();
            },
          ),
        ]),
      ),
    );
  }
}

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});
  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _form = GlobalKey<FormState>();
  late final UserProfile _p = ref.read(authControllerProvider).profile!;
  late final _first = TextEditingController(text: _p.firstName);
  late final _last = TextEditingController(text: _p.lastName);
  late final _username = TextEditingController(text: _p.username);
  late final _bio = TextEditingController(text: _p.bio ?? '');
  bool _saving = false;
  bool _uploading = false;
  String? _photoUrl;

  @override
  void dispose() {
    for (final c in [_first, _last, _username, _bio]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final f = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 800, imageQuality: 85);
    if (f == null) return;
    setState(() => _uploading = true);
    try {
      final url = await ref.read(profileRepositoryProvider).uploadPhoto(f.path);
      setState(() => _photoUrl = url);
      await ref.read(authControllerProvider.notifier).refreshProfile();
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final updated = await ref.read(profileRepositoryProvider).update({
        'firstName': _first.text.trim(),
        'lastName': _last.text.trim(),
        'username': _username.text.trim().toLowerCase(),
        'bio': _bio.text.trim().isEmpty ? null : _bio.text.trim(),
      });
      ref.read(authControllerProvider.notifier).setProfile(updated);
      if (!mounted) return;
      showSuccess(context, context.l10n.profileSaved);
      context.pop();
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final v = Validators(l);
    final p = ref.watch(authControllerProvider).profile ?? _p;
    return Scaffold(
      appBar: AppBar(title: Text(l.profileEdit)),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(Space.gutter), children: [
          Center(
            child: Stack(children: [
              UserAvatar(name: p.fullName, photoUrl: _photoUrl ?? p.photoUrl, size: 96),
              Positioned(
                right: 0,
                bottom: 0,
                child: IconButton.filled(
                  tooltip: l.profilePhotoChange,
                  onPressed: _uploading ? null : _pickPhoto,
                  icon: _uploading ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.photo_camera_outlined, size: 18),
                ),
              ),
            ]),
          ),
          const SizedBox(height: Space.lg),
          Text(l.profilePublicInfo, style: context.text.titleSmall),
          const SizedBox(height: Space.sm),
          Row(children: [
            Expanded(child: TextFormField(controller: _first, validator: v.required, decoration: InputDecoration(labelText: l.authFirstName))),
            const SizedBox(width: Space.sm),
            Expanded(child: TextFormField(controller: _last, validator: v.required, decoration: InputDecoration(labelText: l.authLastName))),
          ]),
          const SizedBox(height: Space.md),
          TextFormField(controller: _username, validator: v.username, autocorrect: false, decoration: InputDecoration(labelText: l.authUsername, prefixText: '@', helperText: l.authUsernameHelp)),
          const SizedBox(height: Space.md),
          TextFormField(controller: _bio, maxLines: 3, maxLength: 280, decoration: InputDecoration(labelText: l.profileBio, hintText: l.profileBioHint, alignLabelWithHint: true)),
          const SizedBox(height: Space.lg),
          Text(l.profilePrivateInfo, style: context.text.titleSmall),
          const SizedBox(height: Space.sm),
          Panel(
            color: c.surfaceRaised,
            child: Column(children: [
              MetricTile(icon: Icons.alternate_email_rounded, label: l.authEmail, value: p.email ?? '—'),
            ]),
          ),
          const SizedBox(height: Space.xl),
          AppButton(label: l.commonSave, loading: _saving, onPressed: _save),
        ]),
      ),
    );
  }
}

class PublicProfileScreen extends ConsumerWidget {
  const PublicProfileScreen({super.key, required this.uid});
  final String uid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = context.colors;
    final lang = context.lang;
    final profile = ref.watch(publicProfileProvider(uid));
    return Scaffold(
      appBar: AppBar(),
      body: AsyncBody<PublicProfile>(
        value: profile,
        onRetry: () => ref.invalidate(publicProfileProvider(uid)),
        data: (p) => ListView(padding: const EdgeInsets.fromLTRB(Space.gutter, 0, Space.gutter, Space.xxxl), children: [
          Row(children: [
            UserAvatar(name: p.displayName, photoUrl: p.photoUrl, size: 64),
            const SizedBox(width: Space.md),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(p.displayName, style: context.text.headlineSmall),
                Text('@${p.username}', style: context.text.bodyMedium?.copyWith(color: c.textSecondary)),
                if (p.memberSince != null) Text(l.profileMemberSince(formatMonthYear(p.memberSince!, lang)), style: context.text.bodySmall?.copyWith(color: c.textTertiary)),
              ]),
            ),
          ]),
          if (p.bio != null) ...[const SizedBox(height: Space.md), Text(p.bio!, style: context.text.bodyMedium)],
          const SizedBox(height: Space.lg),
          _StatsRow(stats: p.stats),
          SectionHeader(l.profileVehicles, padding: const EdgeInsets.fromLTRB(0, Space.xl, 0, Space.sm)),
          if (p.vehicles.isEmpty)
            Text(l.profileNoVehicles, style: context.text.bodyMedium?.copyWith(color: c.textSecondary))
          else
            Wrap(spacing: Space.xs, runSpacing: Space.xs, children: [
              for (final v in p.vehicles) Pill('${v.label}${v.engine == null ? '' : ' · ${v.engine}'} · ${fuelLabel(l, v.fuelType)}', fg: c.textPrimary, bg: c.surface, icon: Icons.directions_car_filled_outlined),
            ]),
          SectionHeader(l.profilePosts, padding: const EdgeInsets.fromLTRB(0, Space.xl, 0, Space.sm)),
          if (p.posts.isEmpty) Text(l.profileNoPosts, style: context.text.bodyMedium?.copyWith(color: c.textSecondary)),
          for (final post in p.posts) Padding(padding: const EdgeInsets.only(bottom: Space.sm), child: PostCard(post: post, onTap: () => context.push('/community/posts/${post.id}'))),
        ]),
      ),
    );
  }
}
