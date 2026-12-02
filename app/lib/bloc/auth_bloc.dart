import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/data_providers/api_exception.dart';
import '../core/data_providers/auth_data_provider.dart';
import '../core/models/donation/item_donation.dart';
import '../core/models/shared/address.dart';
import '../core/models/shared/cause.dart';
import '../core/models/shared/pix_key_type.dart';
import '../core/models/user/ong.dart';
import '../core/models/user/user.dart';

enum AuthStatus { initial, loading, guest, authenticated, failure }

sealed class AuthEvent {
  const AuthEvent();
}

final class AuthSessionRestored extends AuthEvent {
  const AuthSessionRestored();
}

final class AuthLoginSubmitted extends AuthEvent {
  final String email;
  final String password;

  const AuthLoginSubmitted({required this.email, required this.password});
}

final class AuthRegisterDonorSubmitted extends AuthEvent {
  final String email;
  final String password;
  final String firstName;
  final String lastName;
  final String whatsappNumber;
  final Address address;

  const AuthRegisterDonorSubmitted({
    required this.email,
    required this.password,
    required this.firstName,
    required this.lastName,
    required this.whatsappNumber,
    required this.address,
  });
}

final class AuthRegisterOngSubmitted extends AuthEvent {
  final String email;
  final String password;
  final String name;
  final String taxID;
  final Address address;
  final String whatsappNumber;
  final String description;
  final String coverImageUrl;
  final List<Cause> causes;
  final List<ItemDonationCategory> acceptedCategories;
  final String pixKey;
  final PixKeyType pixKeyType;

  const AuthRegisterOngSubmitted({
    required this.email,
    required this.password,
    required this.name,
    required this.taxID,
    required this.address,
    required this.whatsappNumber,
    required this.description,
    required this.coverImageUrl,
    required this.causes,
    required this.acceptedCategories,
    required this.pixKey,
    required this.pixKeyType,
  });
}

final class AuthDonorProfileUpdateSubmitted extends AuthEvent {
  final String email;
  final String firstName;
  final String lastName;
  final String whatsappNumber;
  final Address address;

  const AuthDonorProfileUpdateSubmitted({
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.whatsappNumber,
    required this.address,
  });
}

final class AuthOngSessionSynced extends AuthEvent {
  final Ong ong;

  const AuthOngSessionSynced(this.ong);
}

final class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

class AuthState {
  final AuthStatus status;
  final AuthSessionData? session;
  final String? errorMessage;
  final bool isUpdatingProfile;
  final bool profileSaved;

  const AuthState({
    this.status = AuthStatus.guest,
    this.session,
    this.errorMessage,
    this.isUpdatingProfile = false,
    this.profileSaved = false,
  });

  bool get isAuthenticated =>
      status == AuthStatus.authenticated && session != null;

  bool get isGuest => !isAuthenticated;

  UserType? get role => session?.userType;

  AuthState copyWith({
    AuthStatus? status,
    AuthSessionData? session,
    bool clearSession = false,
    String? errorMessage,
    bool clearError = false,
    bool? isUpdatingProfile,
    bool? profileSaved,
  }) {
    return AuthState(
      status: status ?? this.status,
      session: clearSession ? null : (session ?? this.session),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isUpdatingProfile: isUpdatingProfile ?? this.isUpdatingProfile,
      profileSaved: profileSaved ?? false,
    );
  }
}

