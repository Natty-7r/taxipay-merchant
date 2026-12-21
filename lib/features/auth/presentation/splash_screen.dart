import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/common.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/brand_shell.dart';

/// Shown while the saved session is checked: the brand on deep navy with a gold progress line.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.royal, AppTheme.ink, AppTheme.deepNavy],
          stops: [0, 0.5, 1],
        ),
      ),
      child: Stack(
        children: [
          const Positioned.fill(child: CustomPaint(painter: RoutePainter())),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const BrandMark(large: true),
                const SizedBox(height: 14),
                Text(
                  context.l10n.splashTagline,
                  style: const TextStyle(
                    color: AppTheme.darkMuted,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 40),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: SizedBox(
                    width: 120,
                    child: LinearProgressIndicator(
                      minHeight: 4,
                      color: AppTheme.accent,
                      backgroundColor: Colors.white.withValues(alpha: 0.12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
