import 'package:annadaauth1/screens/fertilizer_plan.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:annadaauth1/features/yield_predictor/screens/rainfall_report.dart';
import 'package:annadaauth1/screens/mandi_prices_page.dart';

void main() {
  test('complete two-week rainfall windows use dated values across year end',
      () {
    final start = DateTime.utc(2025, 12, 26);
    final values = {
      for (var i = 13; i >= 0; i--)
        isoDay(start.add(Duration(days: i))).replaceAll('-', ''): i
    };
    final days = RainfallReport.readDays(values, start);
    final report =
        RainfallReport(start.add(const Duration(days: 13)), days, Uri());
    expect(report.previous, 21);
    expect(report.recent, 70);
    expect(report.grossCubicMeters(0.5), 350);
    values['20260101'] = -999;
    expect(() => RainfallReport.readDays(values, start), throwsFormatException);
    values.remove('20260101');
    expect(() => RainfallReport.readDays(values, start), throwsFormatException);
  });
  test('field area accounts for latitude and vertex order', () {
    final plot = [
      const LatLng(30, 75),
      const LatLng(30, 75.001),
      const LatLng(30.001, 75.001),
      const LatLng(30.001, 75)
    ];
    expect(plotHectares(plot), closeTo(1.071, 0.002));
    expect(plotHectares(plot.reversed.toList()),
        closeTo(plotHectares(plot), 0.00001));
  });
  test('mandi price records validate dates, range and exact commodity', () {
    final row = {
      'market': 'A',
      'state': 'S',
      'district': 'D',
      'commodity': 'Onion',
      'variety': 'Local',
      'grade': 'FAQ',
      'arrival_date': '12/12/2026',
      'modal_price': 2400
    };
    final local = MandiQuote.parse(row)!;
    expect(local.matches('Onion', 'S'), isTrue);
    expect(local.matches('Onion Green', 'S'), isFalse);
    expect(local.matches('Onion', 'D'), isFalse);
    expect(
        MandiQuote.parse({...row, 'min_price': 2450, 'max_price': 3000})!.low,
        isNull);
    expect(
        MandiQuote.parse({...row, 'min_price': 2200, 'max_price': 3000})!.low,
        2200);
    expect(MandiQuote.parse({...row, 'arrival_date': '32/12/2026'}), isNull);
    expect(MandiQuote.parse({...row, 'modal_price': 'NaN'}), isNull);
  });

  test(
      'One hectare of irrigated hybrid maize matches published TNAU product totals',
      () {
    final plan = CropGuide.hybridMaize.estimate(1, hectares: true)!;
    expect(plan.urea, closeTo(544, 1));
    expect(plan.ssp, closeTo(469, 1));
    expect(plan.mop, 125);
  });
  test(
      'Every regional guide balances all three nutrients and rejects invalid area',
      () {
    for (final g in CropGuide.values) {
      for (final bad in [0.0, -1.0, double.nan, double.infinity]) {
        expect(g.estimate(bad, hectares: true), isNull);
      }
      final plan = g.estimate(2, hectares: false)!;
      expect(plan.urea * .46, closeTo(.80937128448 * g.n, .00001));
      expect(plan.ssp * .16, closeTo(.80937128448 * g.p, .00001));
      expect(plan.mop * .6, closeTo(.80937128448 * g.k, .00001));
    }
  });
}
