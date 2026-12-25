import 'package:annadaauth1/screens/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/login_page.dart';
import 'package:flutter/cupertino.dart' show CupertinoLocalizations;
import 'screens/main_navigation.dart';

import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'package:flutter_map_tile_caching/flutter_map_tile_caching.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: ".env");
  await Firebase.initializeApp();

  // ✅ FMTC v9 Initialization
  try {
    await FMTCObjectBoxBackend().initialise();

    // Create the store
    final mapStore = FMTCStore('mapStore');
    await mapStore.manage.create();

    debugPrint("✅ FMTC Store 'mapStore' created successfully");
  } catch (e) {
    debugPrint("⚠️ FMTC Initialization Error: $e");
  }

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  static _MyAppState? of(BuildContext context) =>
      context.findAncestorStateOfType<_MyAppState>();

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Locale? _locale;

  @override
  void initState() {
    super.initState();
    _loadSavedLanguage();
  }

  Future<void> _loadSavedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    String? langCode = prefs.getString('selected_language');

    if (mounted &&
        _locale == null &&
        langCode != null &&
        AppLocalizations.supportedLocales.contains(Locale(langCode))) {
      setState(() {
        _locale = Locale(langCode);
      });
    }
  }

  Future<void> setLocale(String langCode) async {
    final locale = Locale(langCode);
    if (!AppLocalizations.supportedLocales.contains(locale)) return;
    setState(() => _locale = locale);
    final prefs = await SharedPreferences.getInstance();
    if (_locale == locale) await prefs.setString('selected_language', langCode);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff21633c)),
          scaffoldBackgroundColor: const Color(0xfff8faf6),
          inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: Colors.white,
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xffa3b9a9)))),
          filledButtonTheme: FilledButtonThemeData(
              style: FilledButton.styleFrom(
                  minimumSize: const Size(48, 50),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14))))),
      locale: _locale ?? const Locale('en'),
      localizationsDelegates: appDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const SplashScreen(),
    );
  }
}

// AuthWrapper remains the same
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasData) {
          return const MainNavigationPage();
        }

        return const LoginPage();
      },
    );
  }
}

// Flutter does not ship all framework translations for Sanskrit. Keep the
// selected app locale and use Hindi for missing platform controls only.
const appDelegates = <LocalizationsDelegate<dynamic>>[
  AppLocalizations.delegate,
  _FrameworkDelegate<MaterialLocalizations>(
      GlobalMaterialLocalizations.delegate),
  _FrameworkDelegate<WidgetsLocalizations>(GlobalWidgetsLocalizations.delegate),
  _FrameworkDelegate<CupertinoLocalizations>(
      GlobalCupertinoLocalizations.delegate),
];

class _FrameworkDelegate<T> extends LocalizationsDelegate<T> {
  const _FrameworkDelegate(this.delegate);
  final LocalizationsDelegate<T> delegate;
  @override
  bool isSupported(Locale locale) =>
      delegate.isSupported(locale) || locale.languageCode == 'sa';
  @override
  Future<T> load(Locale locale) =>
      delegate.load(delegate.isSupported(locale) ? locale : const Locale('hi'));
  @override
  bool shouldReload(_FrameworkDelegate<T> old) => false;
}
