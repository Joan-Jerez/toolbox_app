import 'package:flutter_test/flutter_test.dart';
import 'package:toolbox_app/main.dart';

void main() {
  testWidgets('App builds', (WidgetTester tester) async {
    await tester.pumpWidget(const ToolboxApp());
    expect(find.text('Toolbox App'), findsWidgets);
  });
}