import 'package:flutter_test/flutter_test.dart';

import 'package:lost_paw_finder/app.dart';

void main() {
  testWidgets('LostPawFinder shell renders navigation tabs', (tester) async {
    await tester.pumpWidget(const LostPawFinderApp(skipSplash: true));
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Explore'), findsOneWidget);
    expect(find.text('Report'), findsOneWidget);
    expect(find.text('Alerts'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });
}
