import 'package:flutter_test/flutter_test.dart';
import 'package:dgm_369/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('shows the DGM journey dashboard', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const DgmApp());
    await tester.pumpAndSettle();
    expect(find.text('DGM 3–6–9'), findsOneWidget);
    expect(find.text('Ciclo de 7 dias'), findsOneWidget);
    expect(find.text('Práticas de hoje'), findsOneWidget);
  });
}
