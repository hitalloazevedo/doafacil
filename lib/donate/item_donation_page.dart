import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/donor_donations_bloc.dart';
import '../core/models/donation/item_donation.dart';
import '../core/models/user/ong.dart';
import '../core/theme/app_button_styles.dart';
import '../core/theme/app_colors.dart';
import '../core/widgets/app_back_bar.dart';
import 'item_donation_registered_page.dart';
import 'widgets/category_option_card.dart';
import 'widgets/donation_tip_card.dart';

/// Form to create an [ItemDonation] for [ong], offering only the categories
/// it accepts.
class ItemDonationPage extends StatefulWidget {
  const ItemDonationPage({super.key, required this.ong});

  final Ong ong;

  @override
  State<ItemDonationPage> createState() => _ItemDonationPageState();
}

class _ItemDonationPageState extends State<ItemDonationPage> {
  final _descriptionController = TextEditingController();
  ItemDonationCategory? _selectedCategory;
  bool _submitting = false;

  bool get _canSubmit =>
      !_submitting &&
      _selectedCategory != null &&
      _descriptionController.text.trim().isNotEmpty;

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final bloc = context.read<DonorDonationsBloc>();
    setState(() => _submitting = true);

    final completer = Completer<ItemDonation?>();
    bloc.add(
      DonorDonationCreateRequested(
        ongId: widget.ong.id,
        category: _selectedCategory!,
        description: _descriptionController.text.trim(),
        completer: completer,
      ),
    );

    final donation = await completer.future;
    if (!mounted) return;

    if (donation == null) {
      setState(() => _submitting = false);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            bloc.state.errorMessage ?? 'Não foi possível registrar a doação.',
          ),
        ),
      );
      return;
    }

    final nextTab = await navigator.push<int>(
      MaterialPageRoute(
        builder: (_) =>
            ItemDonationRegisteredPage(donation: donation, ong: widget.ong),
      ),
    );
    navigator.pop(nextTab);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: const AppBackBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'O que você deseja doar?',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Selecione a categoria e descreva os itens. Mostraremos '
                'apenas categorias aceitas pela ONG selecionada.',
                style: TextStyle(
                  fontSize: 15,
                  height: 1.4,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 28),
              const _SectionTitle('Categoria do Item'),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 2.1,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  for (final category in widget.ong.acceptedCategories)
                    CategoryOptionCard(
                      category: category,
                      selected: category == _selectedCategory,
                      onTap: () => setState(() => _selectedCategory = category),
                    ),
                ],
              ),
              const SizedBox(height: 28),
              const _SectionTitle('Descrição dos Itens'),
              const SizedBox(height: 12),
              TextField(
                controller: _descriptionController,
                onChanged: (_) => setState(() {}),
                minLines: 4,
                maxLines: 6,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: 'Ex: 3 pacotes de arroz 5kg, 2 garrafas de óleo...',
                  filled: true,
                  fillColor: AppColors.surface,
                ),
              ),
              const SizedBox(height: 24),
              const DonationTipCard(),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _canSubmit ? _confirm : null,
                style: AppButtonStyles.primary,
                child: Text(
                  _submitting ? 'Registrando...' : 'Confirmar Doação',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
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
