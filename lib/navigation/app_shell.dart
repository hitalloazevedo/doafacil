import 'package:flutter/material.dart';

import '../admin/admin_page.dart';
import '../core/models/user/user.dart';
import '../core/session/app_session.dart';
import '../core/theme/app_colors.dart';
import '../core/widgets/app_logo_bar.dart';
import '../donations/donations_page.dart';
import '../home/home_page.dart';
import '../profile/profile_page.dart';
import '../search/search_page.dart';
import 'widgets/app_bottom_nav_bar.dart';
import 'widgets/placeholder_page.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, this.session});

  /// Defaults to [AppSession.shared].
  final AppSession? session;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;

  static const _donorSearchTabIndex = 1;

  AppSession get _session => widget.session ?? AppSession.shared;

  @override
  void initState() {
    super.initState();
    _session.addListener(_handleRoleChanged);
  }

  @override
  void dispose() {
    _session.removeListener(_handleRoleChanged);
    super.dispose();
  }

  // Every role ends with the profile tab, which is where the role is changed,
  // so stay there to show the new tab set right away.
  void _handleRoleChanged() {
    setState(() => _currentIndex = _tabsFor(_session.role).length - 1);
  }

  void _selectTab(int index) => setState(() => _currentIndex = index);

  List<_ShellTab> _tabsFor(UserType role) {
    final profile = _ShellTab(
      const BottomNavItemData(icon: Icons.person_outline, label: 'Perfil'),
      ProfilePage(session: _session),
    );

    return switch (role) {
      UserType.donor => [
        _ShellTab(
          AppBottomNavBar.items[0],
          HomePage(
            onViewAllOngs: () => _selectTab(_donorSearchTabIndex),
            onSelectTab: _selectTab,
          ),
        ),
        _ShellTab(
          AppBottomNavBar.items[1],
          SearchPage(onSelectTab: _selectTab),
        ),
        _ShellTab(
          AppBottomNavBar.items[2],
          DonationsPage(onGoHome: () => _selectTab(0)),
        ),
        profile,
      ],
      UserType.ong => [
        const _ShellTab(
          BottomNavItemData(
            icon: Icons.storefront_outlined,
            label: 'Minha ONG',
          ),
          PlaceholderPage(icon: Icons.storefront_outlined, title: 'Minha ONG'),
        ),
        const _ShellTab(
          BottomNavItemData(icon: Icons.inbox_outlined, label: 'Recebidas'),
          PlaceholderPage(
            icon: Icons.inbox_outlined,
            title: 'Doações recebidas',
          ),
        ),
        profile,
      ],
      UserType.admin => [
        const _ShellTab(
          BottomNavItemData(
            icon: Icons.fact_check_outlined,
            label: 'Cadastros',
          ),
          AdminPage(),
        ),
        profile,
      ],
    };
  }

  @override
  Widget build(BuildContext context) {
    final role = _session.role;
    final tabs = _tabsFor(role);
    // Guards against a stale index if the tab set shrank.
    final index = _currentIndex.clamp(0, tabs.length - 1);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppLogoBar(showLoginAction: role == UserType.donor && index == 0),
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: index,
          children: [for (final tab in tabs) tab.page],
        ),
      ),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: index,
        onTap: _selectTab,
        navItems: [for (final tab in tabs) tab.item],
      ),
    );
  }
}

class _ShellTab {
  const _ShellTab(this.item, this.page);

  final BottomNavItemData item;
  final Widget page;
}
