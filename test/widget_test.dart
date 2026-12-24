import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kumendaki/data/seed_data.dart';
import 'package:kumendaki/main.dart';
import 'package:kumendaki/models/enums.dart';
import 'package:kumendaki/screens/onboarding_screen.dart';
import 'package:kumendaki/services/database_helper.dart';
import 'package:kumendaki/state/app_state.dart';

void main() {
  testWidgets('KumendakiApp menampilkan daftar gunung dan switch peran RBAC',
      (tester) async {
    final testState = KumendakiState(db: DatabaseHelper.inMemory());
    await testState.init();

    await tester.pumpWidget(KumendakiApp(state: testState));
    await tester.pumpAndSettle();

    expect(find.text('Central Java'), findsOneWidget);
    expect(find.text('Prau'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Merapi'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Merapi'), findsOneWidget);

    // Uji role switcher di HomeScreen
    await tester.scrollUntilVisible(
      find.text('Central Java'),
      -250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Central Java'));
    await tester.pumpAndSettle();

    final adminUser =
        SeedData.demoUsers.firstWhere((u) => u.role == UserRole.admin);
    await tester.tap(find.text(adminUser.displayName));
    await tester.pumpAndSettle();

    expect(testState.currentUser.role, UserRole.admin);
  });

  testWidgets('OnboardingScreen menampilkan brand KUMENDAKI dan menavigasi ke Home',
      (tester) async {
    final testState = KumendakiState(db: DatabaseHelper.inMemory());
    await testState.init();

    await tester.pumpWidget(
      MaterialApp(home: OnboardingScreen(state: testState)),
    );
    await tester.pumpAndSettle();

    expect(find.text('KUMENDAKI'), findsOneWidget);
    await tester.tap(find.text('Mulai Ekspedisi'));
    await tester.pumpAndSettle();

    expect(find.text('Central Java'), findsOneWidget);
  });
}