import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

class BottomNavItemData {
  const BottomNavItemData({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.navItems = items,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<BottomNavItemData> navItems;

  /// Tabs of the donor profile, the default.
  static const List<BottomNavItemData> items = [
    BottomNavItemData(icon: Icons.home_outlined, label: 'Início'),
    BottomNavItemData(icon: Icons.search, label: 'Buscar'),
    BottomNavItemData(icon: Icons.history, label: 'Doações'),
    BottomNavItemData(icon: Icons.person_outline, label: 'Perfil'),
  ];

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (var i = 0; i < navItems.length; i++)
                _AppBottomNavBarItem(
                  data: navItems[i],
                  selected: i == currentIndex,
                  onTap: () => onTap(i),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AppBottomNavBarItem extends StatelessWidget {
  const _AppBottomNavBarItem({
    required this.data,
    required this.selected,
    required this.onTap,
  });

  final BottomNavItemData data;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected
        ? AppColors.navSelectedForeground
        : AppColors.navUnselected;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.navSelectedBackground
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(data.icon, color: color, size: 24),
            const SizedBox(height: 2),
            Text(
              data.label,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
