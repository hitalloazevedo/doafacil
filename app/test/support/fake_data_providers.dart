import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:doafacil/bloc/admin_ongs_bloc.dart';
import 'package:doafacil/bloc/auth_bloc.dart';
import 'package:doafacil/bloc/donor_donations_bloc.dart';
import 'package:doafacil/bloc/my_ong_bloc.dart';
import 'package:doafacil/bloc/ong_received_bloc.dart';
import 'package:doafacil/bloc/ongs_bloc.dart';
import 'package:doafacil/core/data_providers/api_exception.dart';
import 'package:doafacil/core/data_providers/auth_data_provider.dart';
import 'package:doafacil/core/data_providers/donation_data_provider.dart';
import 'package:doafacil/core/data_providers/ong_data_provider.dart';
import 'package:doafacil/core/models/donation/donation.dart';
import 'package:doafacil/core/models/donation/item_donation.dart';
import 'package:doafacil/core/models/shared/address.dart';
import 'package:doafacil/core/models/shared/cause.dart';
import 'package:doafacil/core/models/shared/pix_key_type.dart';
import 'package:doafacil/core/models/user/admin.dart';
import 'package:doafacil/core/models/user/donor.dart';
import 'package:doafacil/core/models/user/ong.dart';
import 'package:doafacil/core/models/user/user.dart';
import 'package:doafacil/core/theme/app_input_theme.dart';

Donor buildTestDonor({
  String id = 'donor-1',
  String email = 'maria@example.com',
  String firstName = 'Maria',
  String lastName = 'Silva',
}) {
  return Donor(
    id: id,
    email: email,
    firstName: firstName,
    lastName: lastName,
    whatsappNumber: '+5519999991111',
    address: const Address(
      street: 'Av. Brasil, 100',
      city: 'Campinas',
      state: 'SP',
      zipCode: '13010-000',
    ),
  );
}

Admin buildTestAdmin() =>
    Admin(id: 'admin-1', email: 'admin@doafacil.com', name: 'Administrador');

/// A mocked ONG account used for the `ong@teste.com` test login. Already
/// approved so it behaves like a live ONG (appears in search, receives
/// donations).
Ong buildTestOng({
  String id = 'ong-teste',
  String email = 'ong@teste.com',
  String name = 'ONG Teste',
}) {
  return Ong(
    id: id,
    email: email,
    name: name,
    taxID: '12.345.678/0001-90',
    address: const Address(
      street: 'Rua das Flores, 200',
      city: 'Campinas',
      state: 'SP',
      zipCode: '13020-000',
    ),
    causes: const [Cause.hunger, Cause.children],
    acceptedCategories: const [
      ItemDonationCategory.food,
      ItemDonationCategory.hygiene,
    ],
    description: 'ONG de teste para desenvolvimento e demonstração.',
    coverImageUrl: 'https://example.org/cover.png',
    registrationStatus: RegistrationStatus.approved,
    whatsappNumber: '+5519999990000',
    pixKey: 'ong-teste-pix',
    pixKeyType: PixKeyType.random,
    featured: false,
  );
}

class FakeAuthDataProvider extends AuthDataProvider {
  FakeAuthDataProvider({this.initialSession});

  AuthSessionData? initialSession;
  bool shouldFailLogin = false;

  @override
  Future<bool> hasStoredToken() async => initialSession != null;

  @override
  Future<AuthSessionData> fetchCurrentUser() async {
    if (initialSession == null) throw const ApiException('Não autenticado');
    return initialSession!;
  }

  @override
  Future<AuthSessionData> login({
    required String email,
    required String password,
  }) async {
    if (shouldFailLogin) {
      throw const ApiException('E-mail ou senha inválidos.');
    }
    if (email.trim().toLowerCase() == 'admin@doafacil.com' &&
        password == 'admin123') {
      return AuthSessionData(
        userType: UserType.admin,
        admin: buildTestAdmin(),
        token: 'jwt-admin',
      );
    }
    if (email.trim().toLowerCase() == 'maria@example.com' &&
        password == '123456') {
      return AuthSessionData(
        userType: UserType.donor,
        donor: buildTestDonor(),
        token: 'jwt-donor',
      );
    }
    if (email.trim().toLowerCase() == 'doador@teste.com' &&
        password == '123456') {
      return AuthSessionData(
        userType: UserType.donor,
        donor: buildTestDonor(
          id: 'donor-teste',
          email: 'doador@teste.com',
          firstName: 'João',
          lastName: 'Teste',
        ),
        token: 'jwt-donor-teste',
      );
    }
    if (email.trim().toLowerCase() == 'ong@teste.com' && password == '123456') {
      return AuthSessionData(
        userType: UserType.ong,
        ong: buildTestOng(),
        token: 'jwt-ong-teste',
      );
    }
    throw const ApiException('E-mail ou senha inválidos.');
  }

