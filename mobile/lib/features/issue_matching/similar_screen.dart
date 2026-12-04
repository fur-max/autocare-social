import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/localization/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/motion.dart';
import '../../core/widgets/states.dart';
import '../community/data/community_models.dart';
import '../community/data/community_repository.dart';
import 'similar_widgets.dart';

/// Full list of similar problems with score components for each match.
class SimilarScreen extends ConsumerWidget {
  const SimilarScreen({super.key, required this.postId});
  final String postId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final res = ref.watch(similarProvider(postId));
    return Scaffold(
      appBar: AppBar(title: Text(l.similarTitle)),
      body: AsyncBody<SimilarResponse>(
        value: res,
        onRetry: () => ref.invalidate(similarProvider(postId)),
        data: (s) {
          if (s.results.isEmpty) return EmptyState(icon: Icons.manage_search_rounded, title: l.similarEmpty, body: l.similarEmptyBody);
          return ListView(padding: const EdgeInsets.fromLTRB(Space.gutter, Space.xs, Space.gutter, Space.xxxl), children: [
            const SimilarDisclaimer(),
            if (s.scopesSearched.length > 1) ...[
              const SizedBox(height: Space.xs),
              Text(l.similarExpanded, style: context.text.bodySmall?.copyWith(color: context.colors.warning)),
            ],
            const SizedBox(height: Space.md),
            for (final (i, r) in s.results.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: Space.sm),
                child: EntranceFade(index: i, child: SimilarResultCard(result: r, showComponents: true, onTap: () => context.push('/community/posts/${r.post.id}'))),
              ),
          ]);
        },
      ),
    );
  }
}
