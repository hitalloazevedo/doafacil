import 'package:flutter/material.dart';

import '../core/data/ong_repository.dart';
import '../core/models/donation/item_donation.dart';
import '../core/models/shared/address.dart';
import '../core/models/user/ong.dart';
import '../core/theme/app_colors.dart';
import '../core/widgets/app_back_bar.dart';
import '../donate/item_category_ui.dart';
import '../login/widgets/labeled_form_field.dart';
import 'widgets/category_toggle_chip.dart';

class EditOngProfilePage extends StatefulWidget {
  const EditOngProfilePage({
    super.key,
    required this.ong,
    this.ongRepository,
  });

  final Ong ong;
  final OngRepository? ongRepository;

  @override
  State<EditOngProfilePage> createState() => _EditOngProfilePageState();
}

class _EditOngProfilePageState extends State<EditOngProfilePage> {
  late final _emailController = TextEditingController(text: widget.ong.email);
  late final _descriptionController = TextEditingController(
    text: widget.ong.description,
  );
  late final _addressController = TextEditingController(
    text:
        '${widget.ong.address.street}, ${widget.ong.address.city} - ${widget.ong.address.state}',
  );
  late final _whatsappController = TextEditingController(
    text: widget.ong.whatsappNumber,
  );
  late final _pixController = TextEditingController(text: widget.ong.pixKey);
  late final Set<ItemDonationCategory> _categories = {
    ...widget.ong.acceptedCategories,
  };

  bool _saving = false;

  OngRepository get _repository =>
      widget.ongRepository ?? OngRepository.shared;

  @override
  void dispose() {
    _emailController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    _whatsappController.dispose();
    _pixController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final address = Address(
      street: _addressController.text.trim(),
      city: widget.ong.address.city,
      state: widget.ong.address.state,
      zipCode: widget.ong.address.zipCode,
    );
    await _repository.updateProfile(
      widget.ong.id,
      email: _emailController.text.trim(),
      description: _descriptionController.text.trim(),
      address: address,
      whatsappNumber: _whatsappController.text.trim(),
      pixKey: _pixController.text.trim(),
      acceptedCategories: _categories.toList(),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Alterações salvas.')),
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final ong = widget.ong;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: const AppBackBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
        children: [
          const Text(
            'Editar Perfil',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Mantenha as informações da sua ONG atualizadas para facilitar as doações.',
            style: TextStyle(
              fontSize: 14,
              height: 1.4,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.border.withValues(alpha: 0.3),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.textPrimary.withValues(alpha: 0.05),
                  blurRadius: 6,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Column(
                    children: [
                      ClipOval(
                        child: SizedBox(
                          width: 96,
                          height: 96,
                          child: Image.network(
                            ong.coverImageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => ColoredBox(
                              color: AppColors.border,
                              child: Center(
                                child: Text(
                                  ong.name.characters.first.toUpperCase(),
                                  style: const TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.brand,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () {
                          // TODO: alterar foto da ONG
                        },
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.brand,
                        ),
                        child: const Text(
                          'Alterar Foto',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Nome da ONG',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF4FF),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppColors.border.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.lock_outline,
                        size: 18,
                        color: AppColors.textTertiary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          ong.name,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'O nome da ONG não pode ser alterado por motivos de segurança.',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textTertiary,
                  ),
                ),
                const SizedBox(height: 16),
                LabeledFormField(
                  label: 'E-mail da ONG',
                  field: TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                  ),
                ),
                const SizedBox(height: 16),
                LabeledFormField(
                  label: 'Descrição',
                  field: TextField(
                    controller: _descriptionController,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      hintText:
                          'Descreva a missão e o trabalho da sua ONG...',
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                LabeledFormField(
                  label: 'Endereço da Sede',
                  field: TextField(controller: _addressController),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Categorias de Doação Aceitas',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final category in ItemDonationCategory.values)
                      CategoryToggleChip(
                        label: category.label,
                        selected: _categories.contains(category),
                        onTap: () => setState(() {
                          if (!_categories.remove(category)) {
                            _categories.add(category);
                          }
                        }),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                LabeledFormField(
                  label: 'Contato / WhatsApp',
                  field: TextField(
                    controller: _whatsappController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'CNPJ',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.badge_outlined,
                        size: 20,
                        color: AppColors.textTertiary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          ong.taxID,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                LabeledFormField(
                  label: 'Chave PIX',
                  field: TextField(
                    controller: _pixController,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.payments_outlined),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const Divider(color: AppColors.border),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: const Icon(Icons.save_outlined, size: 18),
                  label: Text(
                    _saving ? 'Salvando...' : 'Salvar Alterações',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.navSelectedForeground,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
