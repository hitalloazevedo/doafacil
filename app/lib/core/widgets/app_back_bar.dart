import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// App bar for pushed pages: back arrow, centered "DoaFácil" title and
/// optional trailing [actions].
class AppBackBar extends StatelessWidget implements PreferredSizeWidget {
  const AppBackBar({super.key, this.actions});

  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.surface,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      foregroundColor: AppColors.textPrimary,
      title: const Text(
        'DoaFácil',
        style: TextStyle(
          color: AppColors.brand,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      actions: actions,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
