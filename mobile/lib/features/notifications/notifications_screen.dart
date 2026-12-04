import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/localization/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/feedback.dart';
import '../../core/widgets/states.dart';
import 'data/notification_models.dart';
import 'data/notifications_repository.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});
  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  final List<AppNotification> _items = [];
  String? _cursor;
  bool _loading = true;
  bool _loadingMore = false;
  bool _fromCache = false;
  Object? _error;
  final _scroll = ScrollController();

  NotificationsRepository get _repo => ref.read(notificationsRepositoryProvider);

  @override
  void initState() {
    super.initState();
    _load(reset: true);
    _scroll.addListener(() {
      if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 300) _load();
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load({bool reset = false}) async {
    if (!reset && (_loadingMore || _cursor == null)) return;
    setState(() => reset ? (_error = null) : _loadingMore = true);
    try {
      final page = await _repo.list(cursor: reset ? null : _cursor);
      setState(() {
        if (reset) _items.clear();
        _items.addAll(page.items);
        _cursor = page.nextCursor;
        _fromCache = page.fromCache;
      });
    } catch (e) {
      if (reset) setState(() => _error = e);
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
          _loadingMore = false;
        });
      }
    }
  }

  Future<void> _open(int i) async {
    final n = _items[i];
    if (!n.read) {
      setState(() => _items[i] = n.markRead());
      unawaited(_repo.markRead(n.id).then((_) => ref.invalidate(unreadCountProvider)).catchError((_) {}));
    }
    if (n.link != null && n.link!.startsWith('/')) unawaited(context.push(n.link!));
  }

  Future<void> _markAll() async {
    try {
      await _repo.markAllRead();
      setState(() {
        for (var i = 0; i < _items.length; i++) {
          _items[i] = _items[i].markRead();
        }
      });
      ref.invalidate(unreadCountProvider);
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  Future<void> _delete(int i) async {
    final n = _items.removeAt(i);
    setState(() {});
    try {
      await _repo.delete(n.id);
      ref.invalidate(unreadCountProvider);
    } catch (e) {
      setState(() => _items.insert(i, n));
      if (mounted) showError(context, e);
    }
  }

  String _text(AppLocalizations l, AppNotification n) {
    final p = n.params;
    final lang = context.lang;
    String s(String k) => '${p[k] ?? ''}';
    final category = lang == 'en' ? s('categoryEn') : s('categoryTr');
    return switch (n.type) {
      'maintenance_upcoming' => l.notifMaintenanceUpcoming(s('vehicle'), category),
      'maintenance_due' => l.notifMaintenanceDue(s('vehicle'), category),
      'maintenance_overdue' => l.notifMaintenanceOverdue(s('vehicle'), category),
      'mileage_reminder' => l.notifMileage(s('vehicle'), s('days')),
      'post_reply' => l.notifReply(s('username'), s('postTitle')),
      'saved_post_solved' => l.notifSavedSolved(s('postTitle')),
      _ => lang == 'en' ? (p['messageEn']?.toString() ?? l.notifSecurity) : (p['messageTr']?.toString() ?? l.notifSecurity),
    };
  }

  (IconData, Color) _icon(AppColors c, String type) => switch (type) {
        'maintenance_upcoming' => (Icons.event_note_rounded, c.warning),
        'maintenance_due' || 'maintenance_overdue' => (Icons.warning_amber_rounded, c.danger),
        'mileage_reminder' => (Icons.speed_rounded, c.brand),
        'post_reply' => (Icons.chat_bubble_rounded, c.brand),
        'saved_post_solved' => (Icons.task_alt_rounded, c.success),
        _ => (Icons.shield_outlined, c.textSecondary),
      };

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final lang = context.lang;
    final hasUnread = _items.any((n) => !n.read);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.notificationsTitle, style: context.text.headlineSmall),
        actions: [if (hasUnread) TextButton(onPressed: _markAll, child: Text(l.notificationsMarkAll)), const SizedBox(width: Space.xs)],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(unreadCountProvider);
          await _load(reset: true);
        },
        child: Builder(builder: (_) {
          if (_loading) return const SkeletonList(count: 6, itemHeight: 64);
          if (_error != null) return ListView(children: [ErrorState(error: _error!, onRetry: () => _load(reset: true))]);
          if (_items.isEmpty) return ListView(children: [EmptyState(icon: Icons.notifications_none_rounded, title: l.notificationsEmpty, body: l.notificationsEmptyBody)]);
          final today = DateTime.now();
          bool isToday(DateTime d) => d.year == today.year && d.month == today.month && d.day == today.day;
          final rows = <Widget>[if (_fromCache) const OfflineBanner()];
          bool? lastToday;
          for (var i = 0; i < _items.length; i++) {
            final n = _items[i];
            final t = isToday(n.createdAt);
            if (t != lastToday) {
              lastToday = t;
              rows.add(Padding(padding: const EdgeInsets.fromLTRB(Space.gutter, Space.md, Space.gutter, Space.xs), child: Text(t ? l.notifToday : l.notifEarlier, style: context.text.labelLarge?.copyWith(color: c.textSecondary))));
            }
            final (icon, color) = _icon(c, n.type);
            rows.add(Dismissible(
              key: ValueKey(n.id),
              direction: DismissDirection.endToStart,
              onDismissed: (_) => _delete(i),
              background: Container(alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: Space.xl), color: c.dangerSoft, child: Icon(Icons.delete_outline_rounded, color: c.danger)),
              child: InkWell(
                onTap: () => _open(i),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Space.gutter, vertical: Space.sm),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Container(width: 40, height: 40, decoration: BoxDecoration(color: color.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(Radii.sm)), child: Icon(icon, color: color, size: 20)),
                    const SizedBox(width: Space.sm),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(_text(l, n), style: context.text.bodyMedium?.copyWith(fontWeight: n.read ? FontWeight.w500 : FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text(relativeTime(l, n.createdAt, lang), style: context.text.bodySmall?.copyWith(color: c.textTertiary)),
                      ]),
                    ),
                    if (!n.read) Container(margin: const EdgeInsets.only(top: 6, left: Space.xs), width: 8, height: 8, decoration: BoxDecoration(color: c.brand, shape: BoxShape.circle)),
                  ]),
                ),
              ),
            ));
          }
          if (_loadingMore) rows.add(const Padding(padding: EdgeInsets.all(Space.lg), child: Center(child: CircularProgressIndicator())));
          return ListView(controller: _scroll, padding: const EdgeInsets.only(bottom: Space.xxl), children: rows);
        }),
      ),
    );
  }
}
