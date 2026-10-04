import 'package:flutter/material.dart';

import '../core/data/ong_repository.dart';
import '../core/models/user/ong.dart';
import '../core/theme/app_colors.dart';
import '../ong_detail/ong_detail_page.dart';
import 'widgets/ong_highlight_card.dart';
import 'widgets/open_donation_cta_card.dart';

const _tabIndex = 0;

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    this.onViewAllOngs,
    this.onSelectTab,
    this.ongRepository = const OngRepository(),
  });

  final VoidCallback? onViewAllOngs;
  final ValueChanged<int>? onSelectTab;
  final OngRepository ongRepository;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final Future<List<Ong>> _ongsFuture = widget.ongRepository.fetchOngs();

  void _handleOpenDonation() {
    // TODO: navegar para o fluxo de doação aberta
  }

  void _handleViewOngProfile(Ong ong) {
    openOngDetail(
      context,
      ong,
      currentTab: _tabIndex,
      onSelectTab: widget.onSelectTab,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Doe para ONGs verificadas perto de você',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Conecte-se com causas importantes na sua comunidade. '
            'É rápido, seguro e faz a diferença real.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              height: 1.4,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 24),
          OpenDonationCtaCard(onPressed: _handleOpenDonation),
          const SizedBox(height: 28),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'ONGs em Destaque',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              GestureDetector(
                onTap: widget.onViewAllOngs,
                child: const Text(
                  'Ver todas',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          FutureBuilder<List<Ong>>(
            future: _ongsFuture,
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              final featuredOngs = snapshot.data!
                  .where((ong) => ong.featured)
                  .toList();

              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final ong in featuredOngs) ...[
                        OngHighlightCard(
                          ong: ong,
                          onViewProfile: () => _handleViewOngProfile(ong),
                        ),
                        if (ong != featuredOngs.last) const SizedBox(width: 12),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
