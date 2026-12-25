import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:annadaauth1/screens/mandi_prices_page.dart';
import 'package:annadaauth1/screens/quick_tour.dart';
import 'package:annadaauth1/screens/news_stamp.dart';
import 'package:annadaauth1/screens/Fertilizer_Calculator.dart';
import 'package:annadaauth1/screens/notification_service.dart';
import 'package:annadaauth1/screens/farm_picker.dart';
import 'language_switch_test.dart' show localized;

void main() {
  const en = Locale('en');
  final l = lookupAppLocalizations(en);
  testWidgets(
      'Mandi dropdowns keep official filter values and accept only listed options',
      (tester) async {
    dotenv.loadFromString(envString: 'DATA_GOV_IN_API_KEY=test-only');
    final requests = <Uri>[];
    await http.runWithClient(() async {
      await tester.pumpWidget(localized(en, const MandiPricesPage()));
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsNothing);
      for (final (i, term) in [(0, 'Wheat'), (1, 'Maharashtra')]) {
        await tester.tap(find.byType(FarmPicker<String>).at(i));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), term);
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(ListTile, term));
        await tester.pumpAndSettle();
      }
    },
        () => MockClient((r) async {
              requests.add(r.url);
              return http.Response('{"status":"ok","records":[]}', 200);
            }));
    expect(requests.last.queryParameters['filters[commodity]'], 'Wheat');
    expect(
        requests.last.queryParameters['filters[state.keyword]'], 'Maharashtra');
  });
  testWidgets('Tour next and skip work on a small screen', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 580));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(localized(
        en,
        Builder(
            builder: (context) => Scaffold(
                body: TextButton(
                    onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const QuickTour(replay: true))),
                    child: const Text('open'))))));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.next));
    await tester.pumpAndSettle();
    expect(find.text(l.cropDetection), findsOneWidget);
    await tester.tap(find.text(l.skipTour));
    await tester.pumpAndSettle();
    expect(find.text('open'), findsOneWidget);
  });
  testWidgets('News renders source, date and local time as separate fields',
      (tester) async {
    await tester.pumpWidget(localized(
        en,
        const Scaffold(
            body: NewsStamp(
                {'source': 'Paper', 'publishedAt': '2026-12-12T08:30:00Z'}))));
    await tester.pumpAndSettle();
    expect(find.byType(Text), findsNWidgets(3));
    expect(find.textContaining('T08:'), findsNothing);
  });
  testWidgets('Fertilizer purchases need only one area and a matching guide',
      (tester) async {
    await tester.pumpWidget(localized(en, const FertilizerCalculatorPage()));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.chooseGuide));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining(l.timelyWheat));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);
    await tester.enterText(find.byType(TextField), '2');
    await tester.pumpAndSettle();
    expect(find.text('521.74 kg'), findsOneWidget);
    expect(find.text('750.00 kg'), findsOneWidget);
    await tester.tap(find.byType(FarmPicker<bool>));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.acre));
    await tester.pumpAndSettle();
    expect(find.text('303.51 kg'), findsOneWidget);
    await tester.tap(find.byType(FarmPicker<String>));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text(l.otherGuide), 100,
        scrollable: find
            .descendant(
                of: find.byType(BottomSheet), matching: find.byType(Scrollable))
            .last);
    await tester.tap(find.text(l.otherGuide));
    await tester.pumpAndSettle();
    expect(find.text(l.missingGuide), findsOneWidget);
    expect(find.text('303.51 kg'), findsNothing);
  });
  test('Reminder IDs are stable and separate from weather alerts', () {
    expect(NotificationService.taskId('taskA'), isNot(0));
    expect(NotificationService.taskId('taskA'),
        isNot(NotificationService.taskId('taskB')));
  });

  testWidgets(
      'Android task scheduling uses UTC and cancellation targets the same alert',
      (tester) async {
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    const channel = MethodChannel('dexterous.com/flutter/local_notifications');
    final calls = <MethodCall>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      if ([
        'initialize',
        'requestNotificationsPermission',
        'canScheduleExactNotifications'
      ].contains(call.method)) return true;
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    final due = DateTime.now().add(const Duration(days: 1));
    expect(await NotificationService.schedule('abc', 'Check field', due, l),
        isTrue);
    await NotificationService.cancelTask('abc');
    final job =
        calls.singleWhere((c) => c.method == 'zonedSchedule').arguments as Map;
    expect(job['body'], 'Check field');
    expect(job['timeZoneName'], 'UTC');
    expect(job['id'], calls.last.arguments['id']);
    expect(calls.last.method, 'cancel');
  });
}
