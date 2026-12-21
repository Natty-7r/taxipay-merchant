import 'package:material_ui/material_ui.dart';

import '../theme/app_icons.dart';
import '../theme/app_theme.dart';

/// The branded frame of the first screens (sign in, sign up, setup, review): a deep-navy header
/// with the logo, a route line and a big headline, and the form on a rounded sheet below it.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    this.subtitle,
    this.eyebrow,
    this.step,
    this.onBack,
    this.actions = const [],
    required this.children,
  });

  /// The headline in the navy header. The last word is drawn in gold.
  final String title;
  final String? subtitle;

  /// A short line above the headline ("Welcome back").
  final String? eyebrow;

  /// Onboarding progress under the headline.
  final StepProgress? step;
  final VoidCallback? onBack;
  final List<Widget> actions;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: AppTheme.deepNavy,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _Header(this)),
          SliverFillRemaining(
            hasScrollBody: false,
            child: Container(
              decoration: BoxDecoration(
                color: scheme.surface,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
              ),
              padding: EdgeInsets.fromLTRB(20, 26, 20, 24 + MediaQuery.paddingOf(context).bottom),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.shell);

  final AuthScaffold shell;

  @override
  Widget build(BuildContext context) {
    final title = shell.title.trim();
    final cut = title.lastIndexOf(RegExp(r'\s'));
    final head = cut < 0 ? '' : title.substring(0, cut + 1);
    final last = title.substring(cut + 1);
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.royal, AppTheme.ink, AppTheme.deepNavy],
          stops: [0, 0.55, 1],
        ),
      ),
      child: Stack(
        children: [
          const Positioned.fill(child: CustomPaint(painter: RoutePainter())),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 34),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (shell.onBack != null) ...[
                        _GlassButton(icon: AppIcons.arrowBack, onPressed: shell.onBack!),
                        const SizedBox(width: 10),
                      ],
                      const BrandMark(),
                      const Spacer(),
                      ...shell.actions,
                    ],
                  ),
                  const SizedBox(height: 34),
                  if (shell.eyebrow != null) ...[
                    Text(
                      shell.eyebrow!.toUpperCase(),
                      style: const TextStyle(
                        color: AppTheme.accent,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.6,
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  Text.rich(
                    TextSpan(
                      children: [
                        if (head.isNotEmpty) TextSpan(text: head),
                        TextSpan(
                          text: last,
                          style: const TextStyle(color: AppTheme.accent),
                        ),
                      ],
                    ),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 36,
                      height: 1.05,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -1.2,
                    ),
                  ),
                  if (shell.subtitle != null) ...[
                    const SizedBox(height: 12),
                    Text(shell.subtitle!, style: const TextStyle(color: AppTheme.darkMuted, fontSize: 15, height: 1.4)),
                  ],
                  if (shell.step != null) ...[const SizedBox(height: 22), shell.step!],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Logo tile and "Taxi Pay" wordmark for dark headers.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.large = false});

  final bool large;

  @override
  Widget build(BuildContext context) {
    final size = large ? 84.0 : 40.0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          padding: EdgeInsets.all(size * 0.08),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(size * 0.3),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.18), blurRadius: 18, offset: const Offset(0, 6))],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(size * 0.22),
            child: Image.asset('assets/brand/logo.png', fit: BoxFit.contain),
          ),
        ),
        SizedBox(width: large ? 16 : 10),
        Text.rich(
          const TextSpan(
            children: [
              TextSpan(text: 'Taxi '),
              TextSpan(
                text: 'Pay',
                style: TextStyle(color: AppTheme.accent),
              ),
            ],
          ),
          style: TextStyle(color: Colors.white, fontSize: large ? 34 : 18, fontWeight: FontWeight.w800, letterSpacing: -0.6),
        ),
      ],
    );
  }
}

class _GlassButton extends StatelessWidget {
  const _GlassButton({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white.withValues(alpha: 0.1),
    shape: const CircleBorder(),
    child: InkWell(
      customBorder: const CircleBorder(),
      onTap: onPressed,
      child: SizedBox(width: 40, height: 40, child: Icon(icon, color: Colors.white, size: 20)),
    ),
  );
}

/// "Step 2 of 3 · Business" with a segmented gold bar.
class StepProgress extends StatelessWidget {
  const StepProgress({super.key, required this.current, required this.labels});

  /// 1-based.
  final int current;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            for (var i = 1; i <= labels.length; i++) ...[
              if (i > 1) const SizedBox(width: 6),
              Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  height: 5,
                  decoration: BoxDecoration(
                    color: i <= current ? AppTheme.accent : Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            for (var i = 1; i <= labels.length; i++)
              Expanded(
                child: Text(
                  labels[i - 1],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: i == current ? Colors.white : AppTheme.darkMuted,
                    fontSize: 12,
                    fontWeight: i == current ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// A taxi route across the header: a dashed curve with gold stops, faint so text stays readable.
class RoutePainter extends CustomPainter {
  const RoutePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = Colors.white.withValues(alpha: 0.03)
      ..strokeWidth = 1;
    for (double x = 24; x < size.width; x += 34) {
      canvas.drawLine(Offset(x, 0), Offset(x - 40, size.height), grid);
    }

    final path = Path()
      ..moveTo(size.width * 0.38, -10)
      ..cubicTo(
        size.width * 0.62,
        size.height * 0.22,
        size.width * 1.05,
        size.height * 0.2,
        size.width * 0.82,
        size.height * 0.55,
      )
      ..cubicTo(
        size.width * 0.62,
        size.height * 0.86,
        size.width * 0.9,
        size.height * 0.98,
        size.width * 1.1,
        size.height * 1.05,
      );
    final road = Paint()
      ..color = Colors.white.withValues(alpha: 0.10)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (final metric in path.computeMetrics()) {
      for (double d = 0; d < metric.length; d += 14) {
        canvas.drawPath(metric.extractPath(d, d + 7), road);
      }
      for (final t in [0.3, 0.62]) {
        final pos = metric.getTangentForOffset(metric.length * t)?.position;
        if (pos == null) continue;
        canvas.drawCircle(pos, 9, Paint()..color = AppTheme.accent.withValues(alpha: 0.16));
        canvas.drawCircle(pos, 4.5, Paint()..color = AppTheme.accent.withValues(alpha: 0.75));
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// A soft info note with an icon (gold or blue tint).
class InfoNote extends StatelessWidget {
  const InfoNote({super.key, required this.icon, required this.text, this.gold = false});

  final IconData icon;
  final String text;
  final bool gold;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final bg = gold ? (dark ? const Color(0xFF3A2E00) : AppTheme.accentSoft) : (dark ? AppTheme.inkSoft : AppTheme.blueSoft);
    final fg = gold ? (dark ? AppTheme.accent : AppTheme.ink) : (dark ? const Color(0xFF4DA3FF) : AppTheme.royal);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppTheme.radius)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: fg),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 13.5, height: 1.4)),
          ),
        ],
      ),
    );
  }
}
