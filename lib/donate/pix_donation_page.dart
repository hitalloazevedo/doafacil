import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../core/models/user/ong.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/money.dart';
import '../core/widgets/app_back_bar.dart';
import 'widgets/amount_option_button.dart';

const _presetAmountsInCents = [1000, 2500, 5000, 10000];

/// Lets the donor pick an amount and shows [ong]'s Pix key to pay it. The app
/// does not record Pix donations; it only shares the key.
class PixDonationPage extends StatefulWidget {
  const PixDonationPage({super.key, required this.ong});

  final Ong ong;

  @override
  State<PixDonationPage> createState() => _PixDonationPageState();
}

class _PixDonationPageState extends State<PixDonationPage> {
  final _customAmountController = TextEditingController();
  int? _selectedPreset;

  int? get _amountInCents =>
      _selectedPreset ?? parseAmountToCents(_customAmountController.text);

  bool get _canSubmit => (_amountInCents ?? 0) > 0;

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

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => _PixGeneratedSheet(
        amountInCents: _amountInCents!,
        pixKey: widget.ong.pixKey,
      ),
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
  const _PixGeneratedSheet({required this.amountInCents, required this.pixKey});

  final int amountInCents;
  final String pixKey;

  @override
  Widget build(BuildContext context) {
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
              formatCents(amountInCents),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 16),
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
            const SizedBox(height: 8),
            const Text(
              'Muito obrigado pelo seu apoio! Abra o app do seu banco e '
              'transfira para esta chave. O DoaFácil não intermedia nem '
              'registra transações financeiras via Pix.',
              style: TextStyle(
                fontSize: 13,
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