  @override
  Future<AuthSessionData> registerDonor({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String whatsappNumber,
    required Address address,
  }) async {
    return AuthSessionData(
      userType: UserType.donor,
      donor: Donor(
        id: 'donor-new',
        email: email,
        firstName: firstName,
        lastName: lastName,
        whatsappNumber: whatsappNumber,
        address: address,
      ),
      token: 'jwt-donor-new',
    );
  }

  @override
  Future<AuthSessionData> registerOng({
    required String email,
    required String password,
    required String name,
    required String taxID,
    required Address address,
    required String whatsappNumber,
    required String description,
    required String coverImageUrl,
    required List<Cause> causes,
    required List<ItemDonationCategory> acceptedCategories,
    required String pixKey,
    required PixKeyType pixKeyType,
  }) async {
    return AuthSessionData(
      userType: UserType.ong,
      ong: Ong(
        id: 'ong-new',
        email: email,
        name: name,
        taxID: taxID,
        address: address,
        causes: causes,
        acceptedCategories: acceptedCategories,
        description: description,
        coverImageUrl: coverImageUrl,
        registrationStatus: RegistrationStatus.pending,
        whatsappNumber: whatsappNumber,
        pixKey: pixKey,
        pixKeyType: pixKeyType,
        featured: false,
      ),
      token: 'jwt-ong-new',
    );
  }

  @override
  Future<Donor> updateDonorProfile({
    String? email,
    String? firstName,
    String? lastName,
    String? whatsappNumber,
    Address? address,
  }) async {
    final base = buildTestDonor();
    return base.copyWith(
      email: email,
      firstName: firstName,
      lastName: lastName,
      whatsappNumber: whatsappNumber,
      address: address,
    );
  }

  @override
  Future<void> logout() async {
    initialSession = null;
  }
}

class FakeOngDataProvider extends OngDataProvider {
  FakeOngDataProvider({List<Ong>? ongs, this.myOng})
    : _ongs = List<Ong>.from(ongs ?? const []);

  final List<Ong> _ongs;
  Ong? myOng;
  bool updateCalled = false;
  bool updateShouldFail = false;
  final List<String> approvedIds = [];
  final List<String> rejectedIds = [];

  @override
  Future<List<Ong>> fetchApprovedOngs({
    String? search,
    Cause? cause,
    bool? featured,
  }) async {
    return _ongs
        .where((o) => o.registrationStatus == RegistrationStatus.approved)
        .toList();
  }

  @override
  Future<Ong> fetchOngById(String id) async {
    return _ongs.firstWhere((o) => o.id == id);
  }

  @override
  Future<Ong> fetchMyOng() async {
    if (myOng == null) throw const ApiException('ONG não encontrada.');
    return myOng!;
  }

  @override
  Future<Ong> updateMyOng({
    String? email,
    String? description,
    String? coverImageUrl,
    Address? address,
    String? whatsappNumber,
    List<Cause>? causes,
    List<ItemDonationCategory>? acceptedCategories,
    String? pixKey,
    PixKeyType? pixKeyType,
  }) async {
    updateCalled = true;
    if (updateShouldFail || myOng == null) {
      throw const ApiException('Não foi possível salvar o perfil.');
    }
    myOng = myOng!.copyWith(
      email: email,
      description: description,
      coverImageUrl: coverImageUrl,
      address: address,
      whatsappNumber: whatsappNumber,
      causes: causes,
      acceptedCategories: acceptedCategories,
      pixKey: pixKey,
      pixKeyType: pixKeyType,
    );
    return myOng!;
  }

  @override
  Future<List<Ong>> fetchAdminOngs({
    RegistrationStatus status = RegistrationStatus.pending,
  }) async {
    return _ongs.where((o) => o.registrationStatus == status).toList();
  }

  @override
  Future<Ong> updateOngStatus(
    String ongId, {
    required RegistrationStatus status,
    bool? featured,
  }) async {
    final index = _ongs.indexWhere((o) => o.id == ongId);
    if (index < 0) throw const ApiException('ONG não encontrada.');
    if (status == RegistrationStatus.approved) approvedIds.add(ongId);
    if (status == RegistrationStatus.rejected) rejectedIds.add(ongId);
    final updated = _ongs[index].copyWith(registrationStatus: status);
    _ongs[index] = updated;
    return updated;
  }
}

class FakeDonationDataProvider extends DonationDataProvider {
  FakeDonationDataProvider({
    List<ItemDonation>? seed,
    this.expectedCode = 'A4B2',
  }) : donations = List<ItemDonation>.from(seed ?? const []);

  final List<ItemDonation> donations;
  final String expectedCode;
  int _counter = 0;

  @override
  Future<ItemDonation> createItemDonation({
    required String ongId,
    required ItemDonationCategory category,
    required String description,
  }) async {
    _counter++;
    final created = ItemDonation(
      id: 'don-$_counter',
      donorId: 'donor-1',
      ongId: ongId,
      createdAt: DateTime.now().add(Duration(milliseconds: _counter)),
      status: DonationStatus.pending,
      category: category,
      description: description.trim(),
      completedAt: null,
      canceledAt: null,
      canceledBy: null,
      cancelReason: null,
      confirmationCode: expectedCode,
    );
    donations.add(created);
    return created;
  }

