import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/localization/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/format.dart';
import '../../core/utils/labels.dart';
import '../../core/widgets/surfaces.dart';
import 'data/community_models.dart';
import 'data/community_repository.dart';

class PostStatusPill extends StatelessWidget {
  const PostStatusPill({super.key, required this.post});
  final Post post;
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = context.l10n;
    return post.isSolved
        ? Pill(l.postSolved, fg: c.success, bg: c.successSoft, icon: Icons.check_rounded, dense: true)
        : Pill(postTypeLabel(l, post.type), fg: c.textSecondary, bg: c.neutralSoft, dense: true);
  }
}

/// Structured post card: vehicle line, title, symptom tags and activity.
class PostCard extends ConsumerWidget {
  const PostCard({super.key, required this.post, required this.onTap, this.compact = false});
  final Post post;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = context.colors;
    final lang = context.lang;
    final vocab = ref.watch(vocabularyProvider).valueOrNull;
    return Panel(
      onTap: onTap,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(symptomCategoryIcon(post.symptomCategory), size: 16, color: c.textTertiary),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              [post.vehicle.label, if (post.mileage != null) l.postAtMileage(formatKm(post.mileage!, lang))].join(' · '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.labelMedium?.copyWith(color: c.textSecondary),
            ),
          ),
          PostStatusPill(post: post),
        ]),
        const SizedBox(height: Space.sm),
        Text(post.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: context.text.titleMedium),
        if (!compact) ...[
          const SizedBox(height: Space.xxs),
          Text(post.body, maxLines: 2, overflow: TextOverflow.ellipsis, style: context.text.bodyMedium?.copyWith(color: c.textSecondary)),
        ],
        if (post.tags.isNotEmpty && vocab != null) ...[
          const SizedBox(height: Space.sm),
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (final t in post.tags.take(compact ? 2 : 4)) Pill(vocab.tagLabel(t, lang), fg: c.brand, bg: c.brandSoft, dense: true),
          ]),
        ],
        const SizedBox(height: Space.sm),
        Row(children: [
          Text('@${post.author.username}', style: context.text.labelMedium?.copyWith(color: c.textTertiary)),
          Text(' · ${relativeTime(l, post.createdAt, lang)}', style: context.text.labelMedium?.copyWith(color: c.textTertiary, fontWeight: FontWeight.w500)),
          const Spacer(),
          if (post.isDemo) ...[DemoBadge(label: l.commonDemoBadge), const SizedBox(width: Space.xs)],
          Icon(Icons.thumb_up_alt_outlined, size: 15, color: c.textTertiary),
          const SizedBox(width: 3),
          Text('${post.helpful}', style: context.text.labelMedium?.copyWith(color: c.textTertiary)),
          const SizedBox(width: Space.sm),
          Icon(Icons.chat_bubble_outline_rounded, size: 15, color: c.textTertiary),
          const SizedBox(width: 3),
          Text('${post.replies}', style: context.text.labelMedium?.copyWith(color: c.textTertiary)),
        ]),
      ]),
    );
  }
}
