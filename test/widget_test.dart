import 'package:flutter_test/flutter_test.dart';
import 'package:sony_enhanced_app/main.dart';

void main() {
  testWidgets('App renders connect screen', (WidgetTester tester) async {
    await tester.pumpWidget(const SonyEnhancedApp());
    expect(find.text('Sony Enhanced App'), findsOneWidget);
    expect(find.text('Connect to Camera'), findsOneWidget);
  });
}
