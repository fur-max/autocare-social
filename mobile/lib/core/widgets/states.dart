import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../localization/l10n.dart';
import '../theme/app_colors.dart';
import '../theme/tokens.dart';
import 'buttons.dart';

/// Shimmer placeholder. Static under reduced motion.
class Skeleton extends StatefulWidget {
  const Skeleton({super.key, this.height = 16, this.width, this.radius = Radii.sm});
  final double height;
  final double? width;
  final double radius;

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1300))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final box = BoxDecoration(color: c.surfaceRaised, borderRadius: BorderRadius.circular(widget.radius));
    if (context.reduceMotion) return Container(height: widget.height, width: widget.width, decoration: box);
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) => Container(
        height: widget.height,
        width: widget.width,
        decoration: box.copyWith(
          gradient: LinearGradient(
            begin: Alignment(-1.5 + 3 * _c.value, 0),
            end: Alignment(-0.5 + 3 * _c.value, 0),
            colors: [c.surfaceRaised, c.border.withValues(alpha: 0.6), c.surfaceRaised],
          ),
        ),
      ),
    );
  }
}

class SkeletonList extends StatelessWidget {
  const SkeletonList({super.key, this.count = 5, this.itemHeight = 72});
  final int count;
  final double itemHeight;
  @override
  Widget build(BuildContext context) => ListView.separated(
        padding: const EdgeInsets.all(Space.gutter),
        physics: const NeverScrollableScrollPhysics(),
        itemCount: count,
        separatorBuilder: (_, __) => const SizedBox(height: Space.sm),
        itemBuilder: (_, __) => Skeleton(height: itemHeight, radius: Radii.md),
      );
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, this.body, this.action, this.onAction, this.compact = false});
  final IconData icon;
  final String title;
  final String? body;
  final String? action;
  final VoidCallback? onAction;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: Space.xxl, vertical: compact ? Space.lg : Space.xxxl),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(color: c.brandSoft, borderRadius: BorderRadius.circular(Radii.md)),
            child: Icon(icon, color: c.brand, size: 30),
          ),
          const SizedBox(height: Space.lg),
          Text(title, textAlign: TextAlign.center, style: context.text.titleLarge),
          if (body != null) ...[
            const SizedBox(height: Space.xs),
            Text(body!, textAlign: TextAlign.center, style: context.text.bodyMedium?.copyWith(color: c.textSecondary)),
          ],
          if (action != null && onAction != null) ...[
            const SizedBox(height: Space.xl),
            AppButton(label: action!, onPressed: onAction, expand: false),
          ],
        ]),
      ),
    );
  }
}

class ErrorState extends StatelessWidget {
  const ErrorState({super.key, required this.error, required this.onRetry, this.compact = false});
  final Object error;
  final VoidCallback onRetry;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final offline = isOfflineError(error);
    return EmptyState(
      icon: offline ? Icons.wifi_off_rounded : Icons.error_outline_rounded,
      title: offline ? l.errorNetwork : l.stateErrorTitle,
      body: offline ? null : describeError(l, error),
      action: l.commonRetry,
      onAction: onRetry,
      compact: compact,
    );
  }
}

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(Space.gutter, 0, Space.gutter, Space.sm),
      padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.sm),
      decoration: BoxDecoration(color: c.warningSoft, borderRadius: BorderRadius.circular(Radii.sm)),
      child: Row(children: [
        Icon(Icons.cloud_off_rounded, size: 18, color: c.warning),
        const SizedBox(width: Space.xs),
        Expanded(child: Text(context.l10n.commonOfflineBanner, style: context.text.bodySmall?.copyWith(color: c.textPrimary))),
      ]),
    );
  }
}

/// Standard rendering of an [AsyncValue]: skeleton while loading (keeps previous data on
/// refresh), friendly error with retry, and data.
class AsyncBody<T> extends StatelessWidget {
  const AsyncBody({super.key, required this.value, required this.data, required this.onRetry, this.loading});
  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final VoidCallback onRetry;
  final Widget? loading;

  @override
  Widget build(BuildContext context) {
    return value.when(
      skipLoadingOnRefresh: true,
      skipLoadingOnReload: true,
      data: data,
      loading: () => loading ?? const SkeletonList(),
      error: (e, _) => ErrorState(error: e, onRetry: onRetry),
    );
  }
}
