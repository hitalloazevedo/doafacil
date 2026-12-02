import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:doafacil/core/theme/app_colors.dart';
import 'package:doafacil/navigation/widgets/app_bottom_nav_bar.dart';

void main() {
  Widget buildNavBar({required int currentIndex, ValueChanged<int>? onTap}) {
    return MaterialApp(
      home: Scaffold(
        bottomNavigationBar: AppBottomNavBar(
          currentIndex: currentIndex,
          onTap: onTap ?? (_) {},
        ),
      ),
    );
  }

  testWidgets('renders all four items with icon and label', (tester) async {
    await tester.pumpWidget(buildNavBar(currentIndex: 0));

    expect(find.byType(Icon), findsNWidgets(4));
    for (final item in AppBottomNavBar.items) {
      expect(find.text(item.label), findsOneWidget);
      expect(find.byIcon(item.icon), findsOneWidget);
    }
  });

  testWidgets('tapping an item reports its index', (tester) async {
    int? tappedIndex;
    await tester.pumpWidget(
      buildNavBar(currentIndex: 0, onTap: (index) => tappedIndex = index),
    );

    await tester.tap(find.text(AppBottomNavBar.items[2].label));
    await tester.pump();

    expect(tappedIndex, 2);
  });

  testWidgets('selected item is a darker green than the unselected gray', (
    tester,
  ) async {
    await tester.pumpWidget(buildNavBar(currentIndex: 1));

    final selectedIcon = tester.widget<Icon>(
      find.byIcon(AppBottomNavBar.items[1].icon),
    );
    final unselectedIcon = tester.widget<Icon>(
      find.byIcon(AppBottomNavBar.items[0].icon),
    );

    expect(selectedIcon.color, AppColors.navSelectedForeground);
    expect(unselectedIcon.color, AppColors.navUnselected);
  });

  testWidgets('selected item shows the light green rounded background', (
    tester,
  ) async {
    await tester.pumpWidget(buildNavBar(currentIndex: 1));

    final selectedContainer = tester.widget<AnimatedContainer>(
      find.ancestor(
        of: find.text(AppBottomNavBar.items[1].label),
        matching: find.byType(AnimatedContainer),
      ),
    );
    final decoration = selectedContainer.decoration as BoxDecoration;

    expect(decoration.color, AppColors.navSelectedBackground);
    expect(decoration.borderRadius, isNotNull);

    final unselectedContainer = tester.widget<AnimatedContainer>(
      find.ancestor(
        of: find.text(AppBottomNavBar.items[0].label),
        matching: find.byType(AnimatedContainer),
      ),
    );
    final unselectedDecoration =
        unselectedContainer.decoration as BoxDecoration;

    expect(unselectedDecoration.color, Colors.transparent);
  });
}
