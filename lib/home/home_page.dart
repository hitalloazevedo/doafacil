import 'package:flutter/material.dart';

import '../navigation/widgets/placeholder_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderPage(icon: Icons.home_outlined, title: 'Início');
  }
}
