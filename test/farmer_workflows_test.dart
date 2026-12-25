import 'dart:convert';
import 'package:annadaauth1/features/yield_predictor/screens/map_screen.dart';
import 'package:latlong2/latlong.dart';
import 'package:annadaauth1/screens/image_detection.dart';
import 'package:annadaauth1/screens/mandi_prices_page.dart';
import 'package:annadaauth1/screens/soil_card_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  testWidgets('A dry fortnight renders fourteen zero rainfall bars',
      (tester) async {
    final client = MockClient((request) async {
      final start = DateTime.parse(request.url.queryParameters['start']!);
      final values = {
        for (var i = 0; i < 14; i++)
          start
              .add(Duration(days: i))
              .toIso8601String()
              .split('T')
              .first
              .replaceAll('-', ''): 0
      };
      return http.Response(
          jsonEncode({
            'parameters': {
              'PRECTOTCORR': {'units': 'mm/day'}
            },
            'properties': {
              'parameter': {'PRECTOTCORR': values}
            }
          }),
          200);
    });
    await http.runWithClient(() async {
      await tester.pumpWidget(const MaterialApp(
          localizationsDelegates: [AppLocalizations.delegate],
          home: Scaffold(
              body: RainfallDialog(
                  point: LatLng(19.8, 75.8),
                  landName: 'Test plot',
                  areaHectares: 1))));
      await tester.pumpAndSettle();
    }, () => client);
    await tester.ensureVisible(find.text('Daily rainfall (mm)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Daily rainfall (mm)'));
    await tester.pumpAndSettle();
    final bars = tester.widgetList<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator));
    expect(bars, hasLength(14));
    expect(bars.every((bar) => bar.value == 0), isTrue);
  });

  testWidgets('Market prices appear directly and can be filtered by market',
      (tester) async {
    dotenv.loadFromString(envString: 'DATA_GOV_IN_API_KEY=test-only');
    final row = {
      'state': 'S',
      'district': 'D',
      'market': 'West',
      'commodity': 'Onion',
      'variety': 'Red',
      'grade': 'Local',
      'arrival_date': '13/12/2026',
      'modal_price': 2000
    };
    final client = MockClient((request) async {
      expect(request.url.host, 'api.data.gov.in');
      expect(request.url.queryParameters['api-key'], 'test-only');
      return http.Response(
          jsonEncode({
            'status': 'ok',
            'total': 3,
            'records': [
              row,
              {...row, 'market': 'East', 'modal_price': 2100},
              {...row, 'market': 'North', 'commodity': 'Onion Green'}
            ]
          }),
          200);
    });
    await http.runWithClient(() async {
      await tester.pumpWidget(const MaterialApp(
          localizationsDelegates: [AppLocalizations.delegate],
          home: MandiPricesPage()));
      await tester.pumpAndSettle();
    }, () => client);
    expect(find.textContaining('2 quotes loaded'), findsOneWidget);
    expect(find.text('East'), findsOneWidget);
    expect(find.textContaining('₹2,100'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(find.text('North'), findsNothing);
    await tester.tap(find.byIcon(Icons.search));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'west');
    await tester.pumpAndSettle();
    expect(find.text('East'), findsNothing);
    expect(find.text('West'), findsOneWidget);
    expect(find.textContaining('₹2,000'), findsOneWidget);
  });

  testWidgets('Crop assessment can attach and remove a validated soil reading',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(
        localizationsDelegates: [AppLocalizations.delegate],
        home: ImageDetectionPage()));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ExpansionTile));
    await tester.pumpAndSettle();
    final add = find.text('Add Soil Health Card readings');
    await tester.ensureVisible(add);
    await tester.tap(add);
    await tester.pumpAndSettle();
    final ph = find.widgetWithText(TextFormField, 'Soil pH');
    await tester.enterText(ph, '15');
    await tester.pumpAndSettle();
    expect(find.text('Check the value and units'), findsOneWidget);
    await tester.enterText(ph, '6.8');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    final attach = find.text('Attach current readings to crop assessment');
    await tester.ensureVisible(find.byType(FilledButton));
    await tester.pumpAndSettle();
    await tester.tap(attach);
    await tester.pumpAndSettle();
    expect(find.text('Soil pH: 6.8'), findsOneWidget);
    await tester
        .ensureVisible(find.widgetWithText(TextButton, 'Remove readings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove readings'));
    await tester.pumpAndSettle();
    expect(find.text('Soil pH: 6.8'), findsNothing);
  });
  testWidgets('Carbon change requires comparable samples and distinct dates',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(
        localizationsDelegates: [AppLocalizations.delegate],
        home: SoilCardPage(initial: {
          'Organic carbon (%)': '0.7',
          'Earlier organic carbon (%)': '0.5',
          'Sample date': '2026-06-01',
          'Earlier sample date': '2025-06-01'
        })));
    await tester.tap(find.text('Compare organic carbon over time'));
    await tester.pumpAndSettle();
    expect(find.textContaining('percentage points'), findsNothing);
    await tester.ensureVisible(find.byType(Checkbox));
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    expect(find.textContaining('0.200 percentage points'), findsOneWidget);
  });
}
