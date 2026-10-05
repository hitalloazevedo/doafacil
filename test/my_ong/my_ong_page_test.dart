import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:doafacil/core/data/ong_repository.dart';
import 'package:doafacil/core/models/donation/item_donation.dart';
import 'package:doafacil/core/models/shared/address.dart';
import 'package:doafacil/core/models/shared/pix_key_type.dart';
import 'package:doafacil/core/models/user/ong.dart';
import 'package:doafacil/core/models/user/user.dart';
import 'package:doafacil/core/session/app_session.dart';
import 'package:doafacil/my_ong/edit_ong_profile_page.dart';
import 'package:doafacil/my_ong/my_ong_page.dart';

import '../support/ong_factory.dart';

class _FakeOngRepository extends OngRepository {
  _FakeOngRepository(this.ong);

  Ong? ong;
  bool updateCalled = false;
  bool updateShouldFail = false;

  @override
  Future<Ong?> fetchById(String id) async => ong?.id == id ? ong : null;

  @override
  Future<bool> updateProfile(
    String id, {
    String? email,
    String? description,
    Address? address,
    String? whatsappNumber,
    String? pixKey,
    PixKeyType? pixKeyType,
    List<ItemDonationCategory>? acceptedCategories,
  }) async {
    updateCalled = true;
    if (updateShouldFail || ong == null || ong!.id != id) return false;
    ong = ong!.copyWith(
      email: email,
      description: description,
      address: address,
      whatsappNumber: whatsappNumber,
      pixKey: pixKey,
      pixKeyType: pixKeyType,
      acceptedCategories: acceptedCategories,
    );
    return true;
  }
}

void main() {
  late Ong ong;
  late _FakeOngRepository repository;
  late AppSession session;

  setUp(() {
    ong = buildOng(
      id: AppSession.mockOngId,
      name: 'Prato Cheio',
      status: RegistrationStatus.approved,
    );
    repository = _FakeOngRepository(ong);
    session = AppSession(role: UserType.ong);
  });

  Future<void> setTallViewport(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('shows the ONG profile and edit CTA', (tester) async {
    await setTallViewport(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MyOngPage(session: session, ongRepository: repository),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Prato Cheio'), findsWidgets);
    expect(find.text('Editar Perfil'), findsOneWidget);
    expect(find.textContaining('Descrição de Prato Cheio'), findsOneWidget);
  });

  testWidgets('shows not found when the ONG id is unknown', (tester) async {
    repository.ong = null;
    await setTallViewport(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MyOngPage(session: session, ongRepository: repository),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('ONG não encontrada.'), findsOneWidget);
  });

  testWidgets('saving a valid edit updates address without corrupting fields', (
    tester,
  ) async {
    await setTallViewport(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: EditOngProfilePage(ong: ong, ongRepository: repository),
      ),
    );

    final fields = find.byType(TextFormField);
    // email, description, street, city, state, zip, whatsapp, pix
    await tester.enterText(fields.at(2), 'Av. Nova, 100');
    await tester.enterText(fields.at(3), 'São Paulo');
    await tester.enterText(fields.at(4), 'SP');
    await tester.enterText(fields.at(5), '01000-000');

    await tester.ensureVisible(find.text('Salvar Alterações'));
    await tester.tap(find.text('Salvar Alterações'));
    await tester.pumpAndSettle();

    expect(repository.updateCalled, isTrue);
    expect(repository.ong!.address.street, 'Av. Nova, 100');
    expect(repository.ong!.address.city, 'São Paulo');
    expect(repository.ong!.address.state, 'SP');
    expect(repository.ong!.address.zipCode, '01000-000');
  });

  testWidgets('failed update keeps the page open', (tester) async {
    repository.updateShouldFail = true;
    await setTallViewport(tester);

    await tester.pumpWidget(
      MaterialApp(
        home: EditOngProfilePage(ong: ong, ongRepository: repository),
      ),
    );

    await tester.ensureVisible(find.text('Salvar Alterações'));
    await tester.tap(find.text('Salvar Alterações'));
    await tester.pumpAndSettle();

    expect(find.byType(EditOngProfilePage), findsOneWidget);
    expect(find.text('Não foi possível salvar o perfil.'), findsOneWidget);
  });
}
