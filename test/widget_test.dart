import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_energy_app/main.dart';
import 'package:smart_energy_app/services/energy_storage_service.dart';

void main() {
  testWidgets('WattWatchApp smoke test', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final storageService = await EnergyStorageService.init();

    await tester.pumpWidget(WattWatchApp(storageService: storageService));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('WattWatch'), findsOneWidget);
  });
}