/// Camada BLoC: gerencia sessão pública (visitante) vs. sessão autenticada
/// particularizada para Doador, ONG ou Administrador.
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({AuthDataProvider? authDataProvider, AuthState? initialState})
    : _authProvider = authDataProvider ?? AuthDataProvider(),
      super(initialState ?? const AuthState()) {
    on<AuthSessionRestored>(_onSessionRestored);
    on<AuthLoginSubmitted>(_onLoginSubmitted);
    on<AuthRegisterDonorSubmitted>(_onRegisterDonorSubmitted);
    on<AuthRegisterOngSubmitted>(_onRegisterOngSubmitted);
    on<AuthDonorProfileUpdateSubmitted>(_onDonorProfileUpdateSubmitted);
    on<AuthOngSessionSynced>(_onOngSessionSynced);
    on<AuthLogoutRequested>(_onLogoutRequested);
  }

  final AuthDataProvider _authProvider;

  Future<void> _onSessionRestored(
    AuthSessionRestored event,
    Emitter<AuthState> emit,
  ) async {
    final hasToken = await _authProvider.hasStoredToken();
    if (!hasToken) {
      emit(const AuthState(status: AuthStatus.guest));
      return;
    }

    emit(state.copyWith(status: AuthStatus.loading, clearError: true));
    try {
      final session = await _authProvider.fetchCurrentUser();
      emit(AuthState(status: AuthStatus.authenticated, session: session));
    } catch (_) {
      await _authProvider.logout();
      emit(const AuthState(status: AuthStatus.guest));
    }
  }

  Future<void> _onLoginSubmitted(
    AuthLoginSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.loading, clearError: true));
    try {
      final session = await _authProvider.login(
        email: event.email,
        password: event.password,
      );
      emit(AuthState(status: AuthStatus.authenticated, session: session));
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          status: state.session != null
              ? AuthStatus.authenticated
              : AuthStatus.failure,
          errorMessage: e.message,
        ),
      );
    }
  }

  Future<void> _onRegisterDonorSubmitted(
    AuthRegisterDonorSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.loading, clearError: true));
    try {
      final session = await _authProvider.registerDonor(
        email: event.email,
        password: event.password,
        firstName: event.firstName,
        lastName: event.lastName,
        whatsappNumber: event.whatsappNumber,
        address: event.address,
      );
      emit(AuthState(status: AuthStatus.authenticated, session: session));
    } on ApiException catch (e) {
      emit(state.copyWith(status: AuthStatus.failure, errorMessage: e.message));
    }
  }

  Future<void> _onRegisterOngSubmitted(
    AuthRegisterOngSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.loading, clearError: true));
    try {
      final session = await _authProvider.registerOng(
        email: event.email,
        password: event.password,
        name: event.name,
        taxID: event.taxID,
        address: event.address,
        whatsappNumber: event.whatsappNumber,
        description: event.description,
        coverImageUrl: event.coverImageUrl,
        causes: event.causes,
        acceptedCategories: event.acceptedCategories,
        pixKey: event.pixKey,
        pixKeyType: event.pixKeyType,
      );
      emit(AuthState(status: AuthStatus.authenticated, session: session));
    } on ApiException catch (e) {
      emit(state.copyWith(status: AuthStatus.failure, errorMessage: e.message));
    }
  }

  Future<void> _onDonorProfileUpdateSubmitted(
    AuthDonorProfileUpdateSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    if (state.session == null) return;
    emit(state.copyWith(isUpdatingProfile: true, clearError: true));
    try {
      final updatedDonor = await _authProvider.updateDonorProfile(
        email: event.email,
        firstName: event.firstName,
        lastName: event.lastName,
        whatsappNumber: event.whatsappNumber,
        address: event.address,
      );
      emit(
        state.copyWith(
          isUpdatingProfile: false,
          profileSaved: true,
          session: state.session!.copyWith(donor: updatedDonor),
        ),
      );
    } on ApiException catch (e) {
      emit(state.copyWith(isUpdatingProfile: false, errorMessage: e.message));
    }
  }

  void _onOngSessionSynced(
    AuthOngSessionSynced event,
    Emitter<AuthState> emit,
  ) {
    if (state.session == null) return;
    emit(state.copyWith(session: state.session!.copyWith(ong: event.ong)));
  }

  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _authProvider.logout();
    emit(const AuthState(status: AuthStatus.guest));
  }
}
