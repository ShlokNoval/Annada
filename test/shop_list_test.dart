import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:annadaauth1/screens/Fertilizer_Calculator.dart';
import 'package:annadaauth1/screens/shop_list.dart';
import 'package:annadaauth1/screens/fertilizer_plan.dart';
import 'package:annadaauth1/screens/farm_picker.dart';
import 'language_switch_test.dart' show localized;

void main() {
  const en = Locale('en');
  final l = lookupAppLocalizations(en);
  test('Label supply uses full precision and never assumes undeclared zinc',
      () {
    final w = CropGuide.timelyWheat.estimate(1, hectares: true)!;
    final plain = w.supplied(SspLabel.standard);
    expect(plain.n, closeTo(120, 1e-8));
    expect(plain.phosphate, 60);
    expect(plain.potash, 40);
    expect(plain.sulphur, 41.25);
    expect(plain.calcium, isNull);
    expect(plain.zinc, isNull);
    expect(w.supplied(SspLabel.calcium).zinc, isNull);
    final fortified = w.supplied(SspLabel.zinc);
    expect(fortified.calcium, 71.25);
    expect(fortified.zinc, 1.875);
    expect(fortified.phosphate, plain.phosphate);
  });
  testWidgets(
      'Open shop list and record a zinc deficiency without adding a dose',
      (tester) async {
    await tester.pumpWidget(localized(en, const FertilizerCalculatorPage()));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.chooseGuide));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining(l.timelyWheat));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '1');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(l.showShop));
    await tester.tap(find.text(l.showShop));
    await tester.pumpAndSettle();
    expect(find.text('375.00 kg'), findsOneWidget);
    await tester.tap(find.byTooltip(l.shopRatings));
    await tester.pumpAndSettle();
    final zinc = find.byType(FarmPicker<String>).at(4);
    await tester.ensureVisible(zinc);
    await tester.tap(zinc);
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.ratingDeficient));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.shopSave));
    await tester.pumpAndSettle();
    expect(find.textContaining(l.shopCheck), findsOneWidget);
    expect(find.text(l.ratingDeficient), findsOneWidget);
    expect(find.text('375.00 kg'), findsOneWidget);
    expect(find.text('1.88 kg'), findsNothing);
    final choice = find.byType(FarmPicker<SspLabel>);
    await tester.ensureVisible(choice);
    await tester.pumpAndSettle();
    await tester.tap(choice);
    await tester.pumpAndSettle();
    await tester.tap(find.text(SspLabel.zinc.analysis));
    await tester.pumpAndSettle();
    expect(find.text('1.88 kg'), findsOneWidget);
    expect(find.text(l.shopFortified), findsOneWidget);
  });
  testWidgets(
      'Shop list keeps quantities and ratings through 14 languages on small screens',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final details = ShopDetails()..label = SspLabel.zinc;
    details.ratings['Boron (B)'] = 'Low';
    for (final locale in AppLocalizations.supportedLocales) {
      final loc = lookupAppLocalizations(locale);
      await tester.pumpWidget(localized(
          locale,
          ShopList(
              title: (l) => guideTitle(l, CropGuide.timelyWheat),
              area: '1',
              hectares: true,
              weights: CropGuide.timelyWheat.estimate(1, hectares: true)!,
              details: details)));
      await tester.pumpAndSettle();
      expect(find.text(loc.shopMicro), findsOneWidget);
      expect(find.text(loc.ratingLow), findsOneWidget);
      expect(find.text('1.88 kg'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });
}
