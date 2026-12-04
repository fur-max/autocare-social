import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/errors/app_exception.dart';
import '../../core/localization/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/format.dart';
import '../../core/utils/labels.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/feedback.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/surfaces.dart';
import '../authentication/auth_controller.dart';
import '../issue_matching/similar_widgets.dart';
import 'data/community_models.dart';
import 'data/community_repository.dart';
import 'post_card.dart';

class PostDetailScreen extends ConsumerStatefulWidget {
  const PostDetailScreen({super.key, required this.postId});
  final String postId;
  @override
  ConsumerState<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends ConsumerState<PostDetailScreen> {
  Post? _post;
  final List<Reply> _replies = [];
  Object? _error;
  bool _loading = true;
  final _replyCtrl = TextEditingController();
  bool _sending = false;

  CommunityRepository get _repo => ref.read(communityRepositoryProvider);

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _replyCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = _post == null;
      _error = null;
    });
    try {
      final results = await Future.wait([_repo.post(widget.postId), _repo.replies(widget.postId)]);
      setState(() {
        _post = results[0] as Post;
        _replies
          ..clear()
          ..addAll((results[1] as dynamic).items as List<Reply>);
      });
    } catch (e) {
      setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // Optimistic toggles: UI updates immediately, reverts if the server refuses.
  Future<void> _toggleHelpful() async {
    final p = _post!;
    if (p.viewerIsOwner) return showError(context, context.l10n.postCannotHelpOwn);
    final next = !p.viewerHelpful;
    setState(() => _post = p.copyWith(viewerHelpful: next, helpful: p.helpful + (next ? 1 : -1)));
    try {
      await _repo.setHelpful(p.id, next);
    } catch (e) {
      if (!mounted) return;
      setState(() => _post = p);
      showError(context, e);
    }
  }

  Future<void> _toggleSaved() async {
    final p = _post!;
    final next = !p.viewerSaved;
    setState(() => _post = p.copyWith(viewerSaved: next, saves: p.saves + (next ? 1 : -1)));
    try {
      await _repo.setSaved(p.id, next);
      if (mounted && next) showSuccess(context, context.l10n.postSavedState);
    } catch (e) {
      if (!mounted) return;
      setState(() => _post = p);
      showError(context, e);
    }
  }

  Future<void> _toggleReplyHelpful(int i) async {
    final r = _replies[i];
    if (r.viewerIsOwner) return showError(context, context.l10n.postCannotHelpOwn);
    final next = !r.viewerHelpful;
    setState(() => _replies[i] = r.copyWith(viewerHelpful: next, helpfulCount: r.helpfulCount + (next ? 1 : -1)));
    try {
      await _repo.setHelpful(_post!.id, next, replyId: r.id);
    } catch (e) {
      if (!mounted) return;
      setState(() => _replies[i] = r);
      showError(context, e);
    }
  }

  Future<void> _sendReply() async {
    final text = _replyCtrl.text.trim();
    if (text.length < 2) return;
    setState(() => _sending = true);
    try {
      final r = await _repo.reply(_post!.id, text);
      if (!mounted) return;
      _replyCtrl.clear();
      FocusScope.of(context).unfocus();
      setState(() {
        _replies.add(r);
        _post = _post!.copyWith(replies: _post!.replies + 1);
      });
      unawaited(HapticFeedback.mediumImpact());
    } on AppException catch (e) {
      if (!mounted) return;
      showError(context, e);
      if (e.kind == AppErrorKind.emailNotVerified) unawaited(context.push('/verify-email'));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _report({String? replyId}) async {
    final l = context.l10n;
    final reasons = [
      ('spam', l.postReportSpam),
      ('abuse', l.postReportAbuse),
      ('personal_data', l.postReportPersonal),
      ('dangerous_advice', l.postReportDangerous),
      ('off_topic', l.postReportOffTopic),
      ('other', l.postReportOther),
    ];
    final reason = await showAppSheet<String>(context, builder: (ctx) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SheetHeader(title: l.postReportTitle),
          for (final (k, label) in reasons) ListTile(title: Text(label), trailing: const Icon(Icons.chevron_right_rounded), onTap: () => Navigator.pop(ctx, k)),
          const SizedBox(height: Space.md),
        ]));
    if (reason == null) return;
    try {
      await _repo.report(_post!.id, reason, replyId: replyId);
      if (mounted) showSuccess(context, l.postReportSent);
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  Future<void> _solve() async {
    final l = context.l10n;
    final ctrl = TextEditingController();
    String? accepted;
    final ok = await showAppSheet<bool>(context, builder: (ctx) => StatefulBuilder(builder: (ctx, setSheet) {
          return Padding(
            padding: const EdgeInsets.only(bottom: Space.lg),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              SheetHeader(title: l.postSolveTitle, subtitle: l.postSolveHint),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Space.gutter),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  TextField(controller: ctrl, autofocus: true, maxLines: 4, maxLength: 2000, decoration: InputDecoration(labelText: l.postSolution)),
                  if (_replies.any((r) => !r.viewerIsOwner)) ...[
                    Text(l.postSolveAccepted, style: ctx.text.labelLarge),
                    const SizedBox(height: Space.xs),
                    RadioGroup<String>(
                      groupValue: accepted,
                      onChanged: (v) => setSheet(() => accepted = v),
                      child: Column(children: [
                        for (final r in _replies.where((r) => !r.viewerIsOwner))
                          RadioListTile<String>(
                            contentPadding: EdgeInsets.zero,
                            value: r.id,
                            toggleable: true,
                            title: Text(r.body, maxLines: 2, overflow: TextOverflow.ellipsis, style: ctx.text.bodyMedium),
                            subtitle: Text('@${r.author.username}'),
                          ),
                      ]),
                    ),
                  ],
                  const SizedBox(height: Space.md),
                  AppButton(label: l.postMarkSolved, onPressed: () {
                    if (ctrl.text.trim().length >= 10) Navigator.pop(ctx, true);
                  }),
                ]),
              ),
            ]),
          );
        }));
    final text = ctrl.text.trim();
    ctrl.dispose();
    if (ok != true) return;
    try {
      final p = await _repo.solve(_post!.id, text, acceptedReplyId: accepted);
      setState(() => _post = p);
      if (mounted) showSuccess(context, l.postSolved);
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  Future<void> _reopen() async {
    try {
      final p = await _repo.reopen(_post!.id);
      setState(() => _post = p);
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  Future<void> _delete() async {
    final l = context.l10n;
    final ok = await confirmDialog(context, title: l.postDeleteTitle, body: l.postDeleteBody, confirm: l.commonDelete, destructive: true);
    if (!ok) return;
    try {
      await _repo.delete(_post!.id);
      if (!mounted) return;
      showSuccess(context, l.postDeleted);
      context.pop();
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  Future<void> _deleteReply(int i) async {
    final l = context.l10n;
    final ok = await confirmDialog(context, title: l.commonDelete, body: _replies[i].body, confirm: l.commonDelete, destructive: true);
    if (!ok) return;
    try {
      await _repo.deleteReply(_post!.id, _replies[i].id);
      setState(() {
        _replies.removeAt(i);
        _post = _post!.copyWith(replies: _post!.replies - 1);
      });
      if (mounted) showSuccess(context, l.postReplyDeleted);
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    if (_loading) return Scaffold(appBar: AppBar(), body: const SkeletonList(count: 4, itemHeight: 110));
    if (_error != null || _post == null) return Scaffold(appBar: AppBar(), body: ErrorState(error: _error ?? const AppException(AppErrorKind.notFound), onRetry: _load));
    final p = _post!;
    final c = context.colors;
    final lang = context.lang;
    final vocab = ref.watch(vocabularyProvider).valueOrNull;
    final me = ref.watch(authControllerProvider).profile;

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconAction(icon: p.viewerSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded, tooltip: p.viewerSaved ? l.postSavedState : l.postSave, onPressed: _toggleSaved),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_horiz_rounded),
            onSelected: (k) {
              if (k == 'report') _report();
              if (k == 'delete') _delete();
              if (k == 'solve') _solve();
              if (k == 'reopen') _reopen();
            },
            itemBuilder: (_) => [
              if (p.viewerIsOwner && !p.isSolved) PopupMenuItem(value: 'solve', child: Text(l.postMarkSolved)),
              if (p.viewerIsOwner && p.isSolved) PopupMenuItem(value: 'reopen', child: Text(l.postReopen)),
              if (!p.viewerIsOwner) PopupMenuItem(value: 'report', child: Text(l.postReport)),
              if (p.viewerIsOwner) PopupMenuItem(value: 'delete', child: Text(l.commonDelete, style: TextStyle(color: c.danger))),
            ],
          ),
        ],
      ),
      body: Column(children: [
        Expanded(
          child: RefreshIndicator(
            onRefresh: _load,
            child: ListView(padding: const EdgeInsets.fromLTRB(Space.gutter, 0, Space.gutter, Space.xl), children: [
              Row(children: [
                PostStatusPill(post: p),
                const SizedBox(width: Space.xs),
                Pill(postTypeLabel(l, p.type), fg: c.textSecondary, bg: c.neutralSoft, dense: true),
                if (p.isDemo) ...[const SizedBox(width: Space.xs), DemoBadge(label: l.commonDemoBadge)],
              ]),
              const SizedBox(height: Space.sm),
              Text(p.title, style: context.text.headlineMedium),
              const SizedBox(height: Space.md),
              InkWell(
                onTap: p.author.isDeleted ? null : () => context.push('/users/${p.author.uid}'),
                child: Row(children: [
                  UserAvatar(name: p.author.displayName, photoUrl: p.author.photoUrl, size: 36),
                  const SizedBox(width: Space.sm),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(p.author.displayName, style: context.text.titleSmall),
                      Text('@${p.author.username} · ${relativeTime(l, p.createdAt, lang)}', style: context.text.bodySmall?.copyWith(color: c.textTertiary)),
                    ]),
                  ),
                ]),
              ),
              const SizedBox(height: Space.md),
              Panel(
                color: c.surfaceRaised,
                padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.sm),
                child: Row(children: [
                  Icon(Icons.directions_car_filled_outlined, size: 18, color: c.textSecondary),
                  const SizedBox(width: Space.sm),
                  Expanded(
                    child: Text(
                      [
                        p.vehicle.label,
                        if (p.vehicle.engine != null) p.vehicle.engine!,
                        fuelLabel(l, p.vehicle.fuelType),
                        transmissionLabel(l, p.vehicle.transmission),
                        if (p.mileage != null) l.postAtMileage(formatKm(p.mileage!, lang)),
                      ].join(' · '),
                      style: context.text.bodySmall,
                    ),
                  ),
                ]),
              ),
              const SizedBox(height: Space.md),
              SelectableText(p.body, style: context.text.bodyLarge),
              if (p.tags.isNotEmpty || p.conditions.isNotEmpty) ...[
                const SizedBox(height: Space.md),
                Wrap(spacing: 6, runSpacing: 6, children: [
                  for (final t in p.tags) Pill(vocab?.tagLabel(t, lang) ?? t, fg: c.brand, bg: c.brandSoft, dense: true),
                  for (final t in p.conditions) Pill(vocab?.conditionLabel(t, lang) ?? t, fg: c.textSecondary, bg: c.neutralSoft, icon: Icons.schedule_rounded, dense: true),
                ]),
              ],
              if (p.photos.isNotEmpty) ...[
                const SizedBox(height: Space.md),
                SizedBox(
                  height: 160,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: p.photos.length,
                    separatorBuilder: (_, __) => const SizedBox(width: Space.sm),
                    itemBuilder: (_, i) => GestureDetector(
                      onTap: () => showDialog<void>(context: context, builder: (_) => Dialog(child: InteractiveViewer(child: CachedNetworkImage(imageUrl: p.photos[i])))),
                      child: ClipRRect(borderRadius: BorderRadius.circular(Radii.md), child: CachedNetworkImage(imageUrl: p.photos[i], width: 200, fit: BoxFit.cover, memCacheWidth: 600)),
                    ),
                  ),
                ),
              ],
              if (p.serviceAction != null) ...[const SizedBox(height: Space.md), _LabeledBlock(label: l.postServiceAction, text: p.serviceAction!)],
              if (p.outcome != null && p.type != 'solution') ...[const SizedBox(height: Space.sm), _LabeledBlock(label: l.postOutcome, text: p.outcome!)],
              if (p.isSolved && p.solution != null) ...[
                const SizedBox(height: Space.md),
                Panel(
                  color: c.successSoft,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [Icon(Icons.check_circle_rounded, color: c.success, size: 18), const SizedBox(width: 6), Text(l.postSolution, style: context.text.titleSmall?.copyWith(color: c.success))]),
                    const SizedBox(height: Space.xs),
                    Text(p.solution!, style: context.text.bodyMedium),
                  ]),
                ),
              ],
              if (p.symptomCategory == 'brakes' || p.symptomCategory == 'steering_suspension' || p.symptomCategory == 'tires') ...[
                const SizedBox(height: Space.md),
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Icon(Icons.health_and_safety_outlined, size: 16, color: c.warning),
                  const SizedBox(width: 6),
                  Expanded(child: Text(l.communityDisclaimer, style: context.text.bodySmall?.copyWith(color: c.textSecondary))),
                ]),
              ],
              const SizedBox(height: Space.md),
              Row(children: [
                _ActionChip(icon: p.viewerHelpful ? Icons.thumb_up_alt_rounded : Icons.thumb_up_alt_outlined, label: '${l.postHelpful} · ${p.helpful}', active: p.viewerHelpful, onTap: _toggleHelpful),
                const SizedBox(width: Space.xs),
                _ActionChip(icon: p.viewerSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded, label: p.viewerSaved ? l.postSavedState : l.postSave, active: p.viewerSaved, onTap: _toggleSaved),
                const Spacer(),
                if (p.viewerIsOwner && !p.isSolved) TextButton.icon(onPressed: _solve, icon: const Icon(Icons.task_alt_rounded, size: 18), label: Text(l.postMarkSolved)),
              ]),

              _SimilarSection(postId: p.id),

              SectionHeader(l.postReplies(p.replies), padding: const EdgeInsets.only(top: Space.xl, bottom: Space.sm)),
              if (_replies.isEmpty)
                Text(l.postNoReplies, style: context.text.bodyMedium?.copyWith(color: c.textSecondary))
              else
                for (final (i, r) in _replies.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Space.sm),
                    child: Panel(
                      color: r.id == p.acceptedReplyId ? c.successSoft : null,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          UserAvatar(name: r.author.displayName, photoUrl: r.author.photoUrl, size: 28),
                          const SizedBox(width: Space.xs),
                          Expanded(child: Text('@${r.author.username} · ${relativeTime(l, r.createdAt, lang)}', style: context.text.labelMedium?.copyWith(color: c.textSecondary))),
                          if (r.id == p.acceptedReplyId) Pill(l.postAcceptedReply, fg: c.success, bg: c.surface, icon: Icons.check_rounded, dense: true),
                        ]),
                        const SizedBox(height: Space.xs),
                        Text(r.body, style: context.text.bodyMedium),
                        Row(children: [
                          TextButton.icon(
                            onPressed: () => _toggleReplyHelpful(i),
                            icon: Icon(r.viewerHelpful ? Icons.thumb_up_alt_rounded : Icons.thumb_up_alt_outlined, size: 16),
                            label: Text('${r.helpfulCount}'),
                          ),
                          const Spacer(),
                          if (r.viewerIsOwner)
                            IconButton(tooltip: l.commonDelete, icon: Icon(Icons.delete_outline_rounded, size: 18, color: c.textTertiary), onPressed: () => _deleteReply(i))
                          else if (me != null)
                            IconButton(tooltip: l.postReport, icon: Icon(Icons.flag_outlined, size: 18, color: c.textTertiary), onPressed: () => _report(replyId: r.id)),
                        ]),
                      ]),
                    ),
                  ),
            ]),
          ),
        ),
        // ---------------- reply composer (keyboard aware)
        Container(
          decoration: BoxDecoration(color: c.surface, border: Border(top: BorderSide(color: c.border, width: 0.6))),
          padding: EdgeInsets.fromLTRB(Space.md, Space.sm, Space.xs, Space.sm + MediaQuery.paddingOf(context).bottom),
          child: Row(children: [
            Expanded(
              child: TextField(
                controller: _replyCtrl,
                minLines: 1,
                maxLines: 4,
                maxLength: 3000,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(hintText: l.postWriteReply, counterText: '', isDense: true),
              ),
            ),
            const SizedBox(width: Space.xs),
            IconButton.filled(
              tooltip: l.postReplySend,
              onPressed: _sending ? null : _sendReply,
              icon: _sending ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.send_rounded),
            ),
          ]),
        ),
      ]),
    );
  }
}

