import 'package:flutter/material.dart';

import '../core/data/donation_repository.dart';
import '../core/models/donation.dart';
import '../core/theme/app_colors.dart';
import 'widgets/donation_history_card.dart';
import 'widgets/donation_panel_selector.dart';

class DonationsPage extends StatefulWidget {
  const DonationsPage({
    super.key,
    this.donationRepository = const DonationRepository(),
  });

  final DonationRepository donationRepository;

  @override
  State<DonationsPage> createState() => _DonationsPageState();
}

class _DonationsPageState extends State<DonationsPage> {
  late final Future<List<Donation>> _donationsFuture = widget
      .donationRepository
      .fetchDonations();

  DonationType _selectedPanel = DonationType.items;

  List<Donation> _filtered(List<Donation> donations) {
    return donations.where((d) => d.type == _selectedPanel).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: Text(
            'Minhas Doações',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: DonationPanelSelector(
            value: _selectedPanel,
            onChanged: (panel) => setState(() => _selectedPanel = panel),
          ),
        ),
        Expanded(
          child: FutureBuilder<List<Donation>>(
            future: _donationsFuture,
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final results = _filtered(snapshot.data!);

              if (results.isEmpty) {
                return Center(
                  child: Text(
                    _selectedPanel == DonationType.items
                        ? 'Nenhuma doação de itens encontrada.'
                        : 'Nenhuma doação em dinheiro encontrada.',
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                itemCount: results.length,
                separatorBuilder: (_, _) => const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  final donation = results[index];
                  return DonationHistoryCard(
                    donation: donation,
                    onConfirm: (_) {
                      // TODO: confirmar coleta com código da ONG
                    },
                    onWhatsApp: () {
                      // TODO: abrir WhatsApp da ONG
                    },
                    onCancel: () {
                      // TODO: cancelar doação
                    },
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
