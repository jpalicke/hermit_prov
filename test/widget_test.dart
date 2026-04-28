import 'package:flutter_test/flutter_test.dart';
import 'package:hermit_prov/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const HermitProvApp());
    expect(find.text('hermit-prov'), findsOneWidget);
  });
}
