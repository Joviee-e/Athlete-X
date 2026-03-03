import 'package:flutter_test/flutter_test.dart';

import 'package:athlete_tracker/main.dart';

void main() {
  testWidgets('App shell renders bottom navigation', (WidgetTester tester) async {
    await tester.pumpWidget(const AthleteTrackerApp(initializeLiveData: false));
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Activity'), findsOneWidget);
    expect(find.text('Health'), findsOneWidget);
    expect(find.text('Alerts'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });
}
