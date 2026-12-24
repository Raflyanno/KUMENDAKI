import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kumendaki/data/seed_data.dart';
import 'package:kumendaki/main.dart';
import 'package:kumendaki/models/enums.dart';
import 'package:kumendaki/screens/admin_screen.dart';
import 'package:kumendaki/screens/emergency_p3k_screen.dart';
import 'package:kumendaki/screens/offline_sync_screen.dart';
import 'package:kumendaki/services/database_helper.dart';
import 'package:kumendaki/state/app_state.dart';

void main() {
  testWidgets('KumendakiApp menampilkan daftar gunung dan switch peran RBAC',
      (tester) async {
    final testState = KumendakiState(db: DatabaseHelper.inMemory());
    await testState.init();
    await testState.completeOnboarding();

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

  testWidgets('OnboardingScreen tampil saat first launch dan menyimpan status',
      (tester) async {
    final testState = KumendakiState(db: DatabaseHelper.inMemory());
    await testState.init();
    expect(testState.onboardingCompleted, isFalse);

    await tester.pumpWidget(KumendakiApp(state: testState));
    await tester.pumpAndSettle();

    expect(find.text('KUMENDAKI'), findsOneWidget);
    await tester.tap(find.text('Mulai Ekspedisi'));
    await tester.pumpAndSettle();

    expect(testState.onboardingCompleted, isTrue);
    expect(find.text('Central Java'), findsOneWidget);
  });

  testWidgets('EmergencyP3kScreen menampilkan menu aksi kontak SAR',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: EmergencyP3kScreen(
          currentLat: -7.1872,
          currentLon: 109.9219,
          currentElevation: 2590,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('115 / 112'), findsOneWidget);
    await tester.tap(find.text('115 / 112'));
    await tester.pumpAndSettle();

    expect(find.text('Telepon BASARNAS (115)'), findsOneWidget);
    expect(find.text('Telepon Darurat Nasional (112)'), findsOneWidget);
    expect(find.text('Kirim SMS Koordinat ke 115'), findsOneWidget);
  });

  testWidgets('AdminScreen & OfflineSyncScreen tampil konsisten dan fungsional',
      (tester) async {
    final testState = KumendakiState(db: DatabaseHelper.inMemory());
    await testState.init();

    // Uji OfflineSyncScreen: 3 paket awal terunduh
    await tester.pumpWidget(
      MaterialApp(home: OfflineSyncScreen(state: testState)),
    );
    await tester.pumpAndSettle();
    expect(find.text('3 TERUNDUH'), findsOneWidget);

    // Uji AdminScreen sebagai Pendaki -> 403 Forbidden
    await tester.pumpWidget(
      MaterialApp(home: AdminScreen(state: testState)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Panel Pengelola & Audit'), findsOneWidget);
    await tester.tap(find.text('PATCH /admin/mountains/:id/status'));
    await tester.pumpAndSettle();
    expect(find.textContaining('[403]'), findsOneWidget);
  });
}