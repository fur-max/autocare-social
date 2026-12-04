import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../localization/l10n.dart';
import '../theme/app_colors.dart';
import '../theme/tokens.dart';
import 'buttons.dart';

void showSuccess(BuildContext context, String message) {
  HapticFeedback.mediumImpact();
  final c = context.colors;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Row(children: [
        Icon(Icons.check_circle_rounded, color: c.success, size: 20),
        const SizedBox(width: Space.sm),
        Expanded(child: Text(message)),
      ]),
    ));
}

void showError(BuildContext context, Object error) {
  HapticFeedback.heavyImpact();
  final c = context.colors;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Row(children: [
        Icon(Icons.error_rounded, color: c.danger, size: 20),
        const SizedBox(width: Space.sm),
        Expanded(child: Text(error is String ? error : describeError(context.l10n, error))),
      ]),
    ));
}

Future<T?> showAppSheet<T>(BuildContext context, {required WidgetBuilder builder, bool scrollable = true}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
      child: scrollable ? SingleChildScrollView(child: builder(ctx)) : builder(ctx),
    ),
  );
}

Future<bool> confirmDialog(BuildContext context, {required String title, required String body, required String confirm, bool destructive = false}) async {
  final l = context.l10n;
  final res = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actionsPadding: const EdgeInsets.fromLTRB(Space.md, 0, Space.md, Space.md),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.commonCancel)),
        AppButton(label: confirm, expand: false, style: destructive ? AppButtonStyle.danger : AppButtonStyle.primary, onPressed: () => Navigator.pop(ctx, true)),
      ],
    ),
  );
  return res ?? false;
}

/// Sheet header with title and optional subtitle.
class SheetHeader extends StatelessWidget {
  const SheetHeader({super.key, required this.title, this.subtitle});
  final String title;
  final String? subtitle;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(Space.gutter, 0, Space.gutter, Space.md),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: context.text.headlineSmall),
          if (subtitle != null) ...[
            const SizedBox(height: Space.xxs),
            Text(subtitle!, style: context.text.bodyMedium?.copyWith(color: context.colors.textSecondary)),
          ],
        ]),
      );
}
