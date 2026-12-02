import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/auth_bloc.dart';
import '../bloc/cep_bloc.dart';
import '../core/models/donation/item_donation.dart';
import '../core/models/shared/address.dart';
import '../core/models/shared/cause.dart';
import '../core/models/shared/pix_key_type.dart';
import '../core/theme/app_button_styles.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/cause_cover_images.dart';
import '../core/theme/cause_ui.dart';
import '../core/theme/pix_key_type_ui.dart';
import '../core/utils/validators.dart';
import '../core/widgets/app_back_bar.dart';
import '../donate/item_category_ui.dart';
import '../my_ong/widgets/category_toggle_chip.dart';
import 'widgets/address_form_section.dart';
import 'widgets/email_field.dart';
import 'widgets/labeled_form_field.dart';
import 'widgets/password_field.dart';

enum _RegisterRole { donor, ong }

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  _RegisterRole _role = _RegisterRole.donor;

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _whatsappController = TextEditingController();
  final _zipController = TextEditingController();
  final _streetController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();

  // Donor fields
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();

  // ONG fields
  final _ongNameController = TextEditingController();
  final _taxIdController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _coverImageController = TextEditingController(
    text: defaultCoverImageForCause(Cause.hunger),
  );
  final _pixKeyController = TextEditingController();
  PixKeyType _pixKeyType = PixKeyType.cnpj;
  final Set<Cause> _selectedCauses = {Cause.hunger};
  final Set<ItemDonationCategory> _selectedCategories = {
    ItemDonationCategory.food,
  };
  bool _customCoverEdited = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _whatsappController.dispose();
    _zipController.dispose();
    _streetController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _ongNameController.dispose();
    _taxIdController.dispose();
    _descriptionController.dispose();
    _coverImageController.dispose();
    _pixKeyController.dispose();
    super.dispose();
  }

  void _toggleCause(Cause cause) {
    setState(() {
      if (_selectedCauses.contains(cause) && _selectedCauses.length > 1) {
        _selectedCauses.remove(cause);
      } else {
        _selectedCauses.add(cause);
      }
      if (!_customCoverEdited && _selectedCauses.isNotEmpty) {
        _coverImageController.text = defaultCoverImageForCause(
          _selectedCauses.first,
        );
      }
    });
  }

  void _toggleCategory(ItemDonationCategory category) {
    setState(() {
      if (_selectedCategories.contains(category) &&
          _selectedCategories.length > 1) {
        _selectedCategories.remove(category);
      } else {
        _selectedCategories.add(category);
      }
    });
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final address = Address(
      street: _streetController.text.trim(),
      city: _cityController.text.trim(),
      state: _stateController.text.trim().toUpperCase(),
      zipCode: _zipController.text.trim(),
    );

    final authBloc = context.read<AuthBloc>();
    if (_role == _RegisterRole.donor) {
      authBloc.add(
        AuthRegisterDonorSubmitted(
          email: _emailController.text,
          password: _passwordController.text,
          firstName: _firstNameController.text,
          lastName: _lastNameController.text,
          whatsappNumber: _whatsappController.text,
          address: address,
        ),
      );
    } else {
      final coverUrl = _coverImageController.text.trim().isEmpty
          ? defaultCoverImageForCause(_selectedCauses.first)
          : _coverImageController.text.trim();
      authBloc.add(
        AuthRegisterOngSubmitted(
          email: _emailController.text,
          password: _passwordController.text,
          name: _ongNameController.text,
          taxID: _taxIdController.text,
          address: address,
          whatsappNumber: _whatsappController.text,
          description: _descriptionController.text,
          coverImageUrl: coverUrl,
          causes: _selectedCauses.toList(),
          acceptedCategories: _selectedCategories.toList(),
          pixKey: _pixKeyController.text,
          pixKeyType: _pixKeyType,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CepBloc(),
      child: BlocConsumer<AuthBloc, AuthState>(
        listenWhen: (previous, current) =>
            previous.status != current.status ||
            previous.errorMessage != current.errorMessage,
        listener: (context, state) {
          if (state.status == AuthStatus.authenticated) {
            Navigator.of(context).pop(true);
          } else if (state.status == AuthStatus.failure &&
              state.errorMessage != null) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.errorMessage!)));
          }
        },
        builder: (context, authState) {
          final isLoading = authState.status == AuthStatus.loading;

          return Scaffold(
            backgroundColor: AppColors.scaffoldBackground,
            appBar: const AppBackBar(),
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Criar Conta no DoaFácil',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Escolha seu perfil para começar a transformar vidas.',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 20),
                        SegmentedButton<_RegisterRole>(
                          segments: const [
                            ButtonSegment(
                              value: _RegisterRole.donor,
                              icon: Icon(Icons.volunteer_activism_outlined),
                              label: Text('Sou Doador'),
                            ),
                            ButtonSegment(
                              value: _RegisterRole.ong,
                              icon: Icon(Icons.storefront_outlined),
                              label: Text('Sou ONG'),
                            ),
                          ],
                          selected: {_role},
                          onSelectionChanged: (selection) {
                            setState(() => _role = selection.first);
                          },
                        ),
                        const SizedBox(height: 20),
                        if (_role == _RegisterRole.donor) ...[
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: LabeledFormField(
                                  label: 'Nome',
                                  field: TextFormField(
                                    controller: _firstNameController,
                                    decoration: const InputDecoration(
                                      hintText: 'Maria',
                                    ),
                                    validator: (v) =>
                                        AppValidators.requiredField(
                                          v,
                                          'Informe seu nome',
                                        ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: LabeledFormField(
                                  label: 'Sobrenome',
                                  field: TextFormField(
                                    controller: _lastNameController,
                                    decoration: const InputDecoration(
                                      hintText: 'Silva',
                                    ),
                                    validator: (v) =>
                                        AppValidators.requiredField(
                                          v,
                                          'Informe o sobrenome',
                                        ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                        ] else ...[
                          LabeledFormField(
                            label: 'Nome da ONG',
                            field: TextFormField(
                              controller: _ongNameController,
                              decoration: const InputDecoration(
                                hintText: 'Ex: Cozinha Solidária Campinas',
                              ),
                              validator: (v) => AppValidators.requiredField(
                                v,
                                'Informe o nome da ONG',
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          LabeledFormField(
                            label: 'CNPJ',
                            field: TextFormField(
                              controller: _taxIdController,
                              decoration: const InputDecoration(
                                hintText: '00.000.000/0001-00',
                              ),
                              validator: (v) => AppValidators.requiredField(
                                v,
                                'Informe o CNPJ',
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                        EmailField(controller: _emailController),
                        const SizedBox(height: 16),
                        PasswordField(controller: _passwordController),
                        const SizedBox(height: 16),
                        LabeledFormField(
                          label: 'WhatsApp',
                          field: TextFormField(
                            controller: _whatsappController,
                            keyboardType: TextInputType.phone,
                            decoration: const InputDecoration(
                              hintText: '+5519999990000',
                              prefixIcon: Icon(Icons.phone_outlined),
                            ),
                            validator: (v) => AppValidators.requiredField(
                              v,
                              'Informe o WhatsApp',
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
                        if (_role == _RegisterRole.ong) ...[
                          const SizedBox(height: 20),
                          LabeledFormField(
                            label: 'Descrição da ONG',
                            field: TextFormField(
                              controller: _descriptionController,
                              maxLines: 3,
                              decoration: const InputDecoration(
                                hintText: 'Conte a missão da ONG e quem ela atende...',
                              ),
                              validator: (v) => AppValidators.requiredField(
                                v,
                                'Informe uma descrição',
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Causas Apoiadas',
                            style: TextStyle(
                              fontSize: 14,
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
                                  selected: _selectedCauses.contains(cause),
                                  onTap: () => _toggleCause(cause),
                                ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Categorias de Itens Aceitas',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final cat in ItemDonationCategory.values)
                                CategoryToggleChip(
                                  label: cat.label,
                                  selected: _selectedCategories.contains(cat),
                                  onTap: () => _toggleCategory(cat),
                                ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          LabeledFormField(
                            label: 'Tipo de Chave Pix',
                            field: DropdownButtonFormField<PixKeyType>(
                              initialValue: _pixKeyType,
                              items: [
                                for (final type in PixKeyType.values)
                                  DropdownMenuItem(
                                    value: type,
                                    child: Text(type.label),
                                  ),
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
                            label: 'Chave Pix da ONG',
                            field: TextFormField(
                              controller: _pixKeyController,
                              decoration: const InputDecoration(
                                hintText: 'CNPJ, e-mail, celular ou aleatória',
                              ),
                              validator: (v) => AppValidators.requiredField(
                                v,
                                'Informe a chave Pix',
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          LabeledFormField(
                            label: 'URL da Foto de Capa',
                            field: TextFormField(
                              controller: _coverImageController,
                              keyboardType: TextInputType.url,
                              onChanged: (_) => _customCoverEdited = true,
                              decoration: const InputDecoration(
                                hintText: 'https://...',
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 28),
                        ElevatedButton(
                          onPressed: isLoading ? null : _submit,
                          style: AppButtonStyles.primary,
                          child: Text(
                            isLoading ? 'Cadastrando...' : 'Concluir Cadastro',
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
              ),
            ),
          );
        },
      ),
    );
  }
}
