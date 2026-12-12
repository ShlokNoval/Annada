import 'package:annadaauth1/main.dart';
import 'package:annadaauth1/screens/language_selection_screen.dart';
import 'package:annadaauth1/screens/splash_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('First launch opens language selection after the splash screen',
      (tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const MyApp());
    expect(find.byType(SplashScreen), findsOneWidget);

    await tester.pumpAndSettle();

    expect(find.byType(LanguageSelectionScreen), findsOneWidget);
    expect(find.byType(SplashScreen), findsNothing);
  });
}
