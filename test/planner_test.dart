import 'package:annadaauth1/screens/field_plan.dart';
import 'package:annadaauth1/screens/fertilizer_plan.dart';
import 'package:annadaauth1/screens/Fertilizer_Calculator.dart';
import 'package:annadaauth1/screens/tutorial.dart';
import 'package:annadaauth1/services/auto_translate_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'language_switch_test.dart' show localized;

void main() {
  const en = Locale('en');
  final l = lookupAppLocalizations(en);
  test('All guides are selectable and all nutrient schedules balance', () {
    final guides = CropGuide.values;
    debugPrint(
        '${guides.length} plans, ${guides.map((g) => g.region).toSet().length} regions, ${guides.where((g) => g.splits.isNotEmpty).length} schedules, ${fieldCrops.length} crops, ${farmerLessons(l).length} lessons');
    for (final locale in AppLocalizations.supportedLocales) {
      final loc = lookupAppLocalizations(locale);
      expect(loc.regionNames.length, 36);
      expect(
          farmerLessons(loc)
              .where((lesson) => lesson.topic != Topic.regional)
              .length,
          greaterThanOrEqualTo(28));
      for (final guide in guides) {
        expect(loc.regionNames, contains(guide.region));
        expect(fieldCrops, contains(guide.crop));
        expect(guideTitle(loc, guide), isNot(contains('null')));
      }
    }
    for (final g in guides.where((g) => g.splits.isNotEmpty)) {
      expect(g.splits.fold<double>(0, (t, s) => t + s.n), g.n, reason: g.name);
      expect(g.splits.fold<double>(0, (t, s) => t + s.p), g.p, reason: g.name);
      expect(g.splits.fold<double>(0, (t, s) => t + s.k), g.k, reason: g.name);
    }
    expect(CropGuide.marathIrr.splits, isEmpty);
    expect(
        splitDates(DateTime(2026, 12, 31), '30–35', (d) => d.toIso8601String()),
        contains('2027-02-04'));
  });
  test('Adviser plan rejects invalid rates and respects omitted nutrients', () {
    for (final x in [-2.0, double.infinity, double.nan, 0.0]) {
      expect(convertNutrients(1, true, x, 0, 0), isNull);
    }
    expect(
        convertNutrients(1, true, 0, 16, 0), (urea: 0.0, ssp: 100.0, mop: 0.0));
  });
  testWidgets('An unsupported combination never borrows another state’s dose',
      (tester) async {
    await tester.pumpWidget(localized(en, const FertilizerCalculatorPage()));
    await tester.pumpAndSettle();
    Future<void> select(String title, String item) async {
      await tester.ensureVisible(find.text(title).first);
      await tester.tap(find.text(title).first);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, item);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ListTile, item).first);
      await tester.pumpAndSettle();
    }

    await select(l.allRegions, 'Goa');
    await select(l.selectCrop, 'Wheat');
    expect(find.text(l.missingGuide), findsOneWidget);
    expect(find.text(l.showShop), findsNothing);
    await tester.ensureVisible(find.text(l.adviserPlan));
    await tester.tap(find.text(l.adviserPlan));
    await tester.pumpAndSettle();
    expect(find.byType(TextFormField), findsAtLeastNWidgets(4));
  });
  testWidgets('Search the guide and open retailer instructions',
      (tester) async {
    await tester.pumpWidget(localized(en, const TutorialPage()));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), l.showShop);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ExpansionTile, l.showShop));
    await tester.pumpAndSettle();
    expect(find.text(l.shopLabel), findsOneWidget);
  });
  testWidgets('Regional lesson opens its own planner with dated splits',
      (tester) async {
    final lesson = farmerLessons(l)
        .singleWhere((e) => e.title == guideTitle(l, CropGuide.marathRain));
    await tester.pumpWidget(localized(en, lesson.open!));
    await tester.pumpAndSettle();
    expect(find.text(l.sowingDays), findsOneWidget);
    expect(find.text('60 d'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '2');
    await tester.pumpAndSettle();
    expect(find.text('96.00 · 120.00 · 120.00'), findsOneWidget);
    expect(find.text('521.74 kg'), findsOneWidget);
  });
}
