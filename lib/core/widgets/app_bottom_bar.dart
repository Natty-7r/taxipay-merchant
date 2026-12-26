import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class BottomBarItem {
  const BottomBarItem({required this.branch, required this.icon, required this.activeIcon, required this.label});

  final int branch;
  final IconData icon;
  final IconData activeIcon;
  final String label;
}

/// A floating navy bar: the active tab is a gold pill with its label, the others plain icons, and
/// the main action a raised gold circle in the middle.
class AppBottomBar extends StatelessWidget {
  const AppBottomBar({super.key, required this.currentIndex, required this.onSelect, required this.items, this.center});

  final int currentIndex;
  final ValueChanged<int> onSelect;

  /// Four items: two either side of [center]. Without a center (driver mode), just the items.
  final List<BottomBarItem> items;
  final BottomBarItem? center;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final center = this.center;
    final half = items.length ~/ 2;

    Widget tab(BottomBarItem item) {
      final active = item.branch == currentIndex;
      return Expanded(
        flex: active ? 2 : 1,
        child: Semantics(
          selected: active,
          button: true,
          label: item.label,
          excludeSemantics: true,
          child: Tooltip(
            message: item.label,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onSelect(item.branch),
              child: Center(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  height: 44,
                  padding: EdgeInsets.symmetric(horizontal: active ? 14 : 0),
                  decoration: BoxDecoration(
                    color: active ? AppTheme.accent : Colors.transparent,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(active ? item.activeIcon : item.icon, size: 22, color: active ? AppTheme.ink : AppTheme.darkMuted),
                    if (active) ...[
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: AppTheme.ink, fontSize: 13, fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ]),
                ),
              ),
            ),
          ),
        ),
      );
    }

    Widget middle(BottomBarItem c) => Semantics(
      button: true,
      selected: currentIndex == c.branch,
      label: c.label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onSelect(c.branch),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.accent,
              boxShadow: [BoxShadow(color: AppTheme.accentDeep.withValues(alpha: 0.45), blurRadius: 14, offset: const Offset(0, 4))],
            ),
            child: Icon(c.icon, color: AppTheme.ink, size: 26),
          ),
        ),
      ),
    );

    final bottom = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(14, 4, 14, bottom + 12),
      child: Container(
        height: 70,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: dark ? AppTheme.darkCard : AppTheme.ink,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: (dark ? Colors.black : AppTheme.ink).withValues(alpha: dark ? 0.45 : 0.28),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: center == null
              ? [...items.map(tab)]
              : [...items.take(half).map(tab), middle(center), ...items.skip(half).map(tab)],
        ),
      ),
    );
  }
}
