import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/donor_donations_bloc.dart';
import '../bloc/ongs_bloc.dart';
import '../core/data_providers/donation_data_provider.dart';
import '../core/models/donation/item_donation.dart';
import '../core/models/user/ong.dart';
import '../core/theme/app_button_styles.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/whatsapp.dart';
import '../donate/item_category_ui.dart';
import '../login/register_page.dart';
import '../login_page.dart';
import 'delivery_confirmed_page.dart';
import 'widgets/item_donation_card.dart';

/// "Minhas Doações": histórico de doações de itens do doador autenticado,
/// com suporte a confirmação de entrega, edição e cancelamento de pendentes.
class DonationsPage extends StatelessWidget {
  const DonationsPage({super.key, this.onGoHome, this.requireAuth = false});

  final VoidCallback? onGoHome;
  final bool requireAuth;

  Future<void> _showConfirmation(
    BuildContext context, {
    required ItemDonation donation,
    required String ongName,
    required int ongsHelpedThisMonth,
  }) async {
    final goHome = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => DeliveryConfirmedPage(
          donation: donation,
          ongName: ongName,
          ongsHelpedThisMonth: ongsHelpedThisMonth,
        ),
      ),
    );
    if (goHome == true) onGoHome?.call();
  }

  Future<void> _cancel(BuildContext context, ItemDonation donation) async {
    final bloc = context.read<DonorDonationsBloc>();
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
    if (confirmed == true) {
      bloc.add(DonorDonationCancelRequested(donationId: donation.id));
    }
  }

  Future<void> _edit(
    BuildContext context,
    ItemDonation donation,
    Ong? ong,
  ) async {
    final bloc = context.read<DonorDonationsBloc>();
    final messenger = ScaffoldMessenger.of(context);
    final allowedCategories = (ong != null && ong.acceptedCategories.isNotEmpty)
        ? ong.acceptedCategories
        : ItemDonationCategory.values;

    final result = await showDialog<(ItemDonationCategory, String)>(
      context: context,
      builder: (context) => _EditDonationDialog(
        initialCategory: allowedCategories.contains(donation.category)
            ? donation.category
            : allowedCategories.first,
        initialDescription: donation.description,
        allowedCategories: allowedCategories,
      ),
    );

    if (result == null) return;
    final completer = Completer<bool>();
    bloc.add(
      DonorDonationUpdateRequested(
        donationId: donation.id,
        category: result.$1,
        description: result.$2,
        completer: completer,
      ),
    );

    final ok = await completer.future;
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Doação atualizada com sucesso!'
              : (bloc.state.errorMessage ?? 'Erro ao atualizar doação.'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (requireAuth) {
      return const _GuestDonationsPrompt();
    }

    final ongsById = {
      for (final ong in context.watch<OngsBloc>().state.ongs) ong.id: ong,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 20, 16, 4),
          child: Text(
            'Minhas Doações',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        Expanded(
          child: BlocBuilder<DonorDonationsBloc, DonorDonationsState>(
            builder: (context, state) {
              if (state.status == DonorDonationsStatus.loading &&
                  state.donations.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              final items = state.sortedDonations;
              if (items.isEmpty) {
                return RefreshIndicator(
                  onRefresh: () async {
                    context.read<DonorDonationsBloc>().add(
                      const DonorDonationsLoadRequested(),
                    );
                  },
                  child: ListView(
                    children: const [
                      SizedBox(height: 120),
                      Center(
                        child: Text(
                          'Você ainda não fez nenhuma doação de item.',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () async {
                  context.read<DonorDonationsBloc>().add(
                    const DonorDonationsLoadRequested(),
                  );
                },
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 16),
                  itemBuilder: (context, index) {
                    final donation = items[index];
                    final ong = ongsById[donation.ongId];
                    final ongName =
                        donation.ongSummary?.name ?? ong?.name ?? 'ONG';
                    final whatsapp =
                        donation.ongSummary?.whatsappNumber ??
                        ong?.whatsappNumber;

                    return ItemDonationCard(
                      key: ValueKey(donation.id),
                      donation: donation,
                      ongName: ongName,
                      onEdit: () => _edit(context, donation, ong),
                      onConfirmCode: (code) async {
                        final bloc = context.read<DonorDonationsBloc>();
                        final ongsBloc = context.read<OngsBloc>();
                        final completer = Completer<ConfirmDeliveryResult>();
                        bloc.add(
                          DonorDonationConfirmRequested(
                            donationId: donation.id,
                            code: code,
                            completer: completer,
                          ),
                        );
                        final confirmResult = await completer.future;
                        if (confirmResult.result ==
                                DeliveryCodeResult.confirmed &&
                            context.mounted) {
                          ongsBloc.add(const OngsLoadRequested());
                          final completed = confirmResult.donation ?? donation;
                          final helped = confirmResult.ongsHelpedThisMonth > 0
                              ? confirmResult.ongsHelpedThisMonth
                              : bloc.state.ongsHelpedInMonth(
                                  completed.completedAt ?? DateTime.now(),
                                );
                          _showConfirmation(
                            context,
                            donation: completed,
                            ongName: ongName,
                            ongsHelpedThisMonth: helped,
                          );
                        }
                        return confirmResult.result;
                      },
                      onCancel: () => _cancel(context, donation),
                      onWhatsApp: () {
                        if (whatsapp != null && whatsapp.isNotEmpty) {
                          copyWhatsAppNumber(context, whatsapp);
                        }
                      },
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _EditDonationDialog extends StatefulWidget {
  const _EditDonationDialog({
    required this.initialCategory,
    required this.initialDescription,
    required this.allowedCategories,
  });

  final ItemDonationCategory initialCategory;
  final String initialDescription;
  final List<ItemDonationCategory> allowedCategories;

  @override
  State<_EditDonationDialog> createState() => _EditDonationDialogState();
}

class _EditDonationDialogState extends State<_EditDonationDialog> {
  late ItemDonationCategory _category = widget.initialCategory;
  late final _descriptionController = TextEditingController(
    text: widget.initialDescription,
  );

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Editar doação pendente'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<ItemDonationCategory>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Categoria'),
              items: [
                for (final cat in widget.allowedCategories)
                  DropdownMenuItem(value: cat, child: Text(cat.label)),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _category = value);
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _descriptionController,
              minLines: 2,
              maxLines: 4,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Descrição dos itens',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _descriptionController.text.trim().isEmpty
              ? null
              : () =>
                    Navigator.of(context)
                        .pop((_category, _descriptionController.text.trim())),
          child: const Text('Salvar'),
        ),
      ],
    );
  }
}

class _GuestDonationsPrompt extends StatelessWidget {
  const _GuestDonationsPrompt();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 32),
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const CircleAvatar(
                radius: 32,
                backgroundColor: Color(0xFFD9F5EA),
                child: Icon(
                  Icons.volunteer_activism_outlined,
                  size: 32,
                  color: AppColors.brand,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Acompanhe suas doações',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Entre na sua conta para visualizar seu histórico pessoal de '
                'doações, editar itens pendentes e confirmar entregas com o '
                'código da ONG.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.45,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(
                    context,
                  ).push(MaterialPageRoute(builder: (_) => const LoginPage()));
                },
                style: AppButtonStyles.primary,
                child: const Text(
                  'Entrar na minha conta',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const RegisterPage()),
                  );
                },
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  foregroundColor: AppColors.brand,
                  side: const BorderSide(color: AppColors.brand),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Criar conta de Doador',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
