import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:career_specific_applications/app.dart';
import 'package:career_specific_applications/data/compensation_repository.dart';
import 'package:career_specific_applications/state/app_controller.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  Future<AppController> createController() async =>
      AppController(await CompensationRepository.create());

  testWidgets('app opens on Benchmark tab and navigates across all five tabs',
      (tester) async {
    final controller = await createController();
    await tester.pumpWidget(CareerSpecificApplicationsApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('Your Benchmark'), findsOneWidget);
    expect(find.text('WHERE YOU STAND'), findsOneWidget);
    expect(find.text('Market compensation range'), findsOneWidget);

    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
    expect(find.text('Explore Market Data'), findsOneWidget);
    expect(find.text('Role'), findsWidgets);

    await tester.tap(find.text('Share'));
    await tester.pumpAndSettle();
    expect(find.text('Share Anonymously'), findsOneWidget);
    expect(find.text('Contribute your compensation'), findsOneWidget);

    await tester.tap(find.text('Trends'));
    await tester.pumpAndSettle();
    expect(find.text('Market Trends'), findsOneWidget);
    expect(find.text('Median pay over time'), findsOneWidget);

    await tester.tap(find.text('Negotiate'));
    await tester.pumpAndSettle();
    expect(find.text('Negotiation Guide'), findsOneWidget);
    expect(find.text('Target ask calculator'), findsOneWidget);
  });

  testWidgets('anonymous submission updates benchmark data', (tester) async {
    final controller = await createController();
    await tester.pumpWidget(CareerSpecificApplicationsApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Share'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Submit anonymously'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit anonymously'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Thank you! Your anonymous report'), findsOneWidget);
    expect(controller.userSubmissions.length, 1);
    expect(controller.allEntries.length, 81);
  });

  testWidgets('wide screens keep the mobile shell in a centered column', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final controller = await createController();
    await tester.pumpWidget(CareerSpecificApplicationsApp(controller: controller));
    await tester.pumpAndSettle();

    final scaffoldWidth = tester.getSize(find.byType(Scaffold)).width;
    expect(scaffoldWidth, 760);
    expect(tester.getCenter(find.byType(Scaffold)).dx, 800);
  });

  testWidgets('settings screen toggles theme mode', (tester) async {
    final controller = await createController();
    await tester.pumpWidget(CareerSpecificApplicationsApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Settings & privacy'));
    await tester.pumpAndSettle();
    expect(find.text('Settings & Privacy'), findsOneWidget);
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(controller.themeMode, 'dark');
  });
}
