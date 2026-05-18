import 'package:flutter_test/flutter_test.dart';
import 'package:ifound/main.dart';

void main() {
  testWidgets('App launches', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('Skip'), findsOneWidget);
  });
}