class _LabeledBlock extends StatelessWidget {
  const _LabeledBlock({required this.label, required this.text});
  final String label;
  final String text;
  @override
  Widget build(BuildContext context) => Panel(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label.toUpperCase(), style: context.text.labelSmall?.copyWith(color: context.colors.textTertiary)),
          const SizedBox(height: Space.xxs),
          Text(text, style: context.text.bodyMedium),
        ]),
      );
}

class _ActionChip extends StatelessWidget {
  const _ActionChip({required this.icon, required this.label, required this.active, required this.onTap});
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: active ? c.brandSoft : c.surface,
      borderRadius: BorderRadius.circular(Radii.sm),
      child: InkWell(
        borderRadius: BorderRadius.circular(Radii.sm),
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: Space.xs),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            AnimatedSwitcher(duration: Motion.fast, child: Icon(icon, key: ValueKey(active), size: 18, color: active ? c.brand : c.textSecondary)),
            const SizedBox(width: 6),
            Text(label, style: context.text.labelMedium?.copyWith(color: active ? c.brand : c.textSecondary)),
          ]),
        ),
      ),
    );
  }
}

class _SimilarSection extends ConsumerWidget {
  const _SimilarSection({required this.postId});
  final String postId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final res = ref.watch(similarProvider(postId));
    return res.when(
      data: (s) {
        if (s.results.isEmpty) return const SizedBox.shrink();
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SectionHeader(l.postSimilar, padding: const EdgeInsets.only(top: Space.xl, bottom: Space.sm), action: l.postSimilarSeeAll, onAction: () => context.push('/community/posts/$postId/similar')),
          for (final r in s.results.take(3))
            Padding(padding: const EdgeInsets.only(bottom: Space.sm), child: SimilarResultCard(result: r, onTap: () => context.push('/community/posts/${r.post.id}'))),
          const SimilarDisclaimer(),
        ]);
      },
      loading: () => const Padding(padding: EdgeInsets.only(top: Space.xl), child: Skeleton(height: 90, radius: Radii.md)),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}
