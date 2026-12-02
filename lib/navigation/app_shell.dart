import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../admin/admin_page.dart';
import '../bloc/admin_ongs_bloc.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/donor_donations_bloc.dart';
import '../bloc/my_ong_bloc.dart';
import '../bloc/ong_received_bloc.dart';
import '../core/models/user/user.dart';
import '../core/theme/app_colors.dart';
import '../core/widgets/app_logo_bar.dart';
import '../donations/donations_page.dart';
import '../home/home_page.dart';
import '../my_ong/my_ong_page.dart';
import '../profile/profile_page.dart';
import '../received/received_page.dart';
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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _loadRoleData(context.read<AuthBloc>().state);
    });
  }

  void _loadRoleData(AuthState state) {
    if (!state.isAuthenticated) return;
    switch (state.role) {
      case UserType.donor:
        context.read<DonorDonationsBloc>().add(
          const DonorDonationsLoadRequested(),
        );
      case UserType.ong:
        context.read<MyOngBloc>().add(const MyOngLoadRequested());
        context.read<OngReceivedBloc>().add(const OngReceivedLoadRequested());
      case UserType.admin:
        context.read<AdminOngsBloc>().add(const AdminOngsLoadRequested());
      case null:
        break;
    }
  }

  void _selectTab(int index) => setState(() => _currentIndex = index);

  List<_ShellTab> _tabsFor(AuthState authState) {
    const profile = _ShellTab(
      BottomNavItemData(icon: Icons.person_outline, label: 'Perfil'),
      ProfilePage(),
    );

    // Rota pública (Visitante sem login): exibe todas as abas principais e só
    // solicita autenticação nas abas pessoais (Doações e Perfil).
    if (!authState.isAuthenticated || authState.role == null) {
      return [
        _ShellTab(
          AppBottomNavBar.items[0],
          HomePage(
            onViewAllOngs: () => _selectTab(_searchTabIndex),
            onSelectTab: _selectTab,
          ),
        ),
        _ShellTab(
          AppBottomNavBar.items[1],
          SearchPage(onSelectTab: _selectTab),
        ),
        _ShellTab(
          AppBottomNavBar.items[2],
          DonationsPage(onGoHome: () => _selectTab(0), requireAuth: true),
        ),
        profile,
      ];
    }

    // Rotas privadas particularizadas por perfil autenticado.
    return switch (authState.role!) {
      UserType.donor => [
        _ShellTab(
          AppBottomNavBar.items[0],
          HomePage(
            onViewAllOngs: () => _selectTab(_searchTabIndex),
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
          MyOngPage(),
        ),
        const _ShellTab(
          BottomNavItemData(icon: Icons.inbox_outlined, label: 'Recebidas'),
          ReceivedPage(),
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
    return BlocConsumer<AuthBloc, AuthState>(
      listenWhen: (previous, current) =>
          previous.isAuthenticated != current.isAuthenticated ||
          previous.role != current.role,
      listener: (context, state) {
        setState(() => _currentIndex = 0);
        _loadRoleData(state);
      },
      builder: (context, authState) {
        final tabs = _tabsFor(authState);
        final index = _currentIndex.clamp(0, tabs.length - 1);

        return Scaffold(
          backgroundColor: AppColors.scaffoldBackground,
          appBar: AppLogoBar(showLoginAction: authState.isGuest),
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
      },
    );
  }
}

class _ShellTab {
  const _ShellTab(this.item, this.page);

  final BottomNavItemData item;
  final Widget page;
}
