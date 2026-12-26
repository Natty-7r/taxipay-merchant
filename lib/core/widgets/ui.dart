import 'package:material_ui/material_ui.dart';

import '../theme/app_icons.dart';
import '../theme/app_theme.dart';

/// Building blocks of the app design: sentence-case section titles, big rounded white cards,
/// a royal-blue summary card with gold highlights, bento tiles and pill actions.

bool _isDark(BuildContext context) => Theme.of(context).brightness == Brightness.dark;

/// "Recent activity" — a bold section title above a card, with an optional pill action.
class SectionLabel extends StatelessWidget {
  const SectionLabel(
    this.text, {
    super.key,
    this.action,
    this.onAction,
    this.padding = const EdgeInsets.fromLTRB(4, 26, 2, 12),
  });

  final String text;
  final String? action;
  final VoidCallback? onAction;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: padding,
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: -0.4, color: scheme.onSurface),
            ),
          ),
          if (action != null)
            Material(
              color: scheme.surface,
              shape: const StadiumBorder(),
              child: InkWell(
                customBorder: const StadiumBorder(),
                onTap: onAction,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  child: Text(
                    action!,
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: scheme.onSurface),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A white rounded card holding rows separated by soft hairlines.
class ListCard extends StatelessWidget {
  const ListCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) rows.add(const Divider(height: 1, indent: 18, endIndent: 18));
      rows.add(children[i]);
    }
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(children: rows),
    );
  }
}

/// A card with padding — the default container for content.
class SoftCard extends StatelessWidget {
  const SoftCard({super.key, required this.child, this.padding = const EdgeInsets.all(18), this.onTap, this.color});

  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) => Card(
    color: color,
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(padding: padding, child: child),
    ),
  );
}

/// The royal-blue summary card: a label chip, a big figure and a caption, with footer stats on soft tiles.
class HeroCard extends StatelessWidget {
  const HeroCard({
    super.key,
    required this.label,
    required this.value,
    this.unit,
    this.caption,
    this.icon = AppIcons.paymentsOutlined,
    this.footer,
  });

  final String label;
  final String value;
  final String? unit;
  final String? caption;
  final IconData icon;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: AppTheme.heroGradient,
        ),
        boxShadow: [BoxShadow(color: AppTheme.ink.withValues(alpha: 0.10), blurRadius: 16, offset: const Offset(0, 6))],
        borderRadius: BorderRadius.circular(AppTheme.cardRadius + 4),
      ),
      child: Stack(
        children: [
          // A faint road grid, like the map card of the design.
          Positioned.fill(child: CustomPaint(painter: _GridPainter())),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 20, 22, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.fromLTRB(8, 5, 12, 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(color: AppTheme.accent, shape: BoxShape.circle),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            label,
                            style: const TextStyle(
                              color: Color(0xFFE2E8F0),
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Container(
                      width: 38,
                      height: 38,
                      decoration: const BoxDecoration(color: AppTheme.accent, shape: BoxShape.circle),
                      child: Icon(icon, size: 18, color: AppTheme.ink),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        value,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 46,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -2,
                          height: 1.0,
                        ),
                      ),
                      if (unit != null) ...[
                        const SizedBox(width: 8),
                        Text(
                          unit!,
                          style: const TextStyle(color: AppTheme.accent, fontSize: 16, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ],
                  ),
                ),
                if (caption != null) ...[
                  const SizedBox(height: 8),
                  Text(caption!, style: const TextStyle(color: AppTheme.darkMuted, fontSize: 13)),
                ],
                if (footer != null) ...[const SizedBox(height: 18), footer!],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Colors.white.withValues(alpha: 0.035)
      ..strokeWidth = 1;
    for (double x = 24; x < size.width; x += 34) {
      canvas.drawLine(Offset(x, 0), Offset(x - 40, size.height), p);
    }
    for (double y = 18; y < size.height; y += 30) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y + 12), p);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// A small figure on the hero card ("12 passengers"), on a soft tile.
class HeroStat extends StatelessWidget {
  const HeroStat({super.key, required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.symmetric(horizontal: 4),
    padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.07), borderRadius: BorderRadius.circular(20)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: -0.5),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(color: AppTheme.darkMuted, fontSize: 12),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    ),
  );
}

