import 'package:flutter_test/flutter_test.dart';

import 'package:lost_paw_finder/app.dart';
import 'package:lost_paw_finder/core/seed_data.dart';
import 'package:lost_paw_finder/models/pet_report.dart';
import 'package:lost_paw_finder/services/location_service.dart';
import 'package:lost_paw_finder/services/matching_service.dart';
import 'package:lost_paw_finder/services/moderation_service.dart';
import 'package:lost_paw_finder/services/nearby_alert_service.dart';
import 'package:lost_paw_finder/services/report_store.dart';

void main() {
  testWidgets('Bottom navigation switches between all 5 screens', (tester) async {
    await tester.pumpWidget(const LostPawFinderApp(skipSplash: true));

    expect(find.text('Help bring pets home'), findsOneWidget);

    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
    expect(find.text('6 reports'), findsOneWidget);

    await tester.tap(find.text('Report'));
    await tester.pumpAndSettle();
    expect(find.text('Create a Report'), findsOneWidget);

    await tester.tap(find.text('Alerts'));
    await tester.pumpAndSettle();
    expect(find.text('Possible match for Max (82%)'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Submitted Reports'), findsOneWidget);
  });

  test('MatchingService scores compatible missing and found pets', () {
    final service = MatchingService();
    final matches = service.findMatches(SeedData.reports);
    expect(matches, isNotEmpty);
    expect(matches.first.confidencePercent, greaterThanOrEqualTo(45));
  });

  test('Haversine distance calculates positive km between distinct points', () {
    const a = GeoPoint(latitude: 11.0168, longitude: 76.9558);
    const b = GeoPoint(latitude: 11.0268, longitude: 76.9658);
    final km = haversineDistanceKm(a, b);
    expect(km, greaterThan(1.0));
    expect(km, lessThan(2.0));
  });

  test('NearbyAlertService deduplicates repeated evaluations', () {
    final alerts = NearbyAlertService(radiusKm: 5.0);
    const userLoc = GeoPoint(latitude: 11.0168, longitude: 76.9558);
    final candidates = [
      (report: SeedData.reports.first, location: const GeoPoint(latitude: 11.0180, longitude: 76.9570)),
    ];

    final firstRun = alerts.evaluateNearbyReports(userId: 'u1', userLocation: userLoc, candidates: candidates);
    final secondRun = alerts.evaluateNearbyReports(userId: 'u1', userLocation: userLoc, candidates: candidates);

    expect(firstRun.length, 1);
    expect(secondRun, isEmpty);
  });

  test('ReportStore prevents unauthorized status updates', () {
    expect(
      () => ReportStore.instance.updateReportStatus(
        reportId: 'rep-01',
        newStatus: ReportStatus.reunited,
        actorId: 'other-user',
        ownerId: 'owner-1',
      ),
      throwsStateError,
    );
  });

  test('PrivacySanitizer masks email and phone numbers', () {
    expect(PrivacySanitizer.maskContact('alex@example.com'), 'al***@example.com');
    expect(PrivacySanitizer.maskContact('9876543210'), '****3210');
  });
}
