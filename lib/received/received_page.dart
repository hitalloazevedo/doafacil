import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/ong_received_bloc.dart';
import '../core/models/donation/item_donation.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/whatsapp.dart';
import 'widgets/ong_donation_filter.dart';
import 'widgets/ong_summary_cards.dart';
import 'widgets/received_donation_card.dart';

/// ONG tab "Recebidas": Painel de Doações (Ativos / Recebidos) via [OngReceivedBloc].
class ReceivedPage extends StatelessWidget {
  const ReceivedPage({super.key});

  Future<void> _confirmCancel(
    BuildContext context,
    ItemDonation donation,
  ) async {
    final bloc = context.read<OngReceivedBloc>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancelar coleta pendente?'),
        content: const Text('A doação será marcada como cancelada pela ONG.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Voltar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Cancelar coleta'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      bloc.add(OngReceivedCancelRequested(donationId: donation.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OngReceivedBloc, OngReceivedState>(
      builder: (context, state) {
        if (state.status == OngReceivedStatus.loading &&
            state.donations.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        final items = state.filteredDonations;

        return RefreshIndicator(
          onRefresh: () async {
            context.read<OngReceivedBloc>().add(
              const OngReceivedLoadRequested(),
            );
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
            children: [
              const Text(
                'Painel de Doações',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Gerencie as doações recebidas e forneça os códigos de entrega.',
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              OngDonationFilterBar(
                value: state.filter,
                onChanged: (value) => context.read<OngReceivedBloc>().add(
                  OngReceivedFilterChanged(value),
                ),
              ),
              const SizedBox(height: 24),
              OngSummaryCards(
                totalCompleted: state.stats.totalCompleted,
                pendingItems: state.stats.pendingCount,
                receivedThisMonth: state.stats.completedThisMonth,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Icon(
                    state.filter == OngDonationFilter.active
                        ? Icons.list_alt
                        : Icons.task_alt,
                    size: 18,
                    color: AppColors.brand,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    state.filter == OngDonationFilter.active
                        ? 'Doações a receber'
                        : 'Doações recebidas',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (items.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Center(
                    child: Text(
                      'Nenhuma doação neste filtro.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                )
              else
                for (var i = 0; i < items.length; i++) ...[
                  ReceivedDonationCard(
                    key: ValueKey(items[i].id),
                    donation: items[i],
                    donorName: items[i].donorName ?? 'Doador',
                    confirmationCode: items[i].confirmationCode,
                    onCancel: () => _confirmCancel(context, items[i]),
                    onWhatsApp:
                        (items[i].donorWhatsapp != null &&
                            items[i].donorWhatsapp!.isNotEmpty)
                        ? () => copyWhatsAppNumber(
                            context,
                            items[i].donorWhatsapp!,
                          )
                        : null,
                  ),
                  if (i < items.length - 1) const SizedBox(height: 12),
                ],
            ],
          ),
        );
      },
    );
  }
}
