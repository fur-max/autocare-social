import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/localization/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/progress_ring.dart';
import '../../core/widgets/surfaces.dart';
import '../community/data/community_models.dart';
import '../community/data/community_repository.dart';
import '../community/post_card.dart';

/// Human-readable reason chips built from the server's structured reason codes.
List<String> reasonTexts(AppLocalizations l, List<MatchReason> reasons, Vocabulary? vocab, String lang) {
  final out = <String>[];
  for (final r in reasons) {
    switch (r.code) {
      case 'same_make_model':
        out.add(l.similarReasonSameModel);
      case 'same_make':
        out.add(l.similarReasonSameMake);
      case 'mileage_close':
        out.add(l.similarReasonMileage(l.commonKm(formatKm(r.deltaKm ?? 0, lang))));
      case 'mileage_unknown':
        out.add(l.similarReasonMileageUnknown);
      case 'shared_symptoms':
        out.add(l.similarReasonSymptoms(r.tags.map((t) => vocab?.tagLabel(t, lang) ?? t).join(', ')));
      case 'shared_conditions':
        out.add(l.similarReasonConditions(r.conditions.map((t) => vocab?.conditionLabel(t, lang) ?? t).join(', ')));
      case 'similar_description':
        out.add(l.similarReasonText);
      case 'same_engine':
        out.add(l.similarReasonEngine);
      case 'similar_year':
        out.add(l.similarReasonYear);
    }
  }
  return out;
}

/// One sentence such as "Suggested because of same make and model, similar mileage and
/// shared symptoms: vibration." — the explainability requirement in prose form.
String reasonSentence(AppLocalizations l, List<MatchReason> reasons, Vocabulary? vocab, String lang) {
  final parts = reasonTexts(l, reasons.where((r) => r.code != 'mileage_unknown').toList(), vocab, lang).map((s) => s[0].toLowerCase() + s.substring(1)).toList();
  if (parts.isEmpty) return '';
  final joiner = lang == 'en' ? ' and ' : ' ve ';
  final text = parts.length == 1 ? parts.first : '${parts.sublist(0, parts.length - 1).join(', ')}$joiner${parts.last}';
  return l.similarSentence(text);
}

class SimilarResultCard extends ConsumerWidget {
  const SimilarResultCard({super.key, required this.result, required this.onTap, this.showComponents = false});
  final SimilarResult result;
  final VoidCallback onTap;
  final bool showComponents;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = context.colors;
    final lang = context.lang;
    final vocab = ref.watch(vocabularyProvider).valueOrNull;
    final pct = (result.score * 100).round();
    final color = pct >= 75 ? c.success : (pct >= 50 ? c.warning : c.textSecondary);
    final p = result.post;
    return Panel(
      onTap: onTap,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ProgressRing(value: result.score, color: color, size: 48, stroke: 4.5, child: Text('$pct', style: context.text.labelLarge?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]))),
          const SizedBox(width: Space.md),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p.vehicle.label, style: context.text.labelMedium?.copyWith(color: c.textSecondary)),
              const SizedBox(height: 2),
              Text(p.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: context.text.titleSmall),
            ]),
          ),
          const SizedBox(width: Space.xs),
          PostStatusPill(post: p),
        ]),
        const SizedBox(height: Space.sm),
        Text(reasonSentence(l, result.reasons, vocab, lang), style: context.text.bodySmall?.copyWith(color: c.textSecondary)),
        if (showComponents) ...[
          const SizedBox(height: Space.md),
          for (final (key, label) in [('make', l.similarCompMake), ('model', l.similarCompModel), ('mileage', l.similarCompMileage), ('symptom', l.similarCompSymptom)])
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(children: [
                SizedBox(width: 84, child: Text(label, style: context.text.labelMedium?.copyWith(color: c.textSecondary))),
                Expanded(child: IntervalBar(progress: result.components[key] ?? 0, color: c.brand, height: 5)),
                SizedBox(width: 40, child: Text('${((result.components[key] ?? 0) * 100).round()}', textAlign: TextAlign.end, style: context.text.labelMedium)),
              ]),
            ),
        ],
      ]),
    );
  }
}

class SimilarDisclaimer extends StatelessWidget {
  const SimilarDisclaimer({super.key});
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(Icons.info_outline_rounded, size: 16, color: c.textTertiary),
      const SizedBox(width: 6),
      Expanded(child: Text(context.l10n.similarDisclaimer, style: context.text.bodySmall?.copyWith(color: c.textTertiary))),
    ]);
  }
}
