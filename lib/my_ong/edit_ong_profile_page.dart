import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/auth_bloc.dart';
import '../bloc/cep_bloc.dart';
import '../bloc/my_ong_bloc.dart';
import '../bloc/ongs_bloc.dart';
import '../core/models/donation/item_donation.dart';
import '../core/models/shared/address.dart';
import '../core/models/shared/cause.dart';
import '../core/models/shared/pix_key_type.dart';
import '../core/models/user/ong.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/cause_cover_images.dart';
import '../core/theme/cause_ui.dart';
import '../core/theme/pix_key_type_ui.dart';
import '../core/utils/validators.dart';
import '../core/widgets/app_back_bar.dart';
import '../donate/item_category_ui.dart';
import '../login/widgets/address_form_section.dart';
import '../login/widgets/email_field.dart';
import '../login/widgets/labeled_form_field.dart';
import 'widgets/category_toggle_chip.dart';
import 'widgets/locked_field.dart';
import 'widgets/ong_profile_photo.dart';

class EditOngProfilePage extends StatefulWidget {
  const EditOngProfilePage({super.key, required this.ong});

  final Ong ong;

  @override
  State<EditOngProfilePage> createState() => _EditOngProfilePageState();
}

class _EditOngProfilePageState extends State<EditOngProfilePage> {
  final _formKey = GlobalKey<FormState>();

  late final _emailController = TextEditingController(text: widget.ong.email);
  late final _descriptionController = TextEditingController(
    text: widget.ong.description,
  );
  late final _coverController = TextEditingController(
    text: widget.ong.coverImageUrl,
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
  late PixKeyType _pixKeyType = widget.ong.pixKeyType;
  late final Set<Cause> _causes = {...widget.ong.causes};
  late final Set<ItemDonationCategory> _categories = {
    ...widget.ong.acceptedCategories,
  };

  @override
  void dispose() {
    _emailController.dispose();
    _descriptionController.dispose();
    _coverController.dispose();
    _streetController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _zipController.dispose();
    _whatsappController.dispose();
    _pixController.dispose();
    super.dispose();
  }

  Future<void> _changePhotoDialog() async {
    final tempController = TextEditingController(text: _coverController.text);
    final chosen = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Foto de capa da ONG'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: tempController,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                  labelText: 'URL da imagem',
                  hintText: 'https://...',
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Ou escolha uma foto sugerida por causa:',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final cause in Cause.values)
                    ActionChip(
                      label: Text(cause.label),
                      onPressed: () {
                        tempController.text = defaultCoverImageForCause(cause);
                      },
                    ),
                ],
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
            onPressed: () =>
                Navigator.of(context).pop(tempController.text.trim()),
            child: const Text('Aplicar'),
          ),
        ],
      ),
    );
    tempController.dispose();
    if (chosen != null && chosen.isNotEmpty) {
      setState(() => _coverController.text = chosen);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_categories.isEmpty || _causes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Selecione ao menos uma causa e uma categoria de item aceita.',
          ),
        ),
      );
      return;
    }

    final myOngBloc = context.read<MyOngBloc>();
    final authBloc = context.read<AuthBloc>();
    final ongsBloc = context.read<OngsBloc>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    final completer = Completer<Ong?>();
    myOngBloc.add(
      MyOngProfileUpdateRequested(
        email: _emailController.text.trim(),
        description: _descriptionController.text.trim(),
        coverImageUrl: _coverController.text.trim(),
        address: Address(
          street: _streetController.text.trim(),
          city: _cityController.text.trim(),
          state: _stateController.text.trim().toUpperCase(),
          zipCode: _zipController.text.trim(),
        ),
        whatsappNumber: _whatsappController.text.trim(),
        causes: _causes.toList(),
        acceptedCategories: _categories.toList(),
        pixKey: _pixController.text.trim(),
        pixKeyType: _pixKeyType,
        completer: completer,
      ),
    );

    final updated = await completer.future;
    if (!mounted) return;

    if (updated == null) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            myOngBloc.state.errorMessage ?? 'Não foi possível salvar o perfil.',
          ),
        ),
      );
      return;
    }

    authBloc.add(AuthOngSessionSynced(updated));
    ongsBloc.add(const OngsLoadRequested());
    messenger.showSnackBar(
      const SnackBar(content: Text('Alterações salvas com sucesso.')),
    );
    navigator.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final ong = widget.ong;
    final isSaving = context.watch<MyOngBloc>().state.isSaving;

    return BlocProvider(
      create: (_) => CepBloc(),
      child: Scaffold(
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
                  fontSize: 18,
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
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: OngProfilePhoto(
                        imageUrl: _coverController.text,
                        name: ong.name,
                        onChangePhoto: _changePhotoDialog,
                      ),
                    ),
                    const SizedBox(height: 8),
                    LockedField(
                      label: 'Nome da ONG',
                      value: ong.name,
                      helper: 'O nome da ONG não pode ser alterado por motivos de segurança.',
                    ),
                    const SizedBox(height: 16),
                    EmailField(controller: _emailController),
                    const SizedBox(height: 16),
                    LabeledFormField(
                      label: 'Descrição',
                      field: TextFormField(
                        controller: _descriptionController,
                        maxLines: 4,
                        validator: (v) => AppValidators.requiredField(
                          v,
                          'Informe a descrição',
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    AddressFormSection(
                      zipController: _zipController,
                      streetController: _streetController,
                      cityController: _cityController,
                      stateController: _stateController,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Causas Apoiadas',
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
                        for (final cause in Cause.values)
                          CategoryToggleChip(
                            label: cause.label,
                            selected: _causes.contains(cause),
                            onTap: () => setState(() {
                              if (_causes.contains(cause) &&
                                  _causes.length > 1) {
                                _causes.remove(cause);
                              } else {
                                _causes.add(cause);
                              }
                            }),
                          ),
                      ],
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
                              if (_categories.contains(category) &&
                                  _categories.length > 1) {
                                _categories.remove(category);
                              } else {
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
                        validator: (v) => AppValidators.requiredField(
                          v,
                          'Informe o WhatsApp',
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
                      label: 'Tipo da Chave PIX',
                      field: DropdownButtonFormField<PixKeyType>(
                        initialValue: _pixKeyType,
                        items: [
                          for (final t in PixKeyType.values)
                            DropdownMenuItem(value: t, child: Text(t.label)),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _pixKeyType = value);
                          }
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                    LabeledFormField(
                      label: 'Chave PIX',
                      field: TextFormField(
                        controller: _pixController,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.payments_outlined),
                        ),
                        validator: (v) => AppValidators.requiredField(
                          v,
                          'Informe a chave Pix',
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Divider(color: AppColors.border),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: isSaving ? null : _save,
                      icon: const Icon(Icons.save_outlined, size: 18),
                      label: Text(
                        isSaving ? 'Salvando...' : 'Salvar Alterações',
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
      ),
    );
  }
}
