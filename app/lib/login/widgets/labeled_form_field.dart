import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

class LabeledFormField extends StatelessWidget {
  const LabeledFormField({super.key, required this.label, required this.field});

  final String label;
  final Widget field;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(
          child: Text(label, style: TextStyle(color: AppColors.textPrimary)),
        ),
        const SizedBox(height: 8),
        Semantics(label: label, child: field),
      ],
    );
  }
}
