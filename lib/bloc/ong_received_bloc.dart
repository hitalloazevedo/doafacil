import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/data_providers/api_exception.dart';
import '../core/data_providers/donation_data_provider.dart';
import '../core/models/donation/donation.dart';
import '../core/models/donation/item_donation.dart';
import '../received/widgets/ong_donation_filter.dart';

enum OngReceivedStatus { initial, loading, loaded, failure }

sealed class OngReceivedEvent {
  const OngReceivedEvent();
}

final class OngReceivedLoadRequested extends OngReceivedEvent {
  const OngReceivedLoadRequested();
}

final class OngReceivedFilterChanged extends OngReceivedEvent {
  final OngDonationFilter filter;

  const OngReceivedFilterChanged(this.filter);
}

final class OngReceivedCancelRequested extends OngReceivedEvent {
  final String donationId;
  final String? cancelReason;

  const OngReceivedCancelRequested({
    required this.donationId,
    this.cancelReason,
  });
}

class OngReceivedState {
  final OngReceivedStatus status;
  final OngDonationFilter filter;
  final OngDonationStats stats;
  final List<ItemDonation> donations;
  final String? errorMessage;

  const OngReceivedState({
    this.status = OngReceivedStatus.initial,
    this.filter = OngDonationFilter.active,
    this.stats = const OngDonationStats(
      pendingCount: 0,
      completedThisMonth: 0,
      totalCompleted: 0,
    ),
    this.donations = const [],
    this.errorMessage,
  });

  List<ItemDonation> get filteredDonations {
    final wanted = filter == OngDonationFilter.active
        ? DonationStatus.pending
        : DonationStatus.completed;
    return [
      for (final d in donations)
        if (d.status == wanted) d,
    ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  OngReceivedState copyWith({
    OngReceivedStatus? status,
    OngDonationFilter? filter,
    OngDonationStats? stats,
    List<ItemDonation>? donations,
    String? errorMessage,
    bool clearError = false,
  }) {
    return OngReceivedState(
      status: status ?? this.status,
      filter: filter ?? this.filter,
      stats: stats ?? this.stats,
      donations: donations ?? this.donations,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// Camada BLoC: gerencia o painel de doações recebidas e códigos de confirmação da ONG.
class OngReceivedBloc extends Bloc<OngReceivedEvent, OngReceivedState> {
  OngReceivedBloc({DonationDataProvider? donationDataProvider})
    : _donationProvider = donationDataProvider ?? DonationDataProvider(),
      super(const OngReceivedState()) {
    on<OngReceivedLoadRequested>(_onLoadRequested);
    on<OngReceivedFilterChanged>(_onFilterChanged);
    on<OngReceivedCancelRequested>(_onCancelRequested);
  }

  final DonationDataProvider _donationProvider;

  Future<void> _onLoadRequested(
    OngReceivedLoadRequested event,
    Emitter<OngReceivedState> emit,
  ) async {
    emit(state.copyWith(status: OngReceivedStatus.loading, clearError: true));
    try {
      final dashboard = await _donationProvider.fetchOngDonations();
      emit(
        state.copyWith(
          status: OngReceivedStatus.loaded,
          stats: dashboard.stats,
          donations: dashboard.donations,
        ),
      );
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          status: OngReceivedStatus.failure,
          errorMessage: e.message,
        ),
      );
    }
  }

  void _onFilterChanged(
    OngReceivedFilterChanged event,
    Emitter<OngReceivedState> emit,
  ) {
    emit(state.copyWith(filter: event.filter));
  }

  Future<void> _onCancelRequested(
    OngReceivedCancelRequested event,
    Emitter<OngReceivedState> emit,
  ) async {
    try {
      await _donationProvider.cancelDonation(
        event.donationId,
        cancelReason: event.cancelReason,
      );
      final dashboard = await _donationProvider.fetchOngDonations();
      emit(
        state.copyWith(
          stats: dashboard.stats,
          donations: dashboard.donations,
          clearError: true,
        ),
      );
    } on ApiException catch (e) {
      emit(state.copyWith(errorMessage: e.message));
    }
  }
}
