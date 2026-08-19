// Smoke test for the shared widget library. The full app (App) boots the
// get_it locator in main() before runApp — pumping it directly in a widget
// test would require mocking the SharedPreferences/secure-storage platform
// channels first, so keep this test scoped to widgets that don't depend on
// the locator. Add feature-specific tests as you build real screens.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_master_bloc/helpers/common_widgets/app_primary_button.dart';

void main() {
  testWidgets('AppPrimaryButton shows label and responds to tap', (tester) async {
    var tapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppPrimaryButton(
            label: 'Continue',
            onPressed: () => tapped = true,
          ),
        ),
      ),
    );

    expect(find.text('Continue'), findsOneWidget);

    await tester.tap(find.byType(AppPrimaryButton));
    await tester.pump();

    expect(tapped, isTrue);
  });

  testWidgets('AppPrimaryButton shows a spinner and ignores taps while loading', (tester) async {
    var tapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppPrimaryButton(
            label: 'Continue',
            isLoading: true,
            onPressed: () => tapped = true,
          ),
        ),
      ),
    );

    expect(find.text('Continue'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.tap(find.byType(AppPrimaryButton));
    await tester.pump();

    expect(tapped, isFalse);
  });
}
