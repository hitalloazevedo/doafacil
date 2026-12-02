import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/cep_bloc.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/validators.dart';
import 'labeled_form_field.dart';

/// Seção reutilizável de endereço integrada ao [CepBloc] (WebService ViaCEP).
class AddressFormSection extends StatelessWidget {
  const AddressFormSection({
    super.key,
    required this.zipController,
    required this.streetController,
    required this.cityController,
    required this.stateController,
  });

  final TextEditingController zipController;
  final TextEditingController streetController;
  final TextEditingController cityController;
  final TextEditingController stateController;

  void _maybeLookupCep(BuildContext context, String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 8) {
      context.read<CepBloc>().add(CepLookupRequested(digits));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CepBloc, CepState>(
      listener: (context, state) {
        final found = state.address;
        if (found != null) {
          if (found.street.isNotEmpty) {
            streetController.text = found.street;
          }
          if (found.city.isNotEmpty) {
            cityController.text = found.city;
          }
          if (found.state.isNotEmpty) {
            stateController.text = found.state;
          }
        } else if (state.notFound) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'CEP não encontrado no ViaCEP. Preencha manualmente.',
              ),
            ),
          );
        }
      },
      builder: (context, cepState) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LabeledFormField(
              label: 'CEP (busca automática ViaCEP)',
              field: TextFormField(
                controller: zipController,
                keyboardType: TextInputType.number,
                onChanged: (value) => _maybeLookupCep(context, value),
                decoration: InputDecoration(
                  hintText: '13010-000',
                  suffixIcon: cepState.isLoading
                      ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : IconButton(
                          tooltip: 'Buscar CEP',
                          icon: const Icon(
                            Icons.search,
                            color: AppColors.primary,
                          ),
                          onPressed: () =>
                              _maybeLookupCep(context, zipController.text),
                        ),
                ),
                validator: (v) =>
                    AppValidators.requiredField(v, 'Informe o CEP'),
              ),
            ),
            const SizedBox(height: 16),
            LabeledFormField(
              label: 'Rua e número',
              field: TextFormField(
                controller: streetController,
                decoration: const InputDecoration(
                  hintText: 'Ex: Av. Brasil, 450',
                ),
                validator: (v) =>
                    AppValidators.requiredField(v, 'Informe a rua e número'),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: LabeledFormField(
                    label: 'Cidade',
                    field: TextFormField(
                      controller: cityController,
                      decoration: const InputDecoration(hintText: 'Campinas'),
                      validator: (v) =>
                          AppValidators.requiredField(v, 'Informe a cidade'),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: LabeledFormField(
                    label: 'UF',
                    field: TextFormField(
                      controller: stateController,
                      textCapitalization: TextCapitalization.characters,
                      decoration: const InputDecoration(hintText: 'SP'),
                      validator: (v) => AppValidators.requiredField(v, 'UF'),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
