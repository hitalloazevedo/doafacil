import 'package:flutter/material.dart';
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
}
