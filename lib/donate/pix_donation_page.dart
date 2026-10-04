import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/data/donation_repository.dart';
import '../core/models/donation/monetary_donation.dart';
import '../core/models/user/ong.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/money.dart';
import '../core/widgets/app_back_bar.dart';
import 'widgets/amount_option_button.dart';

const _presetAmountsInCents = [1000, 2500, 5000, 10000];

/// Form to create a [MonetaryDonation] paid by Pix. With an [ong] the donation
/// goes to it; without one this is an open donation.
class PixDonationPage extends StatefulWidget {
  const PixDonationPage({super.key, this.ong, this.repository});

  final Ong? ong;
  final DonationRepository? repository;

  @override
  State<PixDonationPage> createState() => _PixDonationPageState();
}

class _PixDonationPageState extends State<PixDonationPage> {
  final _customAmountController = TextEditingController();
  int? _selectedPreset;
  bool _submitting = false;

  DonationRepository get _repository =>
      widget.repository ?? DonationRepository.shared;

  int? get _amountInCents =>
      _selectedPreset ?? parseAmountToCents(_customAmountController.text);

  bool get _canSubmit => !_submitting && (_amountInCents ?? 0) > 0;

  @override
  void dispose() {
    _customAmountController.dispose();
    super.dispose();
  }

  void _selectPreset(int amountInCents) {
    _customAmountController.clear();
    setState(() => _selectedPreset = amountInCents);
  }

  Future<void> _generatePix() async {
    final navigator = Navigator.of(context);
    setState(() => _submitting = true);

    final donation = await _repository.createMonetaryDonation(
      ong: widget.ong,
      amountInCents: _amountInCents!,
    );

    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => _PixGeneratedSheet(donation: donation),
    );
    navigator.pop();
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
                'Apoie com uma Doação',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 8),
              const Text(
                'Sua contribuição ajuda a manter nossos projetos ativos. '
                'Escolha um valor abaixo.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.4,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Selecione o valor',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    GridView.count(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 2.9,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        for (final amount in _presetAmountsInCents)
                          AmountOptionButton(
                            amountInCents: amount,
                            selected: amount == _selectedPreset,
                            onTap: () => _selectPreset(amount),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Ou insira outro valor',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _customAmountController,
                      onChanged: (_) => setState(() => _selectedPreset = null),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'^\d*[,.]?\d{0,2}'),
                        ),
                      ],
                      decoration: const InputDecoration(
                        prefixText: 'R\$  ',
                        hintText: '0,00',
                        filled: true,
                        fillColor: AppColors.surface,
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: _canSubmit ? _generatePix : null,
                      icon: const Icon(Icons.qr_code_2),
                      label: const Text('Gerar PIX'),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        backgroundColor: AppColors.navSelectedForeground,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: AppColors.navSelectedForeground
                            .withValues(alpha: 0.5),
                        disabledForegroundColor: Colors.white,
                        textStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PixGeneratedSheet extends StatelessWidget {
  const _PixGeneratedSheet({required this.donation});

  final MonetaryDonation donation;

  @override
  Widget build(BuildContext context) {
    final pixKey = donation.pixKey;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'PIX gerado',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              formatCents(donation.amountInCents),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 16),
            if (pixKey != null) ...[
              const Text(
                'Chave Pix da ONG',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: SelectableText(
                      pixKey,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Copiar chave',
                    icon: const Icon(Icons.copy_outlined),
                    onPressed: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      await Clipboard.setData(ClipboardData(text: pixKey));
                      messenger.showSnackBar(
                        const SnackBar(content: Text('Chave Pix copiada')),
                      );
                    },
                  ),
                ],
              ),
            ] else
              const Text(
                'Sua doação em aberto foi registrada. A chave Pix será '
                'informada quando uma ONG for atribuída.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.4,
                  color: AppColors.textSecondary,
                ),
              ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Concluir'),
            ),
          ],
        ),
      ),
    );
  }
}
