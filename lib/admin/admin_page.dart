import 'package:flutter/material.dart';

import '../core/data/ong_repository.dart';
import '../core/models/user/ong.dart';
import '../core/theme/app_colors.dart';
import 'admin_ong_detail_page.dart';
import 'ong_decision.dart';
import 'widgets/pending_ong_card.dart';

/// Admin tab: lists ONG registrations awaiting approval.
class AdminPage extends StatefulWidget {
  const AdminPage({super.key, this.ongRepository});

  final OngRepository? ongRepository;

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  late Future<List<Ong>> _pendingFuture = _repository.fetchPendingOngs();

  OngRepository get _repository => widget.ongRepository ?? OngRepository.shared;

  void _refreshAfterDecision(Ong ong, OngDecision decision) {
    setState(() {
      _pendingFuture = _repository.fetchPendingOngs();
    });
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(decision.resultMessage(ong))));
  }

  Future<void> _decide(Ong ong, OngDecision decision) async {
    if (!await confirmOngDecision(context, ong, decision) || !mounted) return;

    await applyOngDecision(_repository, ong, decision);
    if (!mounted) return;
    _refreshAfterDecision(ong, decision);
  }

  Future<void> _openDetails(Ong ong) async {
    final decision = await Navigator.of(context).push<OngDecision>(
      MaterialPageRoute(
        builder: (_) =>
            AdminOngDetailPage(ong: ong, ongRepository: widget.ongRepository),
      ),
    );
    if (decision != null && mounted) _refreshAfterDecision(ong, decision);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Ong>>(
      future: _pendingFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final pending = snapshot.data!;

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          children: [
            const Text(
              'Cadastros pendentes',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            if (pending.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(
                  child: Text(
                    'Nenhuma ONG pendente de aprovação.',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ),
              )
            else
              for (final ong in pending) ...[
                PendingOngCard(
                  ong: ong,
                  onApprove: () => _decide(ong, OngDecision.approve),
                  onReject: () => _decide(ong, OngDecision.reject),
                  onTap: () => _openDetails(ong),
                ),
                const SizedBox(height: 16),
              ],
          ],
        );
      },
    );
  }
}