/// Initials on an accent circle.
class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar(this.name, {super.key, this.size = 48});

  final String name;
  final double size;

  static String initialsOf(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.characters.take(2).toString().toUpperCase();
    return (parts[0].characters.first + parts[1].characters.first).toUpperCase();
  }

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: const BoxDecoration(shape: BoxShape.circle, color: AppTheme.accent),
    child: Text(
      initialsOf(name),
      style: TextStyle(color: AppTheme.ink, fontWeight: FontWeight.w700, fontSize: size * 0.34, letterSpacing: -0.3),
    ),
  );
}

/// A round flat icon button with an optional badge (the bell).
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({super.key, required this.icon, required this.onPressed, this.badge = 0, this.tooltip, this.onDark = false});

  final IconData icon;
  final VoidCallback onPressed;
  final int badge;
  final String? tooltip;

  /// On the navy hero: a see-through circle with a white icon.
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Tooltip(
      message: tooltip ?? '',
      child: Material(
        color: onDark ? Colors.white.withValues(alpha: 0.12) : scheme.surface,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox(
            width: 48,
            height: 48,
            child: Center(
              child: Badge(
                isLabelVisible: badge > 0,
                backgroundColor: AppTheme.error,
                label: Text(badge > 99 ? '99+' : '$badge'),
                child: Icon(icon, size: 22, color: onDark ? Colors.white : scheme.onSurface),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The navy band at the top of a main screen, edge to edge under the status bar, rounded at the
/// bottom. Put it first in a list with no top padding.
class NavyHero extends StatelessWidget {
  const NavyHero({super.key, required this.children, this.padding = const EdgeInsets.fromLTRB(20, 12, 20, 24)});

  final List<Widget> children;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Container(
      padding: padding.copyWith(top: padding.top + top),
      decoration: BoxDecoration(
        color: _isDark(context) ? AppTheme.darkCard : AppTheme.ink,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
    );
  }
}

/// A large two-line greeting ("Hello, / Selam") with a caption, a trailing action and the avatar.
class GreetingHeader extends StatelessWidget {
  const GreetingHeader({
    super.key,
    required this.name,
    required this.title,
    required this.subtitle,
    required this.trailing,
    this.onDark = false,
  });

  final String name;
  final String title;
  final String subtitle;
  final Widget trailing;

  /// On the navy hero: white text.
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [InitialsAvatar(name, size: 44), const Spacer(), trailing]),
        SizedBox(height: onDark ? 14 : 18),
        if (onDark && subtitle.isNotEmpty) ...[
          Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppTheme.darkMuted, fontSize: 14)),
          const SizedBox(height: 4),
        ],
        Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: onDark
              ? text.headlineMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 28)
              : text.displaySmall,
        ),
        if (!onDark && subtitle.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}

/// An ink rounded square with an accent icon.
class IconTile extends StatelessWidget {
  const IconTile(this.icon, {super.key, this.size = 46});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: _isDark(context) ? AppTheme.inkSoft : AppTheme.ink,
      borderRadius: BorderRadius.circular(size * 0.36),
    ),
    child: Icon(icon, color: AppTheme.accent, size: size * 0.46),
  );
}

/// The main action as a wide accent pill with a title, a caption and a navy arrow circle.
class ActionPill extends StatelessWidget {
  const ActionPill({
    super.key,
    required this.title,
    this.subtitle,
    required this.onTap,
    this.icon = AppIcons.arrowForward,
  });

  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Material(
    color: AppTheme.accent,
    borderRadius: BorderRadius.circular(40),
    child: InkWell(
      borderRadius: BorderRadius.circular(40),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 10, 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppTheme.ink,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: AppTheme.ink.withValues(alpha: 0.6), fontSize: 12.5),
                    ),
                ],
              ),
            ),
            Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(color: AppTheme.ink, shape: BoxShape.circle),
              child: Icon(icon, color: Colors.white, size: 20),
            ),
          ],
        ),
      ),
    ),
  );
}