  @override
  Future<List<ItemDonation>> fetchDonorDonations() async =>
      List<ItemDonation>.from(donations);

  @override
  Future<ItemDonation> updatePendingDonation(
    String donationId, {
    ItemDonationCategory? category,
    String? description,
  }) async {
    final index = donations.indexWhere((d) => d.id == donationId);
    final updated = donations[index].copyWith(
      category: category,
      description: description,
    );
    donations[index] = updated;
    return updated;
  }

  @override
  Future<ConfirmDeliveryResult> confirmDelivery(
    String donationId,
    String code,
  ) async {
    final index = donations.indexWhere((d) => d.id == donationId);
    if (index < 0) {
      return const ConfirmDeliveryResult(result: DeliveryCodeResult.expired);
    }
    final target = donations[index];
    final validCode = target.confirmationCode ?? expectedCode;
    if (code.trim().toUpperCase() != validCode.toUpperCase()) {
      return const ConfirmDeliveryResult(result: DeliveryCodeResult.wrongCode);
    }
    final completed = target.copyWith(
      status: DonationStatus.completed,
      completedAt: DateTime.now(),
      clearConfirmationCode: true,
    );
    donations[index] = completed;
    final helped = {
      for (final d in donations)
        if (d.status == DonationStatus.completed) d.ongId,
    }.length;
    return ConfirmDeliveryResult(
      result: DeliveryCodeResult.confirmed,
      donation: completed,
      ongsHelpedThisMonth: helped,
    );
  }

  @override
  Future<ItemDonation> cancelDonation(
    String donationId, {
    String? cancelReason,
  }) async {
    final index = donations.indexWhere((d) => d.id == donationId);
    final canceled = donations[index].copyWith(
      status: DonationStatus.canceled,
      canceledAt: DateTime.now(),
      canceledBy: CancelActor.donor,
      cancelReason: cancelReason,
      clearConfirmationCode: true,
    );
    donations[index] = canceled;
    return canceled;
  }

  @override
  Future<OngDonationsDashboardData> fetchOngDonations({
    DonationStatus? status,
  }) async {
    final pendingCount = donations
        .where((d) => d.status == DonationStatus.pending)
        .length;
    final completedCount = donations
        .where((d) => d.status == DonationStatus.completed)
        .length;
    return OngDonationsDashboardData(
      stats: OngDonationStats(
        pendingCount: pendingCount,
        completedThisMonth: completedCount,
        totalCompleted: completedCount,
      ),
      donations: List<ItemDonation>.from(donations),
    );
  }
}

Widget buildTestApp({
  required Widget home,
  AuthState? authState,
  FakeAuthDataProvider? authProvider,
  FakeOngDataProvider? ongProvider,
  FakeDonationDataProvider? donationProvider,
  bool loadInitial = true,
}) {
  final resolvedAuthProvider = authProvider ?? FakeAuthDataProvider();
  final resolvedOngProvider = ongProvider ?? FakeOngDataProvider();
  final resolvedDonationProvider =
      donationProvider ?? FakeDonationDataProvider();

  return MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (_) => AuthBloc(
          authDataProvider: resolvedAuthProvider,
          initialState: authState,
        ),
      ),
      BlocProvider(
        create: (_) {
          final bloc = OngsBloc(ongDataProvider: resolvedOngProvider);
          if (loadInitial) bloc.add(const OngsLoadRequested());
          return bloc;
        },
      ),
      BlocProvider(
        create: (_) {
          final bloc = DonorDonationsBloc(
            donationDataProvider: resolvedDonationProvider,
          );
          if (loadInitial) bloc.add(const DonorDonationsLoadRequested());
          return bloc;
        },
      ),
      BlocProvider(
        create: (_) {
          final bloc = MyOngBloc(ongDataProvider: resolvedOngProvider);
          if (loadInitial && resolvedOngProvider.myOng != null) {
            bloc.add(const MyOngLoadRequested());
          }
          return bloc;
        },
      ),
      BlocProvider(
        create: (_) {
          final bloc = OngReceivedBloc(
            donationDataProvider: resolvedDonationProvider,
          );
          if (loadInitial) bloc.add(const OngReceivedLoadRequested());
          return bloc;
        },
      ),
      BlocProvider(
        create: (_) {
          final bloc = AdminOngsBloc(ongDataProvider: resolvedOngProvider);
          if (loadInitial) bloc.add(const AdminOngsLoadRequested());
          return bloc;
        },
      ),
    ],
    child: MaterialApp(
      theme: ThemeData(inputDecorationTheme: AppInputTheme.decorationTheme),
      home: home,
    ),
  );
}
