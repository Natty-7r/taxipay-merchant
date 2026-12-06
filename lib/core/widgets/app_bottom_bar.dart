import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class BottomBarItem {
  const BottomBarItem({required this.branch, required this.icon, required this.activeIcon, required this.label});

  final int branch;
  final IconData icon;
  final IconData activeIcon;
  final String label;
}

/// A floating pill bar: round icon buttons, the active tab filled with the accent, and the main
/// action as an ink circle in the middle. Labels are kept for screen readers and the active tab.
class AppBottomBar extends StatelessWidget {
  const AppBottomBar({super.key, required this.currentIndex, required this.onSelect, required this.items, this.center});

  final int currentIndex;
  final ValueChanged<int> onSelect;

  /// Four items: two either side of [center]. Without a center (driver mode), just the items.
  final List<BottomBarItem> items;
  final BottomBarItem? center;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final center = this.center;
    final half = items.length ~/ 2;
    final idle = dark ? const Color(0xFF26282B) : const Color(0xFFF0F0ED);

    Widget tab(BottomBarItem item) {
      final active = item.branch == currentIndex;
      return Expanded(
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
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: active ? AppTheme.accent : idle),
                  child: Icon(
                    active ? item.activeIcon : item.icon,
                    size: 22,
                    color: active ? AppTheme.ink : scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    Widget middle(BottomBarItem c) => Expanded(
      child: Semantics(
        button: true,
        selected: currentIndex == c.branch,
        label: c.label,
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onSelect(c.branch),
          child: Center(
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(shape: BoxShape.circle, color: dark ? Colors.white : AppTheme.ink),
              child: Icon(c.icon, color: dark ? AppTheme.ink : AppTheme.accent, size: 26),
            ),
          ),
        ),
      ),
    );

    final bottom = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 4, 16, bottom + 12),
      child: Container(
        height: 72,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(40),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: dark ? 0.4 : 0.07),
              blurRadius: 20,
              offset: const Offset(0, 4),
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
