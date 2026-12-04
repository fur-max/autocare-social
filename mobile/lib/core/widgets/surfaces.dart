import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/tokens.dart';
import '../utils/labels.dart';
import 'brand.dart';
import 'motion.dart';

/// Flat surface panel. Separation comes from tone, not drop shadows.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.padding = const EdgeInsets.all(Space.md), this.onTap, this.color, this.radius = Radii.md, this.border = false});
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  final double radius;
  final bool border;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final box = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? c.surface,
        borderRadius: BorderRadius.circular(radius),
        border: border ? Border.all(color: c.border) : null,
      ),
      child: child,
    );
    return onTap == null ? box : Pressable(onTap: onTap, scale: 0.985, child: box);
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.action, this.onAction, this.padding = const EdgeInsets.fromLTRB(Space.gutter, Space.xl, Space.xs, Space.sm)});
  final String title;
  final String? action;
  final VoidCallback? onAction;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Padding(
        padding: padding,
        child: Row(children: [
          Expanded(child: Text(title, style: context.text.titleMedium)),
          if (action != null) TextButton(onPressed: onAction, child: Text(action!)),
        ]),
      );
}

/// Small rounded label (status, tags, badges).
class Pill extends StatelessWidget {
  const Pill(this.label, {super.key, required this.fg, required this.bg, this.icon, this.dense = false});
  final String label;
  final Color fg;
  final Color bg;
  final IconData? icon;
  final bool dense;

  @override
  Widget build(BuildContext context) => Container(
        padding: EdgeInsets.symmetric(horizontal: dense ? 8 : 10, vertical: dense ? 3 : 5),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(Radii.sm)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[Icon(icon, size: dense ? 12 : 14, color: fg), const SizedBox(width: 4)],
          Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: (dense ? context.text.labelSmall : context.text.labelMedium)?.copyWith(color: fg))),
        ]),
      );
}

/// Vehicle photo, or the tinted illustration when there is none. Wrapped in a Hero.
class VehicleVisual extends StatelessWidget {
  const VehicleVisual({super.key, required this.vehicleId, required this.photoUrl, required this.color, this.height = 160, this.radius = Radii.md, this.bodyStyle = 'hatchback'});
  final String vehicleId;
  final String? photoUrl;
  final String? color;
  final double height;
  final double radius;
  final String bodyStyle;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fallback = Padding(padding: const EdgeInsets.symmetric(horizontal: Space.md), child: CarIllustration(tint: vehicleTint(color), bodyStyle: bodyStyle));
    return Hero(
      tag: 'vehicle-$vehicleId',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: photoUrl == null
              ? DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [c.surfaceRaised, c.surface]),
                  ),
                  child: Center(child: fallback),
                )
              : CachedNetworkImage(
                  imageUrl: photoUrl!,
                  fit: BoxFit.cover,
                  memCacheHeight: (height * MediaQuery.devicePixelRatioOf(context)).round(),
                  fadeInDuration: Motion.medium,
                  placeholder: (_, __) => ColoredBox(color: c.surfaceRaised),
                  errorWidget: (_, __, ___) => Center(child: fallback),
                ),
        ),
      ),
    );
  }
}

class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, required this.name, this.photoUrl, this.size = 40});
  final String name;
  final String? photoUrl;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final initials = name.trim().isEmpty ? '?' : name.trim().split(RegExp(r'\s+')).take(2).map((p) => p.characters.first.toUpperCase()).join();
    return ClipOval(
      child: SizedBox.square(
        dimension: size,
        child: photoUrl != null
            ? CachedNetworkImage(imageUrl: photoUrl!, fit: BoxFit.cover, memCacheWidth: (size * 3).round(), errorWidget: (_, __, ___) => _initials(c, initials))
            : _initials(c, initials),
      ),
    );
  }

  Widget _initials(AppColors c, String initials) => ColoredBox(
        color: c.brandSoft,
        child: Center(child: Text(initials, style: TextStyle(color: c.brand, fontWeight: FontWeight.w800, fontSize: size * 0.36))),
      );
}

class MetricTile extends StatelessWidget {
  const MetricTile({super.key, required this.label, required this.value, this.icon});
  final String label;
  final String value;
  final IconData? icon;
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(children: [
      if (icon != null) ...[Icon(icon, size: 18, color: c.textTertiary), const SizedBox(width: Space.sm)],
      Expanded(child: Text(label, style: context.text.bodyMedium?.copyWith(color: c.textSecondary))),
      Flexible(child: Text(value, textAlign: TextAlign.end, style: context.text.titleSmall)),
    ]);
  }
}

class DemoBadge extends StatelessWidget {
  const DemoBadge({super.key, required this.label});
  final String label;
  @override
  Widget build(BuildContext context) => Pill(label, fg: context.colors.textSecondary, bg: context.colors.neutralSoft, icon: Icons.science_outlined, dense: true);
}
