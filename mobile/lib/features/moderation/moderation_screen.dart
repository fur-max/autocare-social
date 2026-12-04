import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/localization/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/feedback.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/surfaces.dart';
import 'data/moderation_models.dart';
import 'data/moderation_repository.dart';

/// Basic moderation tools. Authorisation is enforced by the API; this screen is only a client.
class ModerationScreen extends ConsumerStatefulWidget {
  const ModerationScreen({super.key});
  @override
  ConsumerState<ModerationScreen> createState() => _ModerationScreenState();
}

class _ModerationScreenState extends ConsumerState<ModerationScreen> {
  String _status = 'open';

  Future<void> _act(ModerationReport r, String action) async {
    final l = context.l10n;
    final ctrl = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.moderationReason),
        content: TextField(controller: ctrl, autofocus: true, maxLength: 500, decoration: InputDecoration(labelText: l.moderationReason)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.commonCancel)),
          TextButton(onPressed: () => Navigator.pop(ctx, ctrl.text.trim()), child: Text(l.commonConfirm)),
        ],
      ),
    );
    ctrl.dispose();
    if (reason == null || reason.length < 3) return;
    final repo = ref.read(moderationRepositoryProvider);
    try {
      switch (action) {
        case 'remove':
          await repo.act(r.targetType == 'reply' ? 'remove_reply' : 'remove_post', r.targetId, reason, reportId: r.id);
        case 'restrict':
          if (r.post != null) await repo.act('restrict_user', r.post!.author.uid, reason, reportId: r.id, durationDays: 7);
        case 'dismiss':
          await repo.act('dismiss_report', r.id, reason);
      }
      ref
        ..invalidate(reportsProvider(_status))
        ..invalidate(adminStatsProvider)
        ..invalidate(moderationLogProvider);
      if (mounted) showSuccess(context, l.moderationDone);
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final lang = context.lang;
    final reports = ref.watch(reportsProvider(_status));
    final stats = ref.watch(adminStatsProvider);
    final log = ref.watch(moderationLogProvider);
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.moderationTitle),
          bottom: TabBar(tabs: [Tab(text: l.moderationReports), Tab(text: l.moderationStats), Tab(text: l.moderationLog)], indicatorColor: c.brand, labelColor: c.textPrimary, unselectedLabelColor: c.textTertiary),
        ),
        body: TabBarView(children: [
          Column(children: [
            Padding(
              padding: const EdgeInsets.all(Space.gutter),
              child: SegmentedButton<String>(
                showSelectedIcon: false,
                segments: [ButtonSegment(value: 'open', label: Text(l.moderationOpen)), ButtonSegment(value: 'resolved', label: Text(l.moderationResolved)), ButtonSegment(value: 'dismissed', label: Text(l.moderationDismissed))],
                selected: {_status},
                onSelectionChanged: (s) => setState(() => _status = s.first),
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => ref.refresh(reportsProvider(_status).future),
                child: AsyncBody<List<ModerationReport>>(
                  value: reports,
                  onRetry: () => ref.invalidate(reportsProvider(_status)),
                  data: (items) {
                    if (items.isEmpty) return ListView(children: [EmptyState(icon: Icons.verified_user_outlined, title: l.moderationEmpty)]);
                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(Space.gutter, 0, Space.gutter, Space.xxl),
                      itemCount: items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: Space.sm),
                      itemBuilder: (_, i) {
                        final r = items[i];
                        return Panel(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Row(children: [
                              Pill(r.reason, fg: c.danger, bg: c.dangerSoft, dense: true),
                              const SizedBox(width: Space.xs),
                              Pill(r.targetType, fg: c.textSecondary, bg: c.neutralSoft, dense: true),
                              const Spacer(),
                              Text(relativeTime(l, r.createdAt, lang), style: context.text.bodySmall?.copyWith(color: c.textTertiary)),
                            ]),
                            if (r.details != null) ...[const SizedBox(height: Space.xs), Text(r.details!, style: context.text.bodySmall)],
                            const SizedBox(height: Space.sm),
                            if (r.post != null)
                              InkWell(
                                onTap: () => context.push('/community/posts/${r.post!.id}'),
                                child: Text(r.post!.title, style: context.text.titleSmall),
                              ),
                            if (r.replyBody != null) ...[
                              const SizedBox(height: Space.xs),
                              Text('${l.moderationReportedReply}: ${r.replyBody}', maxLines: 3, overflow: TextOverflow.ellipsis, style: context.text.bodySmall?.copyWith(color: c.textSecondary)),
                            ],
                            if (_status == 'open') ...[
                              const SizedBox(height: Space.sm),
                              Wrap(spacing: Space.xs, runSpacing: Space.xs, children: [
                                AppButton(label: r.targetType == 'reply' ? l.moderationRemoveReply : l.moderationRemovePost, expand: false, style: AppButtonStyle.danger, onPressed: () => _act(r, 'remove')),
                                AppButton(label: l.moderationRestrictUser, expand: false, style: AppButtonStyle.secondary, onPressed: () => _act(r, 'restrict')),
                                AppButton(label: l.moderationDismiss, expand: false, style: AppButtonStyle.ghost, onPressed: () => _act(r, 'dismiss')),
                              ]),
                            ],
                          ]),
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ]),
          AsyncBody<AdminStats>(
            value: stats,
            onRetry: () => ref.invalidate(adminStatsProvider),
            data: (s) {
              final labels = {
                'users': l.moderationStatUsers,
                'vehicles': l.moderationStatVehicles,
                'posts': l.moderationStatPosts,
                'solvedPosts': l.moderationStatSolved,
                'maintenanceRecords': l.moderationStatRecords,
                'openReports': l.moderationStatReports,
                'restrictedUsers': l.moderationStatRestricted,
              };
              return GridView.count(
                padding: const EdgeInsets.all(Space.gutter),
                crossAxisCount: 2,
                mainAxisSpacing: Space.sm,
                crossAxisSpacing: Space.sm,
                childAspectRatio: 1.6,
                children: [
                  for (final e in labels.entries)
                    Panel(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                        Text('${s.values[e.key] ?? 0}', style: context.text.displaySmall),
                        Text(e.value, style: context.text.labelMedium?.copyWith(color: c.textSecondary)),
                      ]),
                    ),
                ],
              );
            },
          ),
          AsyncBody<List<ModerationLogEntry>>(
            value: log,
            onRetry: () => ref.invalidate(moderationLogProvider),
            data: (items) => items.isEmpty
                ? EmptyState(icon: Icons.history_rounded, title: l.stateEmptyTitle)
                : ListView.separated(
                    padding: const EdgeInsets.all(Space.gutter),
                    itemCount: items.length,
                    separatorBuilder: (_, __) => Divider(color: c.border),
                    itemBuilder: (_, i) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(items[i].action),
                      subtitle: Text('${items[i].reason} · ${relativeTime(l, items[i].createdAt, lang)}'),
                    ),
                  ),
          ),
        ]),
      ),
    );
  }
}
