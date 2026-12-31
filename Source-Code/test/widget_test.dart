import 'package:flutter_test/flutter_test.dart';

import 'package:lost_paw_finder/app.dart';

void main() {
  testWidgets('Bottom navigation switches between all 5 screens', (tester) async {
    await tester.pumpWidget(const LostPawFinderApp(skipSplash: true));

    // Starts on Home
    expect(find.text('Help bring pets home'), findsOneWidget);

    // Switch to Explore
    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
    expect(find.text('5 reports'), findsOneWidget);

    // Switch to Report
    await tester.tap(find.text('Report'));
    await tester.pumpAndSettle();
    expect(find.text('Create a Report'), findsOneWidget);

    // Switch to Alerts
    await tester.tap(find.text('Alerts'));
    await tester.pumpAndSettle();
    expect(find.text('Possible match for Max'), findsOneWidget);

    // Switch to Profile
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Community Member'), findsOneWidget);
  });
}
