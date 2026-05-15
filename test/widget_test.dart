import 'package:flutter_test/flutter_test.dart';
import 'package:period_tracker/main.dart';

void main() {
  testWidgets('App launches', (WidgetTester tester) async {
    await tester.pumpWidget(const PeriodTrackerApp());
    expect(find.text('经期助手'), findsOneWidget);
  });
}
