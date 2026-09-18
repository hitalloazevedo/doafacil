import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/theme/app_button_styles.dart';

class GoogleSignInButton extends StatelessWidget {
  const GoogleSignInButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: SvgPicture.asset(
        'assets/icons/google_logo.svg',
        width: 20,
        height: 20,
      ),
      label: const Text('Entrar com o Google'),
      style: AppButtonStyles.outlined,
    );
  }
}
