import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/data/donation_repository.dart';
import '../core/data/ong_repository.dart';
import '../core/models/donation/item_donation.dart';
import '../core/models/user/ong.dart';
import '../core/theme/app_colors.dart';
import 'delivery_confirmed_page.dart';
import 'widgets/item_donation_card.dart';

/// "Minhas Doações": the donor's item donation history. Pix donations are not
/// tracked, so there is nothing else to list.
class DonationsPage extends StatefulWidget {
  const DonationsPage({
    super.key,
    this.donationRepository,
    this.ongRepository,
    this.onGoHome,
  });

  final DonationRepository? donationRepository;
  final OngRepository? ongRepository;

  /// Called when the donor leaves the delivery confirmation to go to the home
  /// tab.
  final VoidCallback? onGoHome;

  @override
  State<DonationsPage> createState() => _DonationsPageState();
}

class _DonationsPageState extends State<DonationsPage> {
  late final DonationRepository _donations =
      widget.donationRepository ?? DonationRepository.shared;

  late final Future<Map<String, Ong>> _ongsById =
      (widget.ongRepository ?? OngRepository.shared).fetchOngs().then(
        (ongs) => {for (final ong in ongs) ong.id: ong},
      );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 20, 16, 4),
          child: Text(
            'Minhas Doações',
            style: TextStyle(fontSize: 18, color: AppColors.textPrimary),
          ),
        ),
        Expanded(
          child: _ItemDonationsTab(
            donations: _donations,
            ongsById: _ongsById,
            onGoHome: widget.onGoHome,
          ),
        ),
      ],
    );
  }
}

class _ItemDonationsTab extends StatelessWidget {
  const _ItemDonationsTab({
    required this.donations,
    required this.ongsById,
    required this.onGoHome,
  });

  final DonationRepository donations;
  final Future<Map<String, Ong>> ongsById;
  final VoidCallback? onGoHome;

  Future<void> _showConfirmation(
    BuildContext context,
    String donationId,
    Map<String, Ong> ongs,
  ) async {
    final completed = donations.itemDonations.firstWhere(
      (d) => d.id == donationId,
    );
    final goHome = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => DeliveryConfirmedPage(
          donation: completed,
          ongName: ongs[completed.ongId]?.name ?? 'ONG',
          ongsHelpedThisMonth: donations.ongsHelpedInMonth(
            completed.completedAt ?? DateTime.now(),
          ),
        ),
      ),
    );
    if (goHome == true) onGoHome?.call();
  }

  Future<void> _cancel(BuildContext context, ItemDonation donation) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancelar doação?'),
        content: const Text('Esta ação não pode ser desfeita.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Voltar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Cancelar doação'),
          ),
        ],
      ),
    );
    if (confirmed == true) await donations.cancelItemDonation(donation.id);
  }

  Future<void> _copyWhatsApp(BuildContext context, Ong? ong) async {
    final messenger = ScaffoldMessenger.of(context);
    final number = ong?.whatsappNumber;
    if (number == null) return;

    // TODO: abrir o WhatsApp direto quando houver suporte a links externos
    await Clipboard.setData(ClipboardData(text: number));
    messenger.showSnackBar(
      SnackBar(content: Text('WhatsApp da ONG copiado: $number')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, Ong>>(
      future: ongsById,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final ongs = snapshot.data!;

        return ListenableBuilder(
          listenable: donations,
          builder: (context, _) {
            final items = [...donations.itemDonations]
              ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

            if (items.isEmpty) {
              return const Center(
                child: Text(
                  'Você ainda não fez nenhuma doação de item.',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final donation = items[index];
                final ong = ongs[donation.ongId];
                return ItemDonationCard(
                  key: ValueKey(donation.id),
                  donation: donation,
                  ongName: ong?.name ?? 'ONG',
                  onConfirmCode: (code) async {
                    final result = await donations.confirmDelivery(
                      donation.id,
                      code,
                    );
                    if (result == DeliveryCodeResult.confirmed &&
                        context.mounted) {
                      _showConfirmation(context, donation.id, ongs);
                    }
                    return result;
                  },
                  onCancel: () => _cancel(context, donation),
                  onWhatsApp: () => _copyWhatsApp(context, ong),
                );
              },
            );
          },
        );
      },
    );
  }
}
