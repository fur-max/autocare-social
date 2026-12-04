import 'package:material_ui/material_ui.dart';

import '../../core/localization/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/tokens.dart';

enum LegalKind { terms, privacy }

class LegalScreen extends StatelessWidget {
  const LegalScreen({super.key, required this.kind});
  final LegalKind kind;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final title = kind == LegalKind.terms ? l.termsTitle : l.privacyTitle;
    final body = kind == LegalKind.terms ? l.termsBody : l.privacyBody;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(Space.gutter, Space.xs, Space.gutter, Space.xxl),
          child: SelectableText(body, style: context.text.bodyLarge?.copyWith(color: context.colors.textPrimary, height: 1.6)),
        ),
      ),
    );
  }
}
