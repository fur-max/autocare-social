import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/localization/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/labels.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/feedback.dart';
import '../../core/widgets/motion.dart';
import '../../core/widgets/states.dart';
import '../garage/data/garage_repository.dart';
import 'data/community_models.dart';
import 'data/community_repository.dart';
import 'post_card.dart';

class CommunityScreen extends ConsumerStatefulWidget {
  const CommunityScreen({super.key, this.initialScope = 'my_vehicle', this.standalone = false});
  final String initialScope;
  /// Saved/mine lists opened from the profile: no scope tabs.
  final bool standalone;
  @override
  ConsumerState<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends ConsumerState<CommunityScreen> {
  late FeedQuery _query = FeedQuery(scope: widget.initialScope);
  final List<Post> _items = [];
  String? _cursor;
  bool _loading = true;
  bool _loadingMore = false;
  bool _fromCache = false;
  Object? _error;
  String? _emptyReason;
  Timer? _debounce;
  final _scroll = ScrollController();
  final _search = TextEditingController();
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _load(reset: true);
    _scroll.addListener(() {
      if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 500) _load();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scroll.dispose();
    _search.dispose();
    super.dispose();
  }

  Future<void> _load({bool reset = false}) async {
    if (!reset && (_loadingMore || _cursor == null)) return;
    final id = ++_requestId;
    setState(() {
      if (reset) {
        _loading = _items.isEmpty;
        _error = null;
      } else {
        _loadingMore = true;
      }
    });
    try {
      final page = await ref.read(communityRepositoryProvider).feed(_query, cursor: reset ? null : _cursor);
      if (id != _requestId && reset) return; // a newer query replaced this one
      setState(() {
        if (reset) _items.clear();
        _items.addAll(page.items);
        _cursor = page.nextCursor;
        _fromCache = page.fromCache;
        _emptyReason = null;
      });
      if (page.items.isEmpty && _query.scope == 'my_vehicle') {
        final g = await ref.read(garageProvider.future);
        if (mounted && g.vehicles.isEmpty) setState(() => _emptyReason = 'no_vehicle');
      }
    } catch (e) {
      if (reset) {
        setState(() => _error = e);
      } else if (mounted) {
        showError(context, e);
      }
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
          _loadingMore = false;
        });
      }
    }
  }

  void _setQuery(FeedQuery q) {
    _query = q;
    _scroll.hasClients ? _scroll.jumpTo(0) : null;
    setState(() => _loading = true);
    _items.clear();
    _load(reset: true);
  }

  void _onSearch(String s) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () => _setQuery(_query.copyWith(q: s.trim())));
  }

  Future<void> _openFilters() async {
    final res = await showAppSheet<FeedQuery>(context, builder: (_) => _FiltersSheet(query: _query));
    if (res != null) _setQuery(res);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final scopes = [('my_vehicle', l.communityForMyCar), ('all', l.communityAll), ('saved', l.communitySaved)];
    final statuses = [(null, l.communityAll), ('open', l.communityOpen), ('solved', l.communitySolved)];
    final title = switch (widget.initialScope) { 'saved' when widget.standalone => l.profileSavedPosts, 'mine' when widget.standalone => l.profileMyPosts, _ => l.communityTitle };

    return Scaffold(
      appBar: AppBar(
        title: Text(title, style: widget.standalone ? null : context.text.headlineSmall),
        actions: [
          if (!widget.standalone) IconAction(icon: Icons.tune_rounded, tooltip: l.communityFilters, badge: _query.activeFilterCount, onPressed: _openFilters),
          const SizedBox(width: Space.xs),
        ],
      ),
      floatingActionButton: widget.standalone
          ? null
          : FloatingActionButton.extended(
              heroTag: 'compose',
              backgroundColor: c.brand,
              foregroundColor: c.onBrand,
              onPressed: () async {
                await context.push('/compose');
                if (mounted) unawaited(_load(reset: true));
              },
              icon: const Icon(Icons.edit_rounded),
              label: Text(l.communityNewPost),
            ),
      body: Column(children: [
        if (!widget.standalone) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.gutter, 0, Space.gutter, Space.sm),
            child: TextField(
              controller: _search,
              onChanged: _onSearch,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: l.communitySearchHint,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _search.clear();
                          _setQuery(_query.copyWith(q: ''));
                        },
                      ),
              ),
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: Space.gutter), children: [
              for (final (key, label) in scopes)
                Padding(
                  padding: const EdgeInsets.only(right: Space.xs),
                  child: ChoiceChip(label: Text(label), selected: _query.scope == key, onSelected: (_) => _setQuery(_query.copyWith(scope: key))),
                ),
              Container(width: 1, margin: const EdgeInsets.symmetric(horizontal: Space.xs, vertical: 8), color: c.border),
              for (final (key, label) in statuses)
                Padding(
                  padding: const EdgeInsets.only(right: Space.xs),
                  child: ChoiceChip(label: Text(label), selected: _query.status == key, onSelected: (_) => _setQuery(key == null ? _query.copyWith(clearStatus: true) : _query.copyWith(status: key))),
                ),
            ]),
          ),
          const SizedBox(height: Space.xs),
        ],
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => _load(reset: true),
            child: Builder(builder: (_) {
              if (_loading && _items.isEmpty) return const SkeletonList(itemHeight: 140);
              if (_error != null) return ListView(children: [ErrorState(error: _error!, onRetry: () => _load(reset: true))]);
              if (_items.isEmpty) {
                return ListView(children: [
                  EmptyState(
                    icon: Icons.forum_outlined,
                    title: _emptyReason == 'no_vehicle' ? l.garageEmpty : l.communityEmpty,
                    body: _emptyReason == 'no_vehicle' ? l.communityNoActiveVehicle : l.communityEmptyBody,
                    action: _emptyReason == 'no_vehicle' ? l.garageAdd : (widget.standalone ? null : l.communityNewPost),
                    onAction: () => _emptyReason == 'no_vehicle' ? context.push('/vehicles/new') : context.push('/compose'),
                  ),
                ]);
              }
              return ListView.builder(
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(Space.gutter, Space.xs, Space.gutter, 96),
                itemCount: _items.length + 2,
                itemBuilder: (_, i) {
                  if (i == 0) {
                    return Column(children: [
                      if (_fromCache) const OfflineBanner(),
                      if (!widget.standalone)
                        Padding(
                          padding: const EdgeInsets.only(bottom: Space.sm),
                          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Icon(Icons.health_and_safety_outlined, size: 16, color: c.textTertiary),
                            const SizedBox(width: 6),
                            Expanded(child: Text(l.communityDisclaimer, style: context.text.bodySmall?.copyWith(color: c.textTertiary))),
                          ]),
                        ),
                    ]);
                  }
                  if (i == _items.length + 1) {
                    return _loadingMore ? const Padding(padding: EdgeInsets.all(Space.lg), child: Center(child: CircularProgressIndicator())) : const SizedBox.shrink();
                  }
                  final p = _items[i - 1];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: Space.sm),
                    child: EntranceFade(
                      index: (i - 1) % 8,
                      child: PostCard(post: p, onTap: () async {
                        await context.push('/community/posts/${p.id}');
                        if (mounted && widget.standalone) unawaited(_load(reset: true));
                      }),
                    ),
                  );
                },
              );
            }),
          ),
        ),
      ]),
    );
  }
}

