import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/data_providers/api_exception.dart';
import '../core/data_providers/ong_data_provider.dart';
import '../core/models/shared/cause.dart';
import '../core/models/user/ong.dart';

enum OngsStatus { initial, loading, loaded, failure }

sealed class OngsEvent {
  const OngsEvent();
}

final class OngsLoadRequested extends OngsEvent {
  const OngsLoadRequested();
}

final class OngsSearchQueryChanged extends OngsEvent {
  final String query;

  const OngsSearchQueryChanged(this.query);
}

final class OngsCauseFilterChanged extends OngsEvent {
  final Cause? cause;

  const OngsCauseFilterChanged(this.cause);
}

class OngsState {
  final OngsStatus status;
  final List<Ong> ongs;
  final String query;
  final Cause? selectedCause;
  final String? errorMessage;

  const OngsState({
    this.status = OngsStatus.initial,
    this.ongs = const [],
    this.query = '',
    this.selectedCause,
    this.errorMessage,
  });

  List<Ong> get featuredOngs => [
    for (final ong in ongs)
      if (ong.featured) ong,
  ];

  List<Cause> get availableCauses {
    final causes = {for (final ong in ongs) ...ong.causes};
    return [
      for (final cause in Cause.values)
        if (causes.contains(cause)) cause,
    ];
  }

  List<Ong> get filteredOngs {
    final normalized = query.trim().toLowerCase();
    return ongs.where((ong) {
      if (normalized.isNotEmpty &&
          !ong.name.toLowerCase().contains(normalized)) {
        return false;
      }
      if (selectedCause != null && !ong.causes.contains(selectedCause)) {
        return false;
      }
      return true;
    }).toList();
  }

  OngsState copyWith({
    OngsStatus? status,
    List<Ong>? ongs,
    String? query,
    Cause? selectedCause,
    bool clearCause = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return OngsState(
      status: status ?? this.status,
      ongs: ongs ?? this.ongs,
      query: query ?? this.query,
      selectedCause: clearCause ? null : (selectedCause ?? this.selectedCause),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// Camada BLoC: gerencia o catálogo público de ONGs aprovadas, busca e filtros.
class OngsBloc extends Bloc<OngsEvent, OngsState> {
  OngsBloc({OngDataProvider? ongDataProvider})
    : _ongProvider = ongDataProvider ?? OngDataProvider(),
      super(const OngsState()) {
    on<OngsLoadRequested>(_onLoadRequested);
    on<OngsSearchQueryChanged>(_onSearchQueryChanged);
    on<OngsCauseFilterChanged>(_onCauseFilterChanged);
  }

  final OngDataProvider _ongProvider;

  Future<void> _onLoadRequested(
    OngsLoadRequested event,
    Emitter<OngsState> emit,
  ) async {
    emit(state.copyWith(status: OngsStatus.loading, clearError: true));
    try {
      final ongs = await _ongProvider.fetchApprovedOngs();
      emit(state.copyWith(status: OngsStatus.loaded, ongs: ongs));
    } on ApiException catch (e) {
      emit(state.copyWith(status: OngsStatus.failure, errorMessage: e.message));
    }
  }

  void _onSearchQueryChanged(
    OngsSearchQueryChanged event,
    Emitter<OngsState> emit,
  ) {
    emit(state.copyWith(query: event.query));
  }

  void _onCauseFilterChanged(
    OngsCauseFilterChanged event,
    Emitter<OngsState> emit,
  ) {
    if (event.cause == null) {
      emit(state.copyWith(clearCause: true));
    } else {
      emit(state.copyWith(selectedCause: event.cause));
    }
  }
}
