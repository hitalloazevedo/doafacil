import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/data_providers/api_exception.dart';
import '../core/data_providers/ong_data_provider.dart';
import '../core/models/donation/item_donation.dart';
import '../core/models/shared/address.dart';
import '../core/models/shared/cause.dart';
import '../core/models/shared/pix_key_type.dart';
import '../core/models/user/ong.dart';

enum MyOngStatus { initial, loading, loaded, failure }

sealed class MyOngEvent {
  const MyOngEvent();
}

final class MyOngLoadRequested extends MyOngEvent {
  const MyOngLoadRequested();
}

final class MyOngProfileUpdateRequested extends MyOngEvent {
  final String email;
  final String description;
  final String coverImageUrl;
  final Address address;
  final String whatsappNumber;
  final List<Cause> causes;
  final List<ItemDonationCategory> acceptedCategories;
  final String pixKey;
  final PixKeyType pixKeyType;
  final Completer<Ong?>? completer;

  const MyOngProfileUpdateRequested({
    required this.email,
    required this.description,
    required this.coverImageUrl,
    required this.address,
    required this.whatsappNumber,
    required this.causes,
    required this.acceptedCategories,
    required this.pixKey,
    required this.pixKeyType,
    this.completer,
  });
}

class MyOngState {
  final MyOngStatus status;
  final Ong? ong;
  final bool isSaving;
  final String? errorMessage;

  const MyOngState({
    this.status = MyOngStatus.initial,
    this.ong,
    this.isSaving = false,
    this.errorMessage,
  });

  MyOngState copyWith({
    MyOngStatus? status,
    Ong? ong,
    bool? isSaving,
    String? errorMessage,
    bool clearError = false,
  }) {
    return MyOngState(
      status: status ?? this.status,
      ong: ong ?? this.ong,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// Camada BLoC: gerencia visualização e atualização do perfil da ONG autenticada.
class MyOngBloc extends Bloc<MyOngEvent, MyOngState> {
  MyOngBloc({OngDataProvider? ongDataProvider})
    : _ongProvider = ongDataProvider ?? OngDataProvider(),
      super(const MyOngState()) {
    on<MyOngLoadRequested>(_onLoadRequested);
    on<MyOngProfileUpdateRequested>(_onProfileUpdateRequested);
  }

  final OngDataProvider _ongProvider;

  Future<void> _onLoadRequested(
    MyOngLoadRequested event,
    Emitter<MyOngState> emit,
  ) async {
    emit(state.copyWith(status: MyOngStatus.loading, clearError: true));
    try {
      final ong = await _ongProvider.fetchMyOng();
      emit(state.copyWith(status: MyOngStatus.loaded, ong: ong));
    } on ApiException catch (e) {
      emit(
        state.copyWith(status: MyOngStatus.failure, errorMessage: e.message),
      );
    }
  }

  Future<void> _onProfileUpdateRequested(
    MyOngProfileUpdateRequested event,
    Emitter<MyOngState> emit,
  ) async {
    emit(state.copyWith(isSaving: true, clearError: true));
    try {
      final updated = await _ongProvider.updateMyOng(
        email: event.email,
        description: event.description,
        coverImageUrl: event.coverImageUrl,
        address: event.address,
        whatsappNumber: event.whatsappNumber,
        causes: event.causes,
        acceptedCategories: event.acceptedCategories,
        pixKey: event.pixKey,
        pixKeyType: event.pixKeyType,
      );
      emit(
        state.copyWith(
          status: MyOngStatus.loaded,
          ong: updated,
          isSaving: false,
        ),
      );
      event.completer?.complete(updated);
    } on ApiException catch (e) {
      emit(state.copyWith(isSaving: false, errorMessage: e.message));
      event.completer?.complete(null);
    }
  }
}