class _FiltersSheet extends ConsumerStatefulWidget {
  const _FiltersSheet({required this.query});
  final FeedQuery query;
  @override
  ConsumerState<_FiltersSheet> createState() => _FiltersSheetState();
}

class _FiltersSheetState extends ConsumerState<_FiltersSheet> {
  late String? _type = widget.query.type;
  late String? _category = widget.query.category;
  late String? _tag = widget.query.tag;
  late final _make = TextEditingController(text: widget.query.make ?? '');
  late String _sort = widget.query.sort;

  @override
  void dispose() {
    _make.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = context.lang;
    final vocab = ref.watch(vocabularyProvider).valueOrNull;
    Widget chips<T>(List<(T?, String)> opts, T? value, ValueChanged<T?> set) => Wrap(spacing: Space.xs, runSpacing: Space.xs, children: [
          for (final (k, label) in opts) ChoiceChip(label: Text(label), selected: value == k, onSelected: (_) => setState(() => set(k))),
        ]);
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.lg),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SheetHeader(title: l.communityFilters),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.gutter),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            chips<String>([('recent', l.communityRecent), ('activity', l.communityActivity), ('helpful', l.communityHelpful)], _sort, (v) => _sort = v ?? 'recent'),
            const SizedBox(height: Space.lg),
            Text(l.communityFilterType, style: context.text.labelLarge),
            const SizedBox(height: Space.xs),
            chips<String>([(null, l.commonAll), for (final t in postTypes) (t, postTypeLabel(l, t))], _type, (v) => _type = v),
            const SizedBox(height: Space.lg),
            Text(l.communityFilterMake, style: context.text.labelLarge),
            const SizedBox(height: Space.xs),
            TextField(controller: _make, decoration: const InputDecoration(hintText: 'Volkswagen, Renault…', prefixIcon: Icon(Icons.directions_car_outlined))),
            if (vocab != null) ...[
              const SizedBox(height: Space.lg),
              Text(l.communityFilterCategory, style: context.text.labelLarge),
              const SizedBox(height: Space.xs),
              chips<String>([(null, l.commonAll), for (final c in vocab.categories) (c.id, c.label.of(lang))], _category, (v) {
                _category = v;
                _tag = null;
              }),
              const SizedBox(height: Space.lg),
              Text(l.communityFilterTag, style: context.text.labelLarge),
              const SizedBox(height: Space.xs),
              chips<String>([(null, l.commonAll), for (final t in vocab.tags.where((t) => _category == null || t.category == _category)) (t.id, t.label.of(lang))], _tag, (v) => _tag = v),
            ],
            const SizedBox(height: Space.xl),
            Row(children: [
              Expanded(child: AppButton(label: l.commonClear, style: AppButtonStyle.secondary, onPressed: () => Navigator.pop(context, widget.query.copyWith(clearFilters: true, sort: 'recent')))),
              const SizedBox(width: Space.sm),
              Expanded(
                child: AppButton(
                  label: l.commonApply,
                  onPressed: () => Navigator.pop(
                    context,
                    FeedQuery(
                      scope: widget.query.scope,
                      status: widget.query.status,
                      q: widget.query.q,
                      type: _type,
                      category: _category,
                      tag: _tag,
                      make: _make.text.trim().isEmpty ? null : _make.text.trim(),
                      sort: _sort,
                    ),
                  ),
                ),
              ),
            ]),
          ]),
        ),
      ]),
    );
  }
}
