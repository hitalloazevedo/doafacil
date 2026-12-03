import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/data_providers/api_exception.dart';
import '../core/data_providers/donation_data_provider.dart';
import '../core/models/donation/donation.dart';
import '../core/models/donation/item_donation.dart';

enum DonorDonationsStatus { initial, loading, loaded, failure }

sealed class DonorDonationsEvent {
  const DonorDonationsEvent();
}

final class DonorDonationsLoadRequested extends DonorDonationsEvent {
  const DonorDonationsLoadRequested();
}

final class DonorDonationCreateRequested extends DonorDonationsEvent {
  final String ongId;
  final ItemDonationCategory category;
  final String description;
  final Completer<ItemDonation?>? completer;

  const DonorDonationCreateRequested({
    required this.ongId,
    required this.category,
    required this.description,
    this.completer,
  });
}

final class DonorDonationUpdateRequested extends DonorDonationsEvent {
  final String donationId;
  final ItemDonationCategory category;
  final String description;
  final Completer<bool>? completer;

  const DonorDonationUpdateRequested({
    required this.donationId,
    required this.category,
    required this.description,
    this.completer,
  });
}

final class DonorDonationConfirmRequested extends DonorDonationsEvent {
  final String donationId;
  final String code;
  final Completer<ConfirmDeliveryResult>? completer;

  const DonorDonationConfirmRequested({
    required this.donationId,
    required this.code,
    this.completer,
  });
}

final class DonorDonationCancelRequested extends DonorDonationsEvent {
  final String donationId;
  final String? cancelReason;

  const DonorDonationCancelRequested({
    required this.donationId,
    this.cancelReason,
  });
}

class DonorDonationsState {
  final DonorDonationsStatus status;
  final List<ItemDonation> donations;
  final String? errorMessage;

  const DonorDonationsState({
    this.status = DonorDonationsStatus.initial,
    this.donations = const [],
    this.errorMessage,
  });

  List<ItemDonation> get sortedDonations =>
      [...donations]..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  int ongsHelpedInMonth(DateTime reference) {
    return {
      for (final d in donations)
        if (d.status == DonationStatus.completed &&
            d.completedAt != null &&
            d.completedAt!.year == reference.year &&
            d.completedAt!.month == reference.month)
          d.ongId,
    }.length;
  }

  DonorDonationsState copyWith({
    DonorDonationsStatus? status,
    List<ItemDonation>? donations,
    String? errorMessage,
    bool clearError = false,
  }) {
    return DonorDonationsState(
      status: status ?? this.status,
      donations: donations ?? this.donations,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// Camada BLoC: gerencia todas as operações de doação de itens do Doador
/// (criação, listagem, edição de pendente, confirmação de entrega e cancelamento).
class DonorDonationsBloc
    extends Bloc<DonorDonationsEvent, DonorDonationsState> {
  DonorDonationsBloc({DonationDataProvider? donationDataProvider})
    : _donationProvider = donationDataProvider ?? DonationDataProvider(),
      super(const DonorDonationsState()) {
    on<DonorDonationsLoadRequested>(_onLoadRequested);
    on<DonorDonationCreateRequested>(_onCreateRequested);
    on<DonorDonationUpdateRequested>(_onUpdateRequested);
    on<DonorDonationConfirmRequested>(_onConfirmRequested);
    on<DonorDonationCancelRequested>(_onCancelRequested);
  }

  final DonationDataProvider _donationProvider;

  Future<void> _onLoadRequested(
    DonorDonationsLoadRequested event,
    Emitter<DonorDonationsState> emit,
  ) async {
    emit(
      state.copyWith(status: DonorDonationsStatus.loading, clearError: true),
    );
    try {
      final donations = await _donationProvider.fetchDonorDonations();
      emit(
        state.copyWith(
          status: DonorDonationsStatus.loaded,
          donations: donations,
        ),
      );
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          status: DonorDonationsStatus.failure,
          errorMessage: e.message,
        ),
      );
    }
  }

  Future<void> _onCreateRequested(
    DonorDonationCreateRequested event,
    Emitter<DonorDonationsState> emit,
  ) async {
    try {
      final created = await _donationProvider.createItemDonation(
        ongId: event.ongId,
        category: event.category,
        description: event.description,
      );
      emit(
        state.copyWith(
          status: DonorDonationsStatus.loaded,
          donations: [created, ...state.donations],
          clearError: true,
        ),
      );
      event.completer?.complete(created);
    } on ApiException catch (e) {
      emit(state.copyWith(errorMessage: e.message));
      event.completer?.complete(null);
    }
  }

  Future<void> _onUpdateRequested(
    DonorDonationUpdateRequested event,
    Emitter<DonorDonationsState> emit,
  ) async {
    try {
      final updated = await _donationProvider.updatePendingDonation(
        event.donationId,
        category: event.category,
        description: event.description,
      );
      final next = [
        for (final d in state.donations)
          if (d.id == updated.id)
            updated.copyWith(ongSummary: updated.ongSummary ?? d.ongSummary)
          else
            d,
      ];
      emit(state.copyWith(donations: next, clearError: true));
      event.completer?.complete(true);
    } on ApiException catch (e) {
      emit(state.copyWith(errorMessage: e.message));
      event.completer?.complete(false);
    }
  }

  Future<void> _onConfirmRequested(
    DonorDonationConfirmRequested event,
    Emitter<DonorDonationsState> emit,
  ) async {
    try {
      final response = await _donationProvider.confirmDelivery(
        event.donationId,
        event.code,
      );
      if (response.result == DeliveryCodeResult.confirmed &&
          response.donation != null) {
        final updated = response.donation!;
        final next = [
          for (final d in state.donations)
            if (d.id == updated.id)
              updated.copyWith(ongSummary: updated.ongSummary ?? d.ongSummary)
            else
              d,
        ];
        emit(state.copyWith(donations: next, clearError: true));
      }
      event.completer?.complete(response);
    } on ApiException catch (e) {
      emit(state.copyWith(errorMessage: e.message));
      event.completer?.complete(
        const ConfirmDeliveryResult(result: DeliveryCodeResult.expired),
      );
    }
  }

  Future<void> _onCancelRequested(
    DonorDonationCancelRequested event,
    Emitter<DonorDonationsState> emit,
  ) async {
    try {
      final canceled = await _donationProvider.cancelDonation(
        event.donationId,
        cancelReason: event.cancelReason,
      );
      final next = [
        for (final d in state.donations)
          if (d.id == canceled.id)
            canceled.copyWith(ongSummary: canceled.ongSummary ?? d.ongSummary)
          else
            d,
      ];
      emit(state.copyWith(donations: next, clearError: true));
    } on ApiException catch (e) {
      emit(state.copyWith(errorMessage: e.message));
    }
  }
}
