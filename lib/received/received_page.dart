import 'package:flutter/material.dart';

import '../core/data/donation_repository.dart';
import '../core/data/mock_donations.dart';
import '../core/models/donation/donation.dart';
import '../core/models/donation/item_donation.dart';
import '../core/session/app_session.dart';
import '../core/theme/app_colors.dart';
import 'widgets/ong_donation_filter.dart';
import 'widgets/ong_summary_cards.dart';
import 'widgets/received_donation_card.dart';

/// ONG tab "Recebidas": Painel de Doações (Ativos / Recebidos).
class ReceivedPage extends StatefulWidget {
  const ReceivedPage({
    super.key,
    this.session,
    this.donationRepository,
  });

  final AppSession? session;
  final DonationRepository? donationRepository;

  @override
  State<ReceivedPage> createState() => _ReceivedPageState();
}

class _ReceivedPageState extends State<ReceivedPage> {
  OngDonationFilter _filter = OngDonationFilter.active;

  AppSession get _session => widget.session ?? AppSession.shared;

  DonationRepository get _donations =>
      widget.donationRepository ?? DonationRepository.shared;

  List<ItemDonation> _filtered(List<ItemDonation> forOng) {
    final wanted = _filter == OngDonationFilter.active
        ? DonationStatus.pending
        : DonationStatus.completed;
    final list = [
      for (final d in forOng)
        if (d.status == wanted) d,
    ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final ongId = _session.currentOngId;

    return ListenableBuilder(
      listenable: _donations,
      builder: (context, _) {
        final forOng = _donations.itemDonationsForOng(ongId);
        final items = _filtered(forOng);
        final now = DateTime.now();

        return ListView(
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
              'Gerencie as doações recebidas e confirme entregas.',
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            OngDonationFilterBar(
              value: _filter,
              onChanged: (value) => setState(() => _filter = value),
            ),
            const SizedBox(height: 24),
            OngSummaryCards(
              monthlyPixCents: DonationRepository.mockMonthlyPixCents,
              pendingItems: _donations.pendingCountForOng(ongId),
              receivedThisMonth: _donations.completedInMonthForOng(ongId, now),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Icon(
                  _filter == OngDonationFilter.active
                      ? Icons.list_alt
                      : Icons.task_alt,
                  size: 18,
                  color: AppColors.brand,
                ),
                const SizedBox(width: 8),
                Text(
                  _filter == OngDonationFilter.active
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
                  donorName: donorDisplayName(items[i].donorId),
                  confirmationCode: _donations.confirmationCodeFor(items[i].id),
                ),
                if (i < items.length - 1) const SizedBox(height: 12),
              ],
          ],
        );
      },
    );
  }
}
