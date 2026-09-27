import 'package:flutter/material.dart';

import '../navigation/widgets/placeholder_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderPage(icon: Icons.person_outline, title: 'Perfil');
  }
}
