import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/auth_bloc.dart';
import '../core/models/user/ong.dart';
import '../core/models/user/user.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/cause_ui.dart';
import '../core/widgets/app_back_bar.dart';
import '../core/widgets/cause_tag.dart';
import '../donate/item_category_ui.dart';
import '../donate/item_donation_page.dart';
import '../donate/pix_donation_page.dart';
import '../login_page.dart';
import '../navigation/widgets/app_bottom_nav_bar.dart';
import 'ong_impact.dart';
import 'widgets/donate_actions_bar.dart';
import 'widgets/impact_card.dart';
import 'widgets/ong_detail_header.dart';
import 'widgets/ong_location_card.dart';

/// Pushes [OngDetailPage] and forwards a bottom-nav selection made on it to
/// [onSelectTab], so the caller's shell can switch tabs after the page closes.
Future<void> openOngDetail(
  BuildContext context,
  Ong ong, {
  required int currentTab,
  ValueChanged<int>? onSelectTab,
}) async {
  final selectedTab = await Navigator.of(context).push<int>(
    MaterialPageRoute(
      builder: (_) => OngDetailPage(ong: ong, currentTab: currentTab),
    ),
  );
  if (selectedTab != null) onSelectTab?.call(selectedTab);
}

class OngDetailPage extends StatelessWidget {
  const OngDetailPage({
    super.key,
    required this.ong,
    required this.currentTab,
    this.impact,
  });

  final Ong ong;
  final int currentTab;
  final OngImpact? impact;

  Future<void> _handleShare(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final shareText =
        '${ong.name} (${ong.address.city}/${ong.address.state}) — '
        '${ong.description}\nChave Pix: ${ong.pixKey}';
    await Clipboard.setData(ClipboardData(text: shareText));
    messenger.showSnackBar(
      const SnackBar(content: Text('Informações da ONG copiadas!')),
    );
  }

  Future<void> _handleDonateItem(BuildContext context) async {
    final navigator = Navigator.of(context);
    var authState = context.read<AuthBloc>().state;

    if (!authState.isAuthenticated) {
      final loggedIn = await navigator.push<bool>(
        MaterialPageRoute(
          builder: (_) => const LoginPage(
            infoMessage: 'Entre ou crie uma conta de Doador para registrar sua doação de itens.',
          ),
        ),
      );
      if (loggedIn != true || !context.mounted) return;
      authState = context.read<AuthBloc>().state;
    }

    if (authState.role != UserType.donor) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Apenas contas de Doador podem registrar doações.'),
          ),
        );
      }
      return;
    }

    final nextTab = await navigator.push<int>(
      MaterialPageRoute(builder: (_) => ItemDonationPage(ong: ong)),
    );
    if (nextTab != null) navigator.pop(nextTab);
  }

  void _handleDonateMoney(BuildContext context) {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => PixDonationPage(ong: ong)));
  }

  @override
  Widget build(BuildContext context) {
    final resolvedImpact =
        impact ??
        OngImpact(monthlyDonationCount: ong.monthlyCompletedDonations);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppBackBar(
        actions: [
          IconButton(
            onPressed: () => _handleShare(context),
            tooltip: 'Compartilhar',
            icon: const Icon(Icons.share_outlined),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            OngDetailHeader(ong: ong),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _SectionTitle('Aceitamos'),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final category in ong.acceptedCategories)
                        CauseTag(label: category.label, icon: category.icon),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const _SectionTitle('Causas apoiadas'),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final cause in ong.causes)
                        CauseTag(label: cause.label),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const _SectionTitle('Sobre Nós'),
                  const SizedBox(height: 8),
                  Text(
                    ong.description,
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ImpactCard(impact: resolvedImpact),
                  const SizedBox(height: 24),
                  const _SectionTitle('Onde Estamos'),
                  const SizedBox(height: 10),
                  OngLocationCard(address: ong.address),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DonateActionsBar(
            onDonateItem: () => _handleDonateItem(context),
            onDonateMoney: () => _handleDonateMoney(context),
          ),
          AppBottomNavBar(
            currentIndex: currentTab.clamp(0, AppBottomNavBar.items.length - 1),
            onTap: (index) => Navigator.of(context).pop(index),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary,
      ),
    );
  }
}
