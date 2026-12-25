import 'package:annadaauth1/screens/farm_picker.dart';
import 'package:annadaauth1/screens/map1.dart';
import 'package:annadaauth1/screens/image_detection.dart';
import 'package:annadaauth1/screens/fertilizer_plan.dart';
import 'package:annadaauth1/screens/Fertilizer_Calculator.dart';
import 'package:annadaauth1/features/yield_predictor/screens/harvest.dart';
import 'package:annadaauth1/features/yield_predictor/screens/rainfall_report.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'language_switch_test.dart' show localized;

void main() {
  test('Reject unrelated businesses and unconfirmed agricultural stores', () {
    for (final name in [
      'Reservation Office',
      'Lovely juices',
      'General Stores',
      'Milkshakes',
      'Car batteries',
      'Seed Store',
      'खादी भंडार'
    ]) {
      expect(fertilizerListing({'name': name, 'shop': 'yes'}), isFalse);
    }
    expect(
        fertilizerListing({'shop': 'agrarian', 'agrarian': 'seed;fertilizer'}),
        isTrue);
    expect(fertilizerListing({'shop': 'agrarian', 'name': 'खत विक्री केंद्र'}),
        isTrue);
    expect(
        fertilizerListing(
            {'shop': 'agrarian', 'name': 'Seeds', 'agrarian': 'seeds'}),
        isFalse);
    expect(fertilizerListing({'shop': 'cafe', 'name': 'Fertilizer Cafe'}),
        isFalse);
  });
  test('Sort, bound and deduplicate OSM nodes and building centres', () {
    Map place(String name, double latitude) => {
          'tags': {'name': name, 'shop': 'agrarian'},
          'center': {'lat': latitude, 'lon': 75}
        };
    final results = nearbyDealers([
      place('A Fertilisers', 19.02),
      place('B Fertilizers', 19.01),
      place('A Fertilisers', 19.0201),
      place('D Fertilizers', 20),
      {}
    ], 19, 75);
    expect(results.map((e) => e.name), ['B Fertilizers', 'A Fertilisers']);
  });
  test('Photo alone conveys no invented context', () {
    expect(fieldContext(), '{}');
    expect(fieldContext(crop: '  ', water: 'Unsure', notes: '  '), '{}');
    expect(fieldContext(notes: 'yellow tips', soil: {'pH': '6.4'}),
        contains('yellow tips'));
    expect(
        fieldContext(crop: 'Cotton', pattern: 'A patch'), contains('A patch'));
  });
  test('Historical harvest uses hectares and the two selected state rates only',
      () {
    expect(harvestKg('Wheat', 'Maharashtra', .04), closeTo(76.94, .0001));
    expect(harvestKg('Soyabean', 'Maharashtra', 1), 1185.5);
    expect(harvestKg('Rice', 'Maharashtra', 1), 2286.5);
    expect(harvestKg('Wheat', 'Kerala', 1), isNull);
    expect(harvestKg('Rice', 'Punjab', double.nan), isNull);
    expect(rainNumber(-0.0), '0.00');
    expect(rainNumber(.004), isNot('0.00'));
  });
  test('New regional guides and fortified SSP respect label limits', () {
    expect(
        CropGuide.values.map((g) => g.region).toSet(),
        containsAll([
          'Maharashtra',
          'Tamil Nadu',
          'Kerala',
          'Delhi',
          'Haryana',
          'Nagaland',
          'Punjab',
          'Jharkhand'
        ]));
    final v = CropGuide.vidarbhaSoy.estimate(1, hectares: true)!;
    expect(v.ssp, 375);
    expect(v.supplied(SspLabel.boron).boron, (.75, 1.125));
    expect(v.supplied(SspLabel.zinc).boron, isNull);
    expect(v.supplied(SspLabel.boron).zinc, isNull);
    expect(CropGuide.jharkhandLate.n, 90);
    expect(CropGuide.modanLocal.p, 20);
    expect(CropGuide.nagalandMaize.k, 40);
  });
  testWidgets(
      'Choose a crop and state on a compact handset and retain the benchmark across languages',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 720));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    const page =
        Scaffold(body: SingleChildScrollView(child: HarvestPanel(area: .04)));
    await tester.pumpWidget(localized(const Locale('en'), page));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FarmPicker<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Wheat'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FarmPicker<String>).last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Maharashtra');
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(
        of: find.byType(ListTile), matching: find.text('Maharashtra')));
    await tester.pumpAndSettle();
    for (final locale in AppLocalizations.supportedLocales) {
      final l = lookupAppLocalizations(locale);
      await tester.pumpWidget(localized(locale, page));
      await tester.pumpAndSettle();
      expect(find.text('≈ 76.9 kg'), findsOneWidget);
      expect(find.text(l.harvestNote), findsOneWidget);
      for (final g in CropGuide.values) {
        expect(guideTitle(l, g), isNot(contains('null')));
      }
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets(
      'State change clears the previous crop, estimates and retailer view',
      (tester) async {
    const locale = Locale('en');
    final l = lookupAppLocalizations(locale);
    await tester
        .pumpWidget(localized(locale, const FertilizerCalculatorPage()));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.allRegions));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.stateJharkhand));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.chooseGuide));
    await tester.pumpAndSettle();
    expect(find.textContaining(l.stateMaharashtra), findsNothing);
    await tester.tap(find.textContaining(l.lateWheat));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '1');
    await tester.pumpAndSettle();
    expect(find.text('187.50 kg'), findsOneWidget);
    await tester.tap(find.text(l.stateJharkhand));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.stateMaharashtra));
    await tester.pumpAndSettle();
    expect(find.text(l.showShop), findsNothing);
    expect(find.text('187.50 kg'), findsNothing);
    expect(find.text(l.chooseGuide), findsOneWidget);
  });
}
