import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/localization/l10n.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/tokens.dart';
import '../features/notifications/data/notifications_repository.dart';

/// Root scaffold with the custom bottom navigation. Each tab keeps its own navigation stack
/// (StatefulShellRoute), so switching tabs never loses where the user was.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final unread = ref.watch(unreadCountProvider).valueOrNull ?? 0;
    final items = [
      (Icons.space_dashboard_outlined, Icons.space_dashboard_rounded, l.navHome),
      (Icons.garage_outlined, Icons.garage_rounded, l.navGarage),
      (Icons.forum_outlined, Icons.forum_rounded, l.navCommunity),
      (Icons.notifications_none_rounded, Icons.notifications_rounded, l.navNotifications),
      (Icons.person_outline_rounded, Icons.person_rounded, l.navProfile),
    ];
    return Scaffold(
      body: shell,
      bottomNavigationBar: _BottomBar(
        index: shell.currentIndex,
        items: items,
        badges: {3: unread},
        onTap: (i) {
          HapticFeedback.selectionClick();
          if (i == 3) ref.invalidate(unreadCountProvider);
          shell.goBranch(i, initialLocation: i == shell.currentIndex);
        },
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.index, required this.items, required this.onTap, required this.badges});
  final int index;
  final List<(IconData, IconData, String)> items;
  final ValueChanged<int> onTap;
  final Map<int, int> badges;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(color: c.surface, border: Border(top: BorderSide(color: c.border, width: 0.6))),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 66,
          child: Row(children: [
            for (var i = 0; i < items.length; i++)
              Expanded(
                child: _BarItem(
                  icon: items[i].$1,
                  activeIcon: items[i].$2,
                  label: items[i].$3,
                  selected: i == index,
                  badge: badges[i] ?? 0,
                  onTap: () => onTap(i),
                ),
              ),
          ]),
        ),
      ),
    );
  }
}

class _BarItem extends StatelessWidget {
  const _BarItem({required this.icon, required this.activeIcon, required this.label, required this.selected, required this.onTap, required this.badge});
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int badge;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = selected ? c.brand : c.textTertiary;
    return Semantics(
      selected: selected,
      button: true,
      label: badge > 0 ? '$label, $badge' : label,
      child: InkResponse(
        onTap: onTap,
        radius: 40,
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          AnimatedContainer(
            duration: Motion.medium,
            curve: Motion.emphasized,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
            decoration: BoxDecoration(color: selected ? c.brandSoft : Colors.transparent, borderRadius: BorderRadius.circular(Radii.md)),
            child: Badge(
              isLabelVisible: badge > 0,
              label: Text(badge > 9 ? '9+' : '$badge'),
              backgroundColor: c.danger,
              child: AnimatedSwitcher(
                duration: Motion.fast,
                child: Icon(selected ? activeIcon : icon, key: ValueKey(selected), color: color, size: 24),
              ),
            ),
          ),
          const SizedBox(height: 3),
          AnimatedDefaultTextStyle(
            duration: Motion.fast,
            style: context.text.labelSmall!.copyWith(color: color, letterSpacing: 0.1, fontWeight: selected ? FontWeight.w800 : FontWeight.w600),
            child: Text(label, maxLines: 1, overflow: TextOverflow.fade, softWrap: false),
          ),
        ]),
      ),
    );
  }
}
