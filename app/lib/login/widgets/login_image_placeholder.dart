import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

class LoginImagePlaceholder extends StatelessWidget {
  const LoginImagePlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 10,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}
