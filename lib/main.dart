  import 'package:annadaauth1/screens/splash_screen.dart';
  import 'package:flutter/material.dart';
  import 'package:firebase_core/firebase_core.dart';
  import 'package:firebase_auth/firebase_auth.dart';
  import 'package:shared_preferences/shared_preferences.dart';

  import 'screens/login_page.dart';
  import 'screens/home_page.dart';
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

      if (langCode != null) {
        setState(() {
          _locale = Locale(langCode);
        });
      }
    }

    void setLocale(String langCode) async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('selected_language', langCode);

      setState(() {
        _locale = Locale(langCode);
      });
    }

    @override
    Widget build(BuildContext context) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: _locale?.languageCode == 'sa'
            ? const Locale('en')
            : _locale,

        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],

        supportedLocales: const [
          Locale('en'),
          Locale('hi'),
          Locale('mr'),
          Locale('gu'),
          Locale('pa'),
          Locale('bn'),
          Locale('ta'),
          Locale('te'),
          Locale('kn'),
          Locale('ml'),
          Locale('or'),
          Locale('as'),
          Locale('ur'),
          Locale('sa'),
        ],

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