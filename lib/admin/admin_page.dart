import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/admin_ongs_bloc.dart';
import '../bloc/ongs_bloc.dart';
import '../core/models/user/ong.dart';
import '../core/theme/app_colors.dart';
import '../search/widgets/cause_filter_chip.dart';
import 'admin_ong_detail_page.dart';
import 'ong_decision.dart';
import 'registration_status_ui.dart';
import 'widgets/pending_ong_card.dart';

/// Admin tab: lists ONG registrations by status via [AdminOngsBloc].
class AdminPage extends StatelessWidget {
  const AdminPage({super.key});

  Future<void> _decide(
    BuildContext context,
    Ong ong,
    OngDecision decision,
  ) async {
    final adminBloc = context.read<AdminOngsBloc>();
    final ongsBloc = context.read<OngsBloc>();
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
      ongsBloc.add(const OngsLoadRequested());
      messenger.showSnackBar(
        SnackBar(content: Text(decision.resultMessage(ong))),
      );
    } else {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            adminBloc.state.errorMessage ?? 'Erro ao aplicar decisão.',
          ),
        ),
      );
    }
  }

  Future<void> _openDetails(BuildContext context, Ong ong) async {
    final messenger = ScaffoldMessenger.of(context);
    final ongsBloc = context.read<OngsBloc>();
    final decision = await Navigator.of(context).push<OngDecision>(
      MaterialPageRoute(builder: (_) => AdminOngDetailPage(ong: ong)),
    );
    if (decision != null) {
      ongsBloc.add(const OngsLoadRequested());
      messenger.showSnackBar(
        SnackBar(content: Text(decision.resultMessage(ong))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AdminOngsBloc, AdminOngsState>(
      builder: (context, state) {
        return RefreshIndicator(
          onRefresh: () async {
            context.read<AdminOngsBloc>().add(const AdminOngsLoadRequested());
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            children: [
              const Text(
                'Gestão de Cadastros de ONGs',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  for (final status in RegistrationStatus.values)
                    CauseFilterChip(
                      label: status.label,
                      selected: status == state.selectedStatus,
                      onTap: () => context.read<AdminOngsBloc>().add(
                        AdminOngsLoadRequested(status: status),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              if (state.status == AdminOngsStatus.loading && state.ongs.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 48),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (state.ongs.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 48),
                  child: Center(
                    child: Text(
                      state.selectedStatus == RegistrationStatus.pending
                          ? 'Nenhuma ONG pendente de aprovação.'
                          : 'Nenhuma ONG neste filtro.',
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                )
              else
                for (final ong in state.ongs) ...[
                  PendingOngCard(
                    ong: ong,
                    onApprove:
                        state.selectedStatus == RegistrationStatus.pending
                        ? () => _decide(context, ong, OngDecision.approve)
                        : () => _openDetails(context, ong),
                    onReject: state.selectedStatus == RegistrationStatus.pending
                        ? () => _decide(context, ong, OngDecision.reject)
                        : () => _openDetails(context, ong),
                    onTap: () => _openDetails(context, ong),
                  ),
                  const SizedBox(height: 16),
                ],
            ],
          ),
        );
      },
    );
  }
}
