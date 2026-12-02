import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

class AppInputTheme {
  AppInputTheme._();

  static InputDecorationTheme get decorationTheme {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: AppColors.border),
    );

    final focusedBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.primary, width: 2),
    );

    return InputDecorationTheme(
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      border: border,
      enabledBorder: border,
      focusedBorder: focusedBorder,
    );
  }
}
