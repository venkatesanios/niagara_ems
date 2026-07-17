import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:niagara_ems/core/di/injection.dart';
import 'package:niagara_ems/main.dart';

void main() {
  testWidgets('Verify app starts', (WidgetTester tester) async {
    // Set up mock SharedPreferences and dependencies for the test environment
    SharedPreferences.setMockInitialValues({});
    await configureDependencies();

    // Build our app and trigger a frame.
    await tester.pumpWidget(const NiagaraEmsApp());
    expect(find.byType(NiagaraEmsApp), findsOneWidget);
  });
}
