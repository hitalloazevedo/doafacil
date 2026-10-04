import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/widgets/app_logo_bar.dart';
import '../donate/donate_page.dart';
import '../donations/donations_page.dart';
import '../home/home_page.dart';
import '../profile/profile_page.dart';
import '../search/search_page.dart';
import 'widgets/app_bottom_nav_bar.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;

  static const _searchTabIndex = 1;

  void _selectTab(int index) => setState(() => _currentIndex = index);

  void _goToSearchTab() => _selectTab(_searchTabIndex);

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(onViewAllOngs: _goToSearchTab, onSelectTab: _selectTab),
      SearchPage(onSelectTab: _selectTab),
      const DonatePage(),
      const DonationsPage(),
      const ProfilePage(),
    ];

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppLogoBar(showLoginAction: _currentIndex == 0),
      body: SafeArea(
        bottom: false,
        child: IndexedStack(index: _currentIndex, children: pages),
      ),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: _currentIndex,
        onTap: _selectTab,
      ),
    );
  }
}
