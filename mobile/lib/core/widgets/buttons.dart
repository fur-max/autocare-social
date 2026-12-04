import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/tokens.dart';

enum AppButtonStyle { primary, secondary, ghost, danger }

/// Button with built-in loading state; disabled while busy so actions cannot double-submit.
class AppButton extends StatelessWidget {
  const AppButton({super.key, required this.label, required this.onPressed, this.icon, this.loading = false, this.style = AppButtonStyle.primary, this.expand = true});
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;
  final AppButtonStyle style;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final enabled = onPressed != null && !loading;
    final void Function()? tap = enabled
        ? () {
            HapticFeedback.lightImpact();
            onPressed!();
          }
        : null;
    final fg = switch (style) {
      AppButtonStyle.primary => c.onBrand,
      AppButtonStyle.danger => Colors.white,
      AppButtonStyle.ghost => c.brand,
      AppButtonStyle.secondary => c.textPrimary,
    };
    final child = AnimatedSwitcher(
      duration: Motion.fast,
      child: loading
          ? SizedBox(key: const ValueKey('l'), width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.4, color: fg))
          : Row(key: const ValueKey('c'), mainAxisSize: MainAxisSize.min, children: [
              if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: Space.xs)],
              Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
            ]),
    );
    final minSize = expand ? const Size.fromHeight(54) : const Size(0, 48);
    const padding = EdgeInsets.symmetric(horizontal: Space.xl);
    return switch (style) {
      AppButtonStyle.primary => FilledButton(onPressed: tap, style: FilledButton.styleFrom(minimumSize: minSize, padding: padding), child: child),
      AppButtonStyle.danger => FilledButton(onPressed: tap, style: FilledButton.styleFrom(backgroundColor: c.danger, minimumSize: minSize, padding: padding), child: child),
      AppButtonStyle.secondary => OutlinedButton(onPressed: tap, style: OutlinedButton.styleFrom(minimumSize: minSize, padding: padding), child: child),
      AppButtonStyle.ghost => TextButton(onPressed: tap, style: TextButton.styleFrom(minimumSize: expand ? const Size.fromHeight(48) : null, padding: padding), child: child),
    };
  }
}

/// Circular icon action used in app bars and cards.
class IconAction extends StatelessWidget {
  const IconAction({super.key, required this.icon, required this.onPressed, required this.tooltip, this.badge = 0, this.filled = false});
  final IconData icon;
  final VoidCallback? onPressed;
  final String tooltip;
  final int badge;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: filled ? c.surfaceRaised : Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox.square(
            dimension: 44,
            child: Stack(alignment: Alignment.center, children: [
              Icon(icon, size: 22, color: c.textPrimary),
              if (badge > 0)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                    decoration: BoxDecoration(color: c.danger, borderRadius: BorderRadius.circular(8)),
                    child: Text(badge > 9 ? '9+' : '$badge', textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800, height: 1.6)),
                  ),
                ),
            ]),
          ),
        ),
      ),
    );
  }
}
