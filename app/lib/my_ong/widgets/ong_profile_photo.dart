import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/initials.dart';

class OngProfilePhoto extends StatelessWidget {
  const OngProfilePhoto({
    super.key,
    required this.imageUrl,
    required this.name,
    this.onChangePhoto,
  });

  final String imageUrl;
  final String name;
  final VoidCallback? onChangePhoto;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ClipOval(
          child: SizedBox(
            width: 96,
            height: 96,
            child: Image.network(
              imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => ColoredBox(
                color: AppColors.border,
                child: Center(
                  child: Text(
                    initialsOf(name),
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
        if (onChangePhoto != null) ...[
          const SizedBox(height: 8),
          TextButton(
            onPressed: onChangePhoto,
            style: TextButton.styleFrom(foregroundColor: AppColors.brand),
            child: const Text(
              'Alterar Foto',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ],
    );
  }
}
