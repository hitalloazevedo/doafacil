import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/admin_ongs_bloc.dart';
import '../core/models/user/ong.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/cause_ui.dart';
import '../core/theme/pix_key_type_ui.dart';
import '../core/widgets/app_back_bar.dart';
import '../core/widgets/cause_tag.dart';
import '../donate/item_category_ui.dart';
import 'ong_decision.dart';
import 'registration_status_ui.dart';

/// Full registration data of an ONG, for the admin to review. Pops with the
/// [OngDecision] once the admin approves or rejects it.
class AdminOngDetailPage extends StatelessWidget {
  const AdminOngDetailPage({super.key, required this.ong});

  final Ong ong;

  Future<void> _decide(BuildContext context, OngDecision decision) async {
    final navigator = Navigator.of(context);
    final adminBloc = context.read<AdminOngsBloc>();
    final messenger = ScaffoldMessenger.of(context);

    if (!await confirmOngDecision(context, ong, decision)) return;

    final completer = Completer<bool>();
    adminBloc.add(
      AdminOngDecisionSubmitted(
        ong: ong,
        newStatus: decision.targetStatus,
        completer: completer,
      ),
    );
    final ok = await completer.future;
    if (ok) {
      navigator.pop(decision);
    } else {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            adminBloc.state.errorMessage ?? 'Erro ao salvar decisão.',
          ),
        ),
      );
    }
  }

  /// Decision buttons for the current registration status. Approved ONGs can
  /// be reverted to rejected, and rejected ones re-approved, so no state is a
  /// dead end.
  Widget? _actionBar(BuildContext context) {
    final approve = _FullWidthActionButton(
      key: const ValueKey('approve-'),
      label: ong.registrationStatus == RegistrationStatus.rejected
          ? 'Reaprovar cadastro'
          : 'Aprovar cadastro',
      filled: true,
      onPressed: () => _decide(context, OngDecision.approve),
    );
    final reject = _FullWidthActionButton(
      key: const ValueKey('reject-'),
      label: ong.registrationStatus == RegistrationStatus.approved
          ? 'Reverter aprovação'
          : 'Rejeitar cadastro',
      filled: false,
      onPressed: () => _decide(context, OngDecision.reject),
    );

    final children = switch (ong.registrationStatus) {
      RegistrationStatus.pending => [
        Expanded(child: approve),
        const SizedBox(width: 12),
        Expanded(child: reject),
      ],
      RegistrationStatus.approved => [Expanded(child: reject)],
      RegistrationStatus.rejected => [Expanded(child: approve)],
    };

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
        child: Row(children: children),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final address = ong.address;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: const AppBackBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Image.network(
                ong.coverImageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) =>
                    const ColoredBox(color: AppColors.border),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  ong.name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _StatusBadge(label: ong.registrationStatus.label),
            ],
          ),
          const SizedBox(height: 20),
          _Section(
            title: 'Identificação',
            fields: [
              _Field('CNPJ', ong.taxID),
              _Field('ID do cadastro', ong.id),
            ],
          ),
          _Section(
            title: 'Contato',
            fields: [
              _Field('E-mail', ong.email),
              _Field('WhatsApp', ong.whatsappNumber),
            ],
          ),
          _Section(
            title: 'Endereço',
            fields: [
              _Field('Rua', address.street),
              _Field('Cidade', address.city),
              _Field('Estado', address.state),
              _Field('CEP', address.zipCode),
            ],
          ),
          _Section(
            title: 'Dados para doação via Pix',
            fields: [
              _Field('Tipo da chave', ong.pixKeyType.label),
              _Field('Chave Pix', ong.pixKey),
            ],
          ),
          _Section(title: 'Sobre', fields: [_Field(null, ong.description)]),
          _TagsSection(
            title: 'Causas apoiadas',
            tags: [
              for (final cause in ong.causes) CauseTag(label: cause.label),
            ],
          ),
          _TagsSection(
            title: 'Itens aceitos',
            tags: [
              for (final category in ong.acceptedCategories)
                CauseTag(label: category.label, icon: category.icon),
            ],
          ),
        ],
      ),
      bottomNavigationBar: _actionBar(context),
    );
  }
}

/// A single full-width action button used by the detail page's action bar.
class _FullWidthActionButton extends StatelessWidget {
  const _FullWidthActionButton({
    super.key,
    required this.label,
    required this.filled,
    required this.onPressed,
  });

  final String label;
  final bool filled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );
    const textStyle = TextStyle(fontWeight: FontWeight.bold);

    if (filled) {
      return ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          backgroundColor: AppColors.navSelectedForeground,
          foregroundColor: Colors.white,
          textStyle: textStyle,
          shape: shape,
        ),
        child: Text(label),
      );
    }
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        foregroundColor: AppColors.error,
        side: const BorderSide(color: AppColors.error),
        textStyle: textStyle,
        shape: shape,
      ),
      child: Text(label),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFFBE6D4),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Color(0xFFB2560D),
        ),
      ),
    );
  }
}

class _Field {
  const _Field(this.label, this.value);

  final String? label;
  final String value;
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.fields});

  final String title;
  final List<_Field> fields;

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final field in fields)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (field.label != null)
                    Text(
                      field.label!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textTertiary,
                      ),
                    ),
                  SelectableText(
                    field.value,
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.4,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _TagsSection extends StatelessWidget {
  const _TagsSection({required this.title, required this.tags});

  final String title;
  final List<Widget> tags;

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: title,
      child: Wrap(spacing: 8, runSpacing: 8, children: tags),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}
