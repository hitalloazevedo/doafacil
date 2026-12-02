import 'package:material_ui/material_ui.dart';

import '../../core/utils/validators.dart';
import 'labeled_form_field.dart';

class EmailField extends StatelessWidget {
  const EmailField({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return LabeledFormField(
      label: 'E-mail',
      field: TextFormField(
        controller: controller,
        keyboardType: TextInputType.emailAddress,
        decoration: const InputDecoration(hintText: 'seu@email.com'),
        validator: AppValidators.email,
      ),
    );
  }
}
