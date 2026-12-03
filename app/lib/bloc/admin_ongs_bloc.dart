import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/data_providers/api_exception.dart';
import '../core/data_providers/ong_data_provider.dart';
import '../core/models/user/ong.dart';

enum AdminOngsStatus { initial, loading, loaded, failure }

sealed class AdminOngsEvent {
  const AdminOngsEvent();
}

final class AdminOngsLoadRequested extends AdminOngsEvent {
  final RegistrationStatus? status;

  const AdminOngsLoadRequested({this.status});
}

final class AdminOngDecisionSubmitted extends AdminOngsEvent {
  final Ong ong;
  final RegistrationStatus newStatus;
  final Completer<bool>? completer;

  const AdminOngDecisionSubmitted({
    required this.ong,
    required this.newStatus,
    this.completer,
  });
}

class AdminOngsState {
  final AdminOngsStatus status;
  final RegistrationStatus selectedStatus;
  final List<Ong> ongs;
  final String? errorMessage;

  const AdminOngsState({
    this.status = AdminOngsStatus.initial,
    this.selectedStatus = RegistrationStatus.pending,
    this.ongs = const [],
    this.errorMessage,
  });

  AdminOngsState copyWith({
    AdminOngsStatus? status,
    RegistrationStatus? selectedStatus,
    List<Ong>? ongs,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AdminOngsState(
      status: status ?? this.status,
      selectedStatus: selectedStatus ?? this.selectedStatus,
      ongs: ongs ?? this.ongs,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// Camada BLoC: gerencia revisão administrativa de cadastros de ONGs.
class AdminOngsBloc extends Bloc<AdminOngsEvent, AdminOngsState> {
  AdminOngsBloc({OngDataProvider? ongDataProvider})
    : _ongProvider = ongDataProvider ?? OngDataProvider(),
      super(const AdminOngsState()) {
    on<AdminOngsLoadRequested>(_onLoadRequested);
    on<AdminOngDecisionSubmitted>(_onDecisionSubmitted);
  }

  final OngDataProvider _ongProvider;

  Future<void> _onLoadRequested(
    AdminOngsLoadRequested event,
    Emitter<AdminOngsState> emit,
  ) async {
    final targetStatus = event.status ?? state.selectedStatus;
    emit(
      state.copyWith(
        status: AdminOngsStatus.loading,
        selectedStatus: targetStatus,
        clearError: true,
      ),
    );
    try {
      final ongs = await _ongProvider.fetchAdminOngs(status: targetStatus);
      emit(state.copyWith(status: AdminOngsStatus.loaded, ongs: ongs));
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          status: AdminOngsStatus.failure,
          errorMessage: e.message,
        ),
      );
    }
  }

  Future<void> _onDecisionSubmitted(
    AdminOngDecisionSubmitted event,
    Emitter<AdminOngsState> emit,
  ) async {
    try {
      await _ongProvider.updateOngStatus(event.ong.id, status: event.newStatus);
      final remaining = [
        for (final item in state.ongs)
          if (item.id != event.ong.id) item,
      ];
      emit(state.copyWith(ongs: remaining, clearError: true));
      event.completer?.complete(true);
    } on ApiException catch (e) {
      emit(state.copyWith(errorMessage: e.message));
      event.completer?.complete(false);
    }
  }
}
