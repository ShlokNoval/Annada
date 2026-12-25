import 'dart:async';
import 'dart:convert';

import 'package:annadaauth1/screens/news_service.dart';
import 'package:annadaauth1/screens/gemini_page.dart';
import 'package:annadaauth1/main.dart';
import 'package:annadaauth1/screens/Fertilizer_Calculator.dart';
import 'package:annadaauth1/screens/image_detection.dart';
import 'package:annadaauth1/screens/language_selection_screen.dart';
import 'package:annadaauth1/screens/mandi_prices_page.dart';
import 'package:annadaauth1/screens/soil_card_page.dart';
import 'package:annadaauth1/screens/tutorial.dart';
import 'package:annadaauth1/screens/yojna_page.dart';
import 'package:annadaauth1/services/auto_translate_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget localized(Locale locale, Widget page) => MaterialApp(
    locale: locale,
    localizationsDelegates: appDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: page);

void main() {
  testWidgets('Switch all supported languages on existing crop and soil forms',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 740));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    for (final locale in AppLocalizations.supportedLocales) {
      final loc = lookupAppLocalizations(locale);
      await tester.pumpWidget(localized(locale, const ImageDetectionPage()));
      await tester.pumpAndSettle();
      if (locale == AppLocalizations.supportedLocales.first) {
        await tester.tap(find.text(loc.optionalField));
        await tester.pumpAndSettle();
      }
      expect(find.text(loc.soilAdd), findsOneWidget, reason: locale.toString());
      expect(find.text(loc.symptomLocation), findsOneWidget);
      expect(
          Localizations.localeOf(
              tester.element(find.byType(ImageDetectionPage))),
          locale);
      expect(loc.responseInstruction, contains(loc.languageName));
      if (locale.languageCode != 'en')
        expect(loc.languageName, isNot('English'));
      expect(tester.takeException(), isNull, reason: locale.toString());
    }
    for (final locale in AppLocalizations.supportedLocales) {
      final loc = lookupAppLocalizations(locale);
      await tester.pumpWidget(localized(
          locale, const SoilCardPage(initial: {'Nitrogen (N)': 'Low'})));
      await tester.pumpAndSettle();
      expect(find.text(loc.soilAcidity), findsOneWidget);
      expect(find.textContaining(loc.labFlag), findsOneWidget);
      expect(find.textContaining(loc.nutrientN), findsWidgets);
      expect(tester.takeException(), isNull, reason: locale.toString());
    }
  });
  testWidgets(
      'Preserve the selected crop across languages and translate API errors',
      (tester) async {
    dotenv.loadFromString(envString: 'DATA_GOV_IN_API_KEY=test-only');
    final requests = <Uri>[];
    await http.runWithClient(() async {
      for (final locale in AppLocalizations.supportedLocales) {
        final loc = lookupAppLocalizations(locale);
        await tester.pumpWidget(localized(locale, const MandiPricesPage()));
        await tester.pumpAndSettle();
        expect(find.text(loc.cropOnion), findsOneWidget);
        expect(find.text(loc.feedLimit), findsOneWidget);
        expect(find.text(loc.searchPrices), findsOneWidget);
      }
    },
        () => MockClient((request) async {
              requests.add(request.url);
              return http.Response('', 429);
            }));
    expect(requests.single.queryParameters['filters[commodity]'], 'Onion');
  });
  testWidgets(
      'Switching languages refreshes guides, schemes and calculator results',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 740));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    for (final page in const [
      TutorialPage(),
      YojnaPage(),
      FertilizerCalculatorPage()
    ]) {
      for (final locale in AppLocalizations.supportedLocales) {
        final loc = lookupAppLocalizations(locale);
        await tester.pumpWidget(localized(locale, page));
        await tester.pumpAndSettle();
        if (page is TutorialPage)
          expect(find.text(loc.farmersGuideTitle), findsOneWidget);
        if (page is YojnaPage)
          expect(find.text(loc.prepareStatus), findsWidgets);
        if (page is FertilizerCalculatorPage) {
          if (locale == AppLocalizations.supportedLocales.first) {
            await tester.tap(find.text(loc.chooseGuide));
            await tester.pumpAndSettle();
            await tester.tap(find.textContaining(loc.timelyWheat));
            await tester.pumpAndSettle();
            await tester.enterText(find.byType(TextField), '2');
            await tester.pumpAndSettle();
          }
          expect(find.text('750.00 kg'), findsOneWidget);
          expect(find.text(loc.sspProduct), findsOneWidget);
        }
        expect(tester.takeException(), isNull, reason: locale.toString());
      }
    }
  });
  testWidgets(
      'The app persists language changes without routing Sanskrit to English',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(LanguageSelectionScreen));
    for (final code in ['mr', 'ur', 'sa', 'en']) {
      await MyApp.of(context)!.setLocale(code);
      await tester.pumpAndSettle();
      expect(Localizations.localeOf(context).languageCode, code);
      expect(find.text(lookupAppLocalizations(Locale(code)).continueButton),
          findsOneWidget);
      expect(
          (await SharedPreferences.getInstance())
              .getString('selected_language'),
          code);
    }
  });

  testWidgets('Keep checked steps when a scheme dialog changes language',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 740));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final hi = lookupAppLocalizations(const Locale('hi'));
    await tester.pumpWidget(localized(const Locale('hi'), const YojnaPage()));
    await tester.pumpAndSettle();
    await tester.tap(find.text(hi.prepareStatus).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(hi.identityReady));
    await tester.pumpAndSettle();
    for (final locale in AppLocalizations.supportedLocales) {
      await tester.pumpWidget(localized(locale, const YojnaPage()));
      await tester.pumpAndSettle();
      expect(find.text(lookupAppLocalizations(locale).identityReady),
          findsOneWidget);
      expect(
          tester
              .widget<CheckboxListTile>(find.byType(CheckboxListTile).first)
              .value,
          isTrue);
      expect(tester.takeException(), isNull, reason: locale.toString());
    }
  });

  test(
      'Localize public news by language, with a local error for unavailable translation',
      () async {
    dotenv.loadFromString(envString: 'NEWS_API_KEY=test-only');
    final queries = <String>[];
    final service = NewsService();
    await http.runWithClient(() async {
      for (final code in ['hi', 'mr', 'hi', 'ta', 'en']) {
        final loc = lookupAppLocalizations(Locale(code));
        final article =
            (await service.fetchFarmingNews(loc, crop: 'Rice')).single;
        expect(
            article['title'],
            switch (code) {
              'en' => 'Rain',
              'ta' => loc.newsTranslationFailed,
              _ => loc.rainfallLabel
            });
        expect(article['source'], 'Public source');
      }
    },
        () => MockClient((request) async {
              if (request.url.host == 'newsapi.org') {
                return http.Response(
                    jsonEncode({
                      'articles': [
                        {
                          'title': 'Rain',
                          'source': {'name': 'Public source'},
                          'urlToImage': 'x',
                          'url': 'y'
                        }
                      ]
                    }),
                    200);
              }
              final code = request.url.queryParameters['tl']!;
              queries.add(code);
              if (code == 'ta') return http.Response('', 503);
              return http.Response.bytes(
                  utf8.encode(jsonEncode([
                    [
                      [lookupAppLocalizations(Locale(code)).rainfallLabel]
                    ]
                  ])),
                  200);
            }));
    expect(queries, ['hi', 'mr', 'ta']);
  });

  testWidgets('Assistant requests and UTF-8 replies follow the active language',
      (tester) async {
    dotenv.loadFromString(envString: 'GEMINI_API_KEY=test-only');
    final sent = <String>[];
    await http.runWithClient(() async {
      for (final code in ['hi', 'mr', 'ur']) {
        final loc = lookupAppLocalizations(Locale(code));
        await tester.pumpWidget(localized(Locale(code), const GeminiPage()));
        await tester.pumpAndSettle();
        await tester.tap(find.text(loc.faq1));
        await tester.pumpAndSettle();
        expect(sent.last, loc.responseInstruction);
        expect(find.text(loc.rainfallLabel, findRichText: true), findsWidgets);
      }
    },
        () => MockClient((request) async {
              sent.add(jsonDecode(utf8.decode(request.bodyBytes))[
                  'system_instruction']['parts'][0]['text']);
              final loc = lookupAppLocalizations(
                  Locale(['hi', 'mr', 'ur'][sent.length - 1]));
              return http.Response.bytes(
                  utf8.encode(jsonEncode({
                    'candidates': [
                      {
                        'content': {
                          'parts': [
                            {'text': loc.rainfallLabel}
                          ]
                        }
                      }
                    ]
                  })),
                  200);
            }));
  });

  test('Reject replies entirely in another script', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final loc = lookupAppLocalizations(locale);
      expect(loc.matchesScript(loc.faq1), isTrue, reason: locale.toString());
      if (locale.languageCode != 'en')
        expect(loc.matchesScript('Water the field'), isFalse);
    }
  });

  testWidgets('A late reply is kept with the original chat language',
      (tester) async {
    dotenv.loadFromString(envString: 'GEMINI_API_KEY=test-only');
    final pending = Completer<http.Response>();
    final hi = lookupAppLocalizations(const Locale('hi'));
    await http.runWithClient(() async {
      await tester
          .pumpWidget(localized(const Locale('hi'), const GeminiPage()));
      await tester.pumpAndSettle();
      await tester.tap(find.text(hi.faq1));
      await tester.pump();
      await tester
          .pumpWidget(localized(const Locale('ta'), const GeminiPage()));
      await tester.pumpAndSettle();
      pending.complete(http.Response.bytes(
          utf8.encode(jsonEncode({
            'candidates': [
              {
                'content': {
                  'parts': [
                    {'text': hi.rainfallLabel}
                  ]
                }
              }
            ]
          })),
          200));
      await tester.pumpAndSettle();
      expect(find.text(hi.rainfallLabel, findRichText: true), findsNothing);
      await tester
          .pumpWidget(localized(const Locale('hi'), const GeminiPage()));
      await tester.pumpAndSettle();
      expect(find.text(hi.rainfallLabel, findRichText: true), findsWidgets);
    }, () => MockClient((request) => pending.future));
  });
}
