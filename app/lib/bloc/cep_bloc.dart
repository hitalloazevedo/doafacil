import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/data_providers/via_cep_data_provider.dart';
import '../core/models/shared/address.dart';

sealed class CepEvent {
  const CepEvent();
}

final class CepLookupRequested extends CepEvent {
  final String cep;

  const CepLookupRequested(this.cep);
}

class CepState {
  final bool isLoading;
  final Address? address;
  final bool notFound;

  const CepState({this.isLoading = false, this.address, this.notFound = false});
}

/// Camada BLoC: intermedia consulta de CEP via WebService ViaCEP para os formulários.
class CepBloc extends Bloc<CepEvent, CepState> {
  CepBloc({ViaCepDataProvider? viaCepDataProvider})
    : _viaCep = viaCepDataProvider ?? ViaCepDataProvider(),
      super(const CepState()) {
    on<CepLookupRequested>(_onLookupRequested);
  }

  final ViaCepDataProvider _viaCep;

  Future<void> _onLookupRequested(
    CepLookupRequested event,
    Emitter<CepState> emit,
  ) async {
    final digits = event.cep.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 8) return;

    emit(const CepState(isLoading: true));
    final found = await _viaCep.lookupCep(digits);
    if (found != null) {
      emit(CepState(address: found));
    } else {
      emit(const CepState(notFound: true));
    }
  }
}
