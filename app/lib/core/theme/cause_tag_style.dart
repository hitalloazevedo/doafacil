import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

class CauseTagStyle {
  const CauseTagStyle({required this.background, required this.foreground});

  final Color background;
  final Color foreground;
}

const _palette = [
  CauseTagStyle(
    background: AppColors.navSelectedBackground,
    foreground: AppColors.navSelectedForeground,
  ),
  CauseTagStyle(background: Color(0xFFFBE6D4), foreground: Color(0xFFB2560D)),
];

CauseTagStyle causeTagStyle(String cause) {
  return _palette[cause.hashCode.abs() % _palette.length];
}
