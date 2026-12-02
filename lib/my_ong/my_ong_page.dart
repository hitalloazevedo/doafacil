import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../admin/registration_status_ui.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/my_ong_bloc.dart';
import '../core/models/user/ong.dart';
import '../core/theme/app_button_styles.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/cause_ui.dart';
import '../core/widgets/cause_tag.dart';
import '../donate/item_category_ui.dart';
import '../ong_detail/widgets/ong_detail_header.dart';
import '../ong_detail/widgets/ong_location_card.dart';
import 'edit_ong_profile_page.dart';

/// ONG tab "Minha ONG": read-only profile with navigation to edit via [MyOngBloc].
class MyOngPage extends StatelessWidget {
  const MyOngPage({super.key});

  Future<void> _openEdit(BuildContext context, Ong ong) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => EditOngProfilePage(ong: ong)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MyOngBloc, MyOngState>(
      builder: (context, state) {
        final fallbackOng = context.watch<AuthBloc>().state.session?.ong;
        final ong = state.ong ?? fallbackOng;

        if (state.status == MyOngStatus.loading && ong == null) {
          return const Center(child: CircularProgressIndicator());
        }

        if (ong == null) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  state.errorMessage ?? 'ONG não encontrada.',
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () =>
                      context.read<MyOngBloc>().add(const MyOngLoadRequested()),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Recarregar'),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            context.read<MyOngBloc>().add(const MyOngLoadRequested());
          },
          child: ListView(
            children: [
              OngDetailHeader(ong: ong),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (ong.registrationStatus != RegistrationStatus.approved)
                      Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFBE6D4),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.hourglass_top_outlined,
                              color: Color(0xFFB2560D),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Status cadastral: ${ong.registrationStatus.label}. '
                                'Sua ONG ficará pública após aprovação do administrador.',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFFB2560D),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ElevatedButton.icon(
                      onPressed: () => _openEdit(context, ong),
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: const Text(
                        'Editar Perfil',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      style: AppButtonStyles.primary,
                    ),
                    const SizedBox(height: 24),
                    const _SectionTitle('Aceitamos'),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final category in ong.acceptedCategories)
                          CauseTag(label: category.label, icon: category.icon),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const _SectionTitle('Causas apoiadas'),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final cause in ong.causes)
                          CauseTag(label: cause.label),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const _SectionTitle('Sobre Nós'),
                    const SizedBox(height: 8),
                    Text(
                      ong.description,
                      style: const TextStyle(
                        fontSize: 15,
                        height: 1.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 24),
                    const _SectionTitle('Contato'),
                    const SizedBox(height: 8),
                    _InfoRow(icon: Icons.email_outlined, text: ong.email),
                    const SizedBox(height: 8),
                    _InfoRow(
                      icon: Icons.phone_outlined,
                      text: ong.whatsappNumber,
                    ),
                    const SizedBox(height: 8),
                    _InfoRow(icon: Icons.badge_outlined, text: ong.taxID),
                    const SizedBox(height: 8),
                    _InfoRow(
                      icon: Icons.payments_outlined,
                      text: 'PIX: ${ong.pixKey}',
                    ),
                    const SizedBox(height: 24),
                    const _SectionTitle('Localização'),
                    const SizedBox(height: 10),
                    OngLocationCard(address: ong.address),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary,
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.brand),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}
