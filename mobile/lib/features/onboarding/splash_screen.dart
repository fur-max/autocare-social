import 'package:material_ui/material_ui.dart';

import '../../core/localization/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/brand.dart';

/// Shown while the stored session is restored. The router leaves it as soon as auth resolves,
/// so it never adds artificial waiting time.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      backgroundColor: c.background,
      body: Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: context.reduceMotion ? 1 : 0.85, end: 1),
          duration: Motion.slow,
          curve: Motion.emphasized,
          builder: (_, v, child) => Opacity(opacity: ((v - 0.85) / 0.15).clamp(0, 1), child: Transform.scale(scale: v, child: child)),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const AppLogo(size: 72),
            const SizedBox(height: Space.lg),
            Text(context.l10n.appName, style: context.text.headlineMedium),
            const SizedBox(height: Space.xs),
            Text(context.l10n.splashLoading, style: context.text.bodyMedium?.copyWith(color: c.textSecondary)),
          ]),
        ),
      ),
    );
  }
}