/// A row in an activity list: a status dot, a title and time, an amount and a caption.
class ActivityRow extends StatelessWidget {
  const ActivityRow({
    super.key,
    required this.title,
    required this.subtitle,
    this.amount,
    this.caption,
    this.highlight = false,
    this.dotColor,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final String? amount;
  final String? caption;
  final bool highlight;
  final Color? dotColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
        child: Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: dotColor ?? (highlight ? AppTheme.accentDeep : Theme.of(context).colorScheme.outline),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: muted, fontSize: 12.5),
                  ),
                ],
              ),
            ),
            if (amount != null || caption != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (amount != null)
                    Text(
                      amount!,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, letterSpacing: -0.3),
                    ),
                  if (caption != null) ...[
                    const SizedBox(height: 2),
                    Text(caption!, style: TextStyle(color: muted, fontSize: 12)),
                  ],
                ],
              ),
            if (onTap != null && amount == null) Icon(AppIcons.chevronRight, color: muted),
          ],
        ),
      ),
    );
  }
}

/// A bento tile: icon circle and arrow on top, a big figure and a label. Height follows content.
class MetricTile extends StatelessWidget {
  const MetricTile({super.key, required this.icon, required this.value, required this.label, this.onTap});

  final IconData icon;
  final String value;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final dark = _isDark(context);
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return SoftCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: dark ? const Color(0xFF3A2E00) : AppTheme.accentSoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 19, color: dark ? AppTheme.accent : AppTheme.ink),
              ),
              const Spacer(),
              if (onTap != null) Icon(AppIcons.arrowOutward, size: 18, color: muted),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w600, letterSpacing: -1, height: 1.0),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12.5, color: muted),
          ),
        ],
      ),
    );
  }
}

/// Two widgets side by side with a gap — for metric tiles.
class TwoUp extends StatelessWidget {
  const TwoUp(this.left, this.right, {super.key});

  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(child: left),
      const SizedBox(width: 12),
      Expanded(child: right),
    ],
  );
}

/// A record in a list card: navy icon tile, title and subtitle, and a trailing widget.
class EntityRow extends StatelessWidget {
  const EntityRow({super.key, required this.icon, required this.title, this.subtitle, this.trailing, this.onTap});

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          IconTile(icon, size: 44),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12.5, color: Theme.of(context).colorScheme.onSurfaceVariant),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ],
      ),
    ),
  );
}

/// Page padding used by every list screen.
const pagePadding = EdgeInsets.fromLTRB(16, 8, 16, 32);

/// An error as a card: red-tinted, with an icon, the message, the support reference and a retry button.
class ErrorCard extends StatelessWidget {
  const ErrorCard({
    super.key,
    required this.title,
    required this.message,
    this.reference,
    this.icon,
    this.onRetry,
    this.retryLabel,
  });

  final String title;
  final String message;
  final String? reference;
  final IconData? icon;
  final VoidCallback? onRetry;
  final String? retryLabel;

  @override
  Widget build(BuildContext context) {
    final dark = _isDark(context);
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF2A1215) : const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        border: Border.all(color: dark ? const Color(0xFF5B1F24) : const Color(0xFFFECACA)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppTheme.error.withValues(alpha: dark ? 0.25 : 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon ?? AppIcons.errorOutline, color: AppTheme.error, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: dark ? const Color(0xFFFCA5A5) : const Color(0xFF991B1B),
                  ),
                ),
                const SizedBox(height: 4),
                Text(message, style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 13.5)),
                if (reference != null) ...[
                  const SizedBox(height: 6),
                  SelectableText(reference!, style: TextStyle(color: muted, fontSize: 12)),
                ],
                if (onRetry != null) ...[
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(AppIcons.rotateCw, size: 16),
                    label: Text(retryLabel ?? 'Retry'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 38),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
