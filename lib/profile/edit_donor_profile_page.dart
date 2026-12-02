import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/auth_bloc.dart';
import '../bloc/cep_bloc.dart';
import '../core/models/shared/address.dart';
import '../core/models/user/donor.dart';
import '../core/theme/app_button_styles.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/validators.dart';
import '../core/widgets/app_back_bar.dart';
import '../login/widgets/address_form_section.dart';
import '../login/widgets/email_field.dart';
import '../login/widgets/labeled_form_field.dart';

class EditDonorProfilePage extends StatefulWidget {
  const EditDonorProfilePage({super.key, required this.donor});

  final Donor donor;

  @override
  State<EditDonorProfilePage> createState() => _EditDonorProfilePageState();
}

class _EditDonorProfilePageState extends State<EditDonorProfilePage> {
  final _formKey = GlobalKey<FormState>();

  late final _firstNameController = TextEditingController(
    text: widget.donor.firstName,
  );
  late final _lastNameController = TextEditingController(
    text: widget.donor.lastName,
  );
  late final _emailController = TextEditingController(text: widget.donor.email);
  late final _whatsappController = TextEditingController(
    text: widget.donor.whatsappNumber,
  );
  late final _zipController = TextEditingController(
    text: widget.donor.address.zipCode,
  );
  late final _streetController = TextEditingController(
    text: widget.donor.address.street,
  );
  late final _cityController = TextEditingController(
    text: widget.donor.address.city,
  );
  late final _stateController = TextEditingController(
    text: widget.donor.address.state,
  );

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _whatsappController.dispose();
    _zipController.dispose();
    _streetController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthBloc>().add(
      AuthDonorProfileUpdateSubmitted(
        email: _emailController.text,
        firstName: _firstNameController.text,
        lastName: _lastNameController.text,
        whatsappNumber: _whatsappController.text,
        address: Address(
          street: _streetController.text.trim(),
          city: _cityController.text.trim(),
          state: _stateController.text.trim().toUpperCase(),
          zipCode: _zipController.text.trim(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CepBloc(),
      child: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state.profileSaved) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Perfil atualizado com sucesso!')),
            );
            Navigator.of(context).pop(true);
          } else if (!state.isUpdatingProfile && state.errorMessage != null) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.errorMessage!)));
          }
        },
        builder: (context, state) {
          return Scaffold(
            backgroundColor: AppColors.scaffoldBackground,
            appBar: const AppBackBar(),
            body: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
                children: [
                  const Text(
                    'Editar Meus Dados',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: LabeledFormField(
                                label: 'Nome',
                                field: TextFormField(
                                  controller: _firstNameController,
                                  validator: (v) => AppValidators.requiredField(
                                    v,
                                    'Informe o nome',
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
                                  validator: (v) => AppValidators.requiredField(
                                    v,
                                    'Informe o sobrenome',
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        EmailField(controller: _emailController),
                        const SizedBox(height: 16),
                        LabeledFormField(
                          label: 'WhatsApp',
                          field: TextFormField(
                            controller: _whatsappController,
                            keyboardType: TextInputType.phone,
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
                        const SizedBox(height: 24),
                        ElevatedButton(
                          onPressed: state.isUpdatingProfile ? null : _save,
                          style: AppButtonStyles.primary,
                          child: Text(
                            state.isUpdatingProfile
                                ? 'Salvando...'
                                : 'Salvar Alterações',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
