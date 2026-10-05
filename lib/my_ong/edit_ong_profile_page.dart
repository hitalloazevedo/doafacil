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
import 'widgets/locked_field.dart';
import 'widgets/ong_profile_photo.dart';

class EditOngProfilePage extends StatefulWidget {
  const EditOngProfilePage({super.key, required this.ong, this.ongRepository});

  final Ong ong;
  final OngRepository? ongRepository;

  @override
  State<EditOngProfilePage> createState() => _EditOngProfilePageState();
}

class _EditOngProfilePageState extends State<EditOngProfilePage> {
  final _formKey = GlobalKey<FormState>();

  late final _emailController = TextEditingController(text: widget.ong.email);
  late final _descriptionController = TextEditingController(
    text: widget.ong.description,
  );
  late final _streetController = TextEditingController(
    text: widget.ong.address.street,
  );
  late final _cityController = TextEditingController(
    text: widget.ong.address.city,
  );
  late final _stateController = TextEditingController(
    text: widget.ong.address.state,
  );
  late final _zipController = TextEditingController(
    text: widget.ong.address.zipCode,
  );
  late final _whatsappController = TextEditingController(
    text: widget.ong.whatsappNumber,
  );
  late final _pixController = TextEditingController(text: widget.ong.pixKey);
  late final Set<ItemDonationCategory> _categories = {
    ...widget.ong.acceptedCategories,
  };

  bool _saving = false;

  OngRepository get _repository => widget.ongRepository ?? OngRepository.shared;

  @override
  void dispose() {
    _emailController.dispose();
    _descriptionController.dispose();
    _streetController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _zipController.dispose();
    _whatsappController.dispose();
    _pixController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);

    final ok = await _repository.updateProfile(
      widget.ong.id,
      email: _emailController.text.trim(),
      description: _descriptionController.text.trim(),
      address: Address(
        street: _streetController.text.trim(),
        city: _cityController.text.trim(),
        state: _stateController.text.trim(),
        zipCode: _zipController.text.trim(),
      ),
      whatsappNumber: _whatsappController.text.trim(),
      pixKey: _pixController.text.trim(),
      acceptedCategories: _categories.toList(),
    );

    if (!mounted) return;

    if (!ok) {
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível salvar o perfil.')),
      );
      return;
    }

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Alterações salvas.')));
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final ong = widget.ong;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: const AppBackBar(),
      body: Form(
        key: _formKey,
        child: ListView(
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
                    child: OngProfilePhoto(
                      imageUrl: ong.coverImageUrl,
                      name: ong.name,
                      onChangePhoto: () {
                        // TODO: alterar foto da ONG
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  LockedField(
                    label: 'Nome da ONG',
                    value: ong.name,
                    helper: 'O nome da ONG não pode ser alterado por motivos de segurança.',
                  ),
                  const SizedBox(height: 16),
                  LabeledFormField(
                    label: 'E-mail da ONG',
                    field: TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                    ),
                  ),
                  const SizedBox(height: 16),
                  LabeledFormField(
                    label: 'Descrição',
                    field: TextFormField(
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
                    label: 'Rua / número',
                    field: TextFormField(controller: _streetController),
                  ),
                  const SizedBox(height: 16),
                  LabeledFormField(
                    label: 'Cidade',
                    field: TextFormField(controller: _cityController),
                  ),
                  const SizedBox(height: 16),
                  LabeledFormField(
                    label: 'Estado',
                    field: TextFormField(controller: _stateController),
                  ),
                  const SizedBox(height: 16),
                  LabeledFormField(
                    label: 'CEP',
                    field: TextFormField(controller: _zipController),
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
                    field: TextFormField(
                      controller: _whatsappController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  LockedField(
                    label: 'CNPJ',
                    value: ong.taxID,
                    icon: Icons.badge_outlined,
                    highlighted: false,
                  ),
                  const SizedBox(height: 16),
                  LabeledFormField(
                    label: 'Chave PIX',
                    field: TextFormField(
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
      ),
    );
  }
}
