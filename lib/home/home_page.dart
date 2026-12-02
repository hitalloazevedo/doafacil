import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/ongs_bloc.dart';
import '../core/models/shared/cause.dart';
import '../core/models/user/ong.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/cause_ui.dart';
import '../ong_detail/ong_detail_page.dart';
import '../search/widgets/cause_filter_chip.dart';
import 'widgets/ong_highlight_card.dart';

const _tabIndex = 0;
const _searchTabIndex = 1;

class HomePage extends StatelessWidget {
  const HomePage({super.key, this.onViewAllOngs, this.onSelectTab});

  final VoidCallback? onViewAllOngs;
  final ValueChanged<int>? onSelectTab;

  void _handleViewOngProfile(BuildContext context, Ong ong) {
    openOngDetail(
      context,
      ong,
      currentTab: _tabIndex,
      onSelectTab: onSelectTab,
    );
  }

  void _handleSelectCause(BuildContext context, Cause cause) {
    context.read<OngsBloc>().add(OngsCauseFilterChanged(cause));
    if (onSelectTab != null) {
      onSelectTab!(_searchTabIndex);
    } else {
      onViewAllOngs?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        context.read<OngsBloc>().add(const OngsLoadRequested());
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _PurposeHeroCard(onExploreOngs: onViewAllOngs),
            const SizedBox(height: 24),
            const Text(
              'Explore por Causa',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final cause in Cause.values)
                  CauseFilterChip(
                    label: cause.label,
                    selected: false,
                    onTap: () => _handleSelectCause(context, cause),
                  ),
              ],
            ),
            const SizedBox(height: 24),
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
                  onTap: onViewAllOngs,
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
            BlocBuilder<OngsBloc, OngsState>(
              builder: (context, state) {
                if (state.status == OngsStatus.loading && state.ongs.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                if (state.status == OngsStatus.failure && state.ongs.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Column(
                      children: [
                        Text(
                          state.errorMessage ??
                              'Erro ao carregar ONGs do servidor.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: () => context.read<OngsBloc>().add(
                            const OngsLoadRequested(),
                          ),
                          icon: const Icon(Icons.refresh),
                          label: const Text('Tentar novamente'),
                        ),
                      ],
                    ),
                  );
                }

                final featuredOngs = state.featuredOngs.isNotEmpty
                    ? state.featuredOngs
                    : state.ongs.take(3).toList();

                if (featuredOngs.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Text(
                        'Nenhuma ONG em destaque no momento.',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                  );
                }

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
                            onViewProfile: () =>
                                _handleViewOngProfile(context, ong),
                          ),
                          if (ong != featuredOngs.last)
                            const SizedBox(width: 12),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 28),
            const _HowItWorksSection(),
          ],
        ),
      ),
    );
  }
}

class _PurposeHeroCard extends StatelessWidget {
  const _PurposeHeroCard({this.onExploreOngs});

  final VoidCallback? onExploreOngs;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.brand,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.verified_user_outlined,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Doações diretas e verificadas',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFD9F5EA),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            'Doe para ONGs verificadas perto de você',
            style: TextStyle(
              fontSize: 21,
              height: 1.25,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'O DoaFácil aproxima doadores e instituições sociais aprovadas '
            'pela plataforma. Descubra o que cada ONG precisa, apoie via Pix '
            'direto ou agende a entrega de itens com confirmação de recebimento.',
            style: TextStyle(
              fontSize: 14,
              height: 1.45,
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
          if (onExploreOngs != null) ...[
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: onExploreOngs,
              icon: const Icon(Icons.search, size: 18),
              label: const Text('Conhecer ONGs Verificadas'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(44),
                backgroundColor: Colors.white,
                foregroundColor: AppColors.brand,
                textStyle: const TextStyle(fontWeight: FontWeight.bold),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _HowItWorksSection extends StatelessWidget {
  const _HowItWorksSection();

  @override
  Widget build(BuildContext context) {
    const steps = [
      (
        Icons.fact_check_outlined,
        '1. Escolha uma ONG verificada',
        'Todas as instituições passam por validação cadastral antes de aparecerem na busca.',
      ),
      (
        Icons.inventory_2_outlined,
        '2. Registre o item ou copie o Pix',
        'Veja exatamente quais categorias cada ONG aceita e registre sua intenção de doação.',
      ),
      (
        Icons.pin_outlined,
        '3. Entregue e confirme com o código',
        'Ao entregar presencialmente, digite o código de 4 caracteres fornecido pela ONG.',
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Como funciona o DoaFácil',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          for (var i = 0; i < steps.length; i++) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD9F5EA),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(steps[i].$1, size: 18, color: AppColors.brand),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        steps[i].$2,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        steps[i].$3,
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.35,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (i < steps.length - 1) const SizedBox(height: 14),
          ],
        ],
      ),
    );
  }
}
