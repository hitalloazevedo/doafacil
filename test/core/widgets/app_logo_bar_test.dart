import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:doafacil/core/widgets/app_logo_bar.dart';

void main() {
  testWidgets('renders the icon and the DoaFácil wordmark', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(appBar: AppLogoBar(), body: SizedBox()),
      ),
    );

    expect(find.text('DoaFácil'), findsOneWidget);
    expect(find.byType(SvgPicture), findsOneWidget);
  });

  testWidgets('hides the login button by default', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(appBar: AppLogoBar(), body: SizedBox()),
      ),
    );

    expect(find.text('Entrar'), findsNothing);
  });

  testWidgets('shows the login button and navigates to / when tapped', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        routes: {
          '/': (context) => const Scaffold(body: Center(child: Text('Login'))),
          '/home': (context) => const Scaffold(
            appBar: AppLogoBar(showLoginAction: true),
            body: SizedBox(),
          ),
        },
        initialRoute: '/home',
      ),
    );

    expect(find.text('Entrar'), findsOneWidget);

    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle();

    expect(find.text('Login'), findsOneWidget);
  });
}
