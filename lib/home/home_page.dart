import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import 'widgets/ong_highlight_card.dart';
import 'widgets/open_donation_cta_card.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static const _tagAnimais = OngTag(
    label: 'Animais',
    background: Color(0xFFFBE6D4),
    foreground: Color(0xFFB2560D),
  );
  static const _tagResgate = OngTag(
    label: 'Resgate',
    background: AppColors.navSelectedBackground,
    foreground: AppColors.navSelectedForeground,
  );
  static const _tagAlimentacao = OngTag(
    label: 'Alimentação',
    background: AppColors.navSelectedBackground,
    foreground: AppColors.navSelectedForeground,
  );

  static const _featuredOngs = [
    OngHighlight(
      name: 'Amigos de Patas',
      description:
          'Resgate e reabilitação de animais abandonados na '
          'zona sul.',
      tags: [_tagAnimais, _tagResgate],
    ),
    OngHighlight(
      name: 'Prato Cheio',
      description:
          'Distribuição de refeições para famílias em '
          'situação de vulnerabilidade.',
      tags: [_tagAlimentacao],
    ),
  ];

  void _handleOpenDonation() {
    // TODO: navegar para o fluxo de doação aberta
  }

  void _handleViewAllOngs() {
    // TODO: navegar para a listagem completa de ONGs
  }

  void _handleViewOngProfile(OngHighlight ong) {
    // TODO: navegar para o perfil da ONG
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
                onTap: _handleViewAllOngs,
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
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final ong in _featuredOngs) ...[
                    OngHighlightCard(
                      ong: ong,
                      onViewProfile: () => _handleViewOngProfile(ong),
                    ),
                    if (ong != _featuredOngs.last) const SizedBox(width: 12),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
