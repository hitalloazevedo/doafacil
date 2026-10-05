import 'package:flutter/material.dart';

import '../core/data/ong_repository.dart';
import '../core/models/user/ong.dart';
import '../core/session/app_session.dart';
import '../core/theme/app_button_styles.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/cause_ui.dart';
import '../core/widgets/cause_tag.dart';
import '../donate/item_category_ui.dart';
import '../ong_detail/widgets/ong_detail_header.dart';
import '../ong_detail/widgets/ong_location_card.dart';
import 'edit_ong_profile_page.dart';

/// ONG tab "Minha ONG": read-only profile with navigation to edit.
class MyOngPage extends StatefulWidget {
  const MyOngPage({super.key, this.session, this.ongRepository});

  final AppSession? session;
  final OngRepository? ongRepository;

  @override
  State<MyOngPage> createState() => _MyOngPageState();
}

class _MyOngPageState extends State<MyOngPage> {
  late Future<Ong?> _ongFuture = _load();

  AppSession get _session => widget.session ?? AppSession.shared;

  OngRepository get _repository =>
      widget.ongRepository ?? OngRepository.shared;

  Future<Ong?> _load() => _repository.fetchById(_session.currentOngId);

  Future<void> _openEdit(Ong ong) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => EditOngProfilePage(
          ong: ong,
          ongRepository: widget.ongRepository,
        ),
      ),
    );
    if (saved == true && mounted) {
      setState(() => _ongFuture = _load());
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Ong?>(
      future: _ongFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData &&
            snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }

        final ong = snapshot.data;
        if (ong == null) {
          return const Center(
            child: Text(
              'ONG não encontrada.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          );
        }

        return ListView(
          children: [
            OngDetailHeader(ong: ong),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ElevatedButton.icon(
                    onPressed: () => _openEdit(ong),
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
