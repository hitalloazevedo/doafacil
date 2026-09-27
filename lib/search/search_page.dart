import 'package:flutter/material.dart';

import '../navigation/widgets/placeholder_page.dart';

class SearchPage extends StatelessWidget {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderPage(icon: Icons.search, title: 'Buscar');
  }
}
