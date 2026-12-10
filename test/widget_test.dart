import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kumendaki/data/seed_data.dart';
import 'package:kumendaki/main.dart';
import 'package:kumendaki/models/entities.dart';
import 'package:kumendaki/state/app_state.dart';

class _InMemoryTestState extends KumendakiState {
  _InMemoryTestState() {
    mountains = List<Mountain>.from(SeedData.mountains);
    isInitialized = true;
  }

  @override
  Future<void> init() async {
    mountains = List<Mountain>.from(SeedData.mountains);
    isInitialized = true;
    notifyListeners();
  }

  @override
  Future<void> switchUser(AppUser user) async {
    currentUser = user;
    notifyListeners();
  }
}

void main() {
  testWidgets('KumendakiApp menampilkan judul & daftar gunung awal', (tester) async {
    final testState = _InMemoryTestState();
    await tester.pumpWidget(KumendakiApp(state: testState));
    await tester.pumpAndSettle();

    expect(find.text('KUMENDAKI'), findsOneWidget);
    await tester.tap(find.text('Mulai Ekspedisi'));
    await tester.pumpAndSettle();

    expect(find.text('Gunung Prau'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Gunung Merapi'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Gunung Merapi'), findsOneWidget);
  });
}