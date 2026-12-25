import 'news_stamp.dart';
import '../services/auto_translate_service.dart';
import 'mandi_prices_page.dart';
import 'package:annadaauth1/screens/tutorial.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../screens/weather_service.dart';
import '../screens/Fertilizer_Calculator.dart';
import '../screens/profile_page.dart';
import '../screens/yojna_page.dart';
import '../screens/notification_service.dart';
import '../screens/image_detection.dart';
import '../screens/news_service.dart';
import 'dart:async';
import '../services/firestore_service.dart';
import 'todo_page.dart';

import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../models/circle_data.dart';
import '../screens/data_screen.dart';
import '../screens/select_circle_screen.dart';
import '../features/yield_predictor/screens/map_screen.dart';

// ─── VOICE CONTROL (IMPROVED - Much more reliable) ─────────────────────
import 'package:speech_to_text/speech_to_text.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:permission_handler/permission_handler.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  double fabX = 20;
  double fabY = 500;

  final List<CircleData> availableCircles = [
    CircleData(
      name: "Tomato",
      imageUrl: "assets/images/tomato.png",
      description: "A red, juicy fruit used widely in salads.",
    ),
    CircleData(
      name: "Potato",
      imageUrl: "assets/images/potato.png",
      description:
          "A starchy root vegetable that is a staple food around the world.",
    ),
    CircleData(
      name: "Wheat",
      imageUrl: "assets/images/wheat.png",
      description:
          "A cereal grain used to make flour for bread, pasta, and pastries.",
    ),
    CircleData(
      name: "Mango",
      imageUrl: "assets/images/mango.png",
      description:
          "A sweet tropical fruit known as the 'king of fruits' in India.",
    ),
    CircleData(
      name: "Rice",
      imageUrl: "assets/images/rice.png",
      description:
          "A cereal grain that is a staple food for over half of the world’s population.",
    ),
    CircleData(
      name: "Cabbage",
      imageUrl: "assets/images/cabbage.png",
      description:
          "A leafy green vegetable used in salads, soups, and pickles.",
    ),
    CircleData(
      name: "Cauliflower",
      imageUrl: "assets/images/Cauliflower.png",
      description:
          "A white flowering vegetable rich in vitamins and used in various dishes.",
    ),
    CircleData(
      name: "Grapes",
      imageUrl: "assets/images/grapes.png",
      description:
          "Small sweet or sour berries often eaten fresh or used to make wine.",
    ),
    for (final crop in [
      'Onion',
      'Cotton',
      'Sugarcane',
      'Maize',
      'Soyabean',
      'Groundnut',
      'Turmeric',
      'Carrot',
      'Banana',
      'Apple',
      'Green Chilli',
      'Brinjal',
      'Garlic',
      'Ginger(Green)',
      'Papaya',
      'Spinach',
      'Orange',
      'Guava',
      'Lemon',
      'Pumpkin'
    ])
      CircleData(
          name: crop,
          imageUrl: crop == 'Brinjal' ? 'assets/images/eggplant.png' : '',
          description: null),
  ];

  final FirestoreService _firestoreService = FirestoreService();
  late Future<Map<String, dynamic>> weatherFuture;
  late Future<List<Map<String, dynamic>>> newsFuture;

  String _userName = "";
  bool _showWelcome = false;
  bool _showWeatherUpdated = false;
  bool _showNewsUpdated = false;

  final PageController _newsPageController = PageController();
  int _currentNewsIndex = 0;

  // ─── VOICE ASSISTANT VARIABLES (unchanged names) ─────────────────────────────
  final SpeechToText _speechToText = SpeechToText();
  final FlutterTts _flutterTts = FlutterTts();

  bool _isListening = false;
  bool _voiceReady = false;
  bool _isSpeaking = false;

  bool _isProcessingCommand = false;
  String? _language;
  AppLocalizations get loc => AppLocalizations.of(context)!;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
    _startNewsAutoSlide();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_language == loc.localeName) return;
    final firstLoad = _language == null;
    _language = loc.localeName;
    weatherFuture = _getWeather();
    newsFuture = _getNews();
    if (firstLoad) {
      _initVoiceAssistant();
    } else {
      _changeVoiceLanguage();
    }
  }

  Future<void> _changeVoiceLanguage() async {
    if (!_voiceReady) return;
    try {
      await _speechToText.stop();
      await _flutterTts.stop();
      if (!mounted) return;
      await _initTts();
      if (mounted && _isListening) await _startListening();
    } catch (_) {
      if (mounted) setState(() => _isListening = false);
    }
  }

  // ─── IMPROVED VOICE INITIALIZATION ────────────────────────────────────────
  Future<void> _initVoiceAssistant() async {
    try {
      await _initSpeech();
      await _initTts();

      if (!mounted) return;

      setState(() {
        _voiceReady = true;
        _isListening = true;
      });

      await _startListening();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _voiceReady = false;
        _isListening = false;
      });
    }
  }

  Future<void> _initSpeech() async {
    final micStatus = await Permission.microphone.request();
    if (!micStatus.isGranted) {
      throw Exception('Microphone permission denied');
    }

    if (!mounted) return;
    final available = await _speechToText.initialize(
      onError: (error) => debugPrint('Speech error: ${error.errorMsg}'),
    );

    if (!available) {
      throw Exception('Speech recognition not available');
    }
  }

  Future<void> _initTts() async {
    await _flutterTts.awaitSpeakCompletion(true);
    await _flutterTts.setLanguage('$_language-IN');
    await _flutterTts.setPitch(1.0);
    await _flutterTts.setSpeechRate(0.55);
  }

  Future<void> _toggleVoiceAssistant() async {
    if (_isListening) {
      await _stopListening();
    } else {
      if (mounted) {
        setState(() {
          _isListening = true;
        });
      }
      await _startListening();
    }
  }

  Future<void> _stopListening() async {
    if (mounted) setState(() => _isListening = false);
    await _speechToText.stop();
  }

  // ─── IMPROVED: Much more reliable listening ───────────────────────────────
  Future<void> _startListening() async {
    if (!_voiceReady || !_isListening || _isSpeaking || _isProcessingCommand) {
      return;
    }

    // Prevent multiple simultaneous listeners
    if (_speechToText.isListening) return;

    final listeningLanguage = _language;
    await _speechToText.listen(
      onResult: (SpeechRecognitionResult result) async {
        if (!mounted ||
            _language != listeningLanguage ||
            _isSpeaking ||
            _isProcessingCommand) return;

        final heard = result.recognizedWords.trim();
        if (heard.isEmpty) return;

        // Process ONLY when user finishes speaking (finalResult)
        if (result.finalResult && heard.isNotEmpty) {
          _isProcessingCommand = true;
          await _processVoiceCommand(heard);
          _isProcessingCommand = false;

          // Auto restart listening after command (small delay)
          if (_isListening && mounted && !_isSpeaking) {
            Future.delayed(const Duration(milliseconds: 600), () {
              if (mounted && _isListening && !_isSpeaking) {
                _startListening();
              }
            });
          }
        }
      },
      localeId: '$_language-IN',
      listenOptions: SpeechListenOptions(
          partialResults: true,
          cancelOnError: false,
          listenMode: ListenMode.dictation),
      listenFor: const Duration(seconds: 20), // Much longer window
      pauseFor: const Duration(seconds: 3), // Better pause detection
    );
  }

  String _normalizeVoiceText(String input) {
    return input
        .toLowerCase()
        .replaceAll(RegExp(r'[^\p{L}\p{M}\p{N}\s]', unicode: true), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  Future<void> _processVoiceCommand(String rawCommand) async {
    final command = _normalizeVoiceText(rawCommand);
    if (command.isEmpty) return;

    // More flexible wake word detection
    final name = _normalizeVoiceText(loc.appTitle);
    final hasWakeWord = (name.isNotEmpty && command.contains(name)) ||
        command.contains('hey annada') ||
        command.contains('annada') ||
        command.contains('hey anna') ||
        command.contains('anna') ||
        command.contains('hey anada');

    final extracted = command
        .replaceAll('hey annada', '')
        .replaceAll('annada', '')
        .replaceAll('hey anna', '')
        .replaceAll('anna', '')
        .replaceAll('hey anada', '')
        .replaceAll(name, '')
        .trim();

    if (hasWakeWord && extracted.isEmpty) {
      await _speak(loc.voiceYes);
      return;
    }

    // If wake word + command in same sentence OR waiting for command
    if (hasWakeWord && extracted.isNotEmpty) {
      await _handleCommand(extracted);
    } else if (extracted.isNotEmpty) {
      // Treat direct command as well (user may skip wake word after first interaction)
      await _handleCommand(command);
    }
  }

  Future<void> _handleCommand(String command) async {
    final normalized = _normalizeVoiceText(command);

    bool matches(String label, List<String> aliases) {
      final phrase = _normalizeVoiceText(label);
      return (phrase.isNotEmpty && normalized.contains(phrase)) ||
          aliases.any(normalized.contains);
    }

    final pages = <(String, List<String>, WidgetBuilder)>[
      (
        loc.fertilizerCalculator,
        ['fertilizer', 'calculator'],
        (_) => const FertilizerCalculatorPage()
      ),
      (
        loc.rainComparison,
        ['yield', 'predictor', 'rainfall', loc.rainfallLabel],
        (_) => const YieldMapScreen()
      ),
      (
        loc.cropDetection,
        ['crop detection', 'detect crop', 'camera'],
        (_) => const ImageDetectionPage()
      ),
      (loc.tutorials, ['tutorial'], (_) => const TutorialPage()),
      (loc.yojna, ['yojna', 'yojana', 'scheme'], (_) => const YojnaPage()),
      (loc.toDoList, ['todo', 'to do', 'task'], (_) => const TodoPage()),
      (loc.profile, ['profile'], (_) => const ProfilePage()),
      (
        loc.market,
        ['mandi', 'market', loc.compareMarkets],
        (_) => const MandiPricesPage()
      ),
    ];
    for (final (label, aliases, page) in pages) {
      if (!matches(label, aliases)) continue;
      await _speak(label);
      if (mounted) Navigator.push(context, MaterialPageRoute(builder: page));
      return;
    }
    if (!mounted) return;
    if (matches(loc.weather, ['weather'])) {
      await _speak(loc.forecastTitle);
      if (mounted) await _showForecast();
    } else if (matches(loc.latestNews, ['news', loc.voiceNews])) {
      await _speak(loc.voiceNews);
      if (mounted) await _refreshNews();
    } else if (matches(loc.voiceBack, ['back', 'previous'])) {
      final canPop = Navigator.canPop(context);
      await _speak(canPop ? loc.voiceBack : loc.voiceHome);
      if (canPop && mounted) Navigator.pop(context);
    } else if (matches(loc.voiceStop, ['stop', 'pause'])) {
      final response = loc.voicePaused;
      await _stopListening();
      await _flutterTts.speak(response);
    } else {
      await _speak(loc.voiceRetry);
    }
  }

  Future<void> _speak(String text) async {
    final shouldResume = _isListening;
    _isSpeaking = true;

    try {
      await _speechToText.stop(); // Stop listening while speaking
      await _flutterTts.speak(text);
    } finally {
      _isSpeaking = false;

      // Resume listening after speaking
      if (shouldResume && mounted) {
        Future.delayed(const Duration(milliseconds: 800), () {
          if (mounted && _isListening && !_isSpeaking) {
            _startListening();
          }
        });
      }
    }
  }

  Future<List<Map<String, dynamic>>> _getNews() =>
      NewsService().fetchFarmingNews(loc);

  Future<Map<String, dynamic>> _getWeather() async {
    final language = loc;
    final service = WeatherService();
    final weather = await service.fetchWeather(language.localeName);
    if (!mounted || language.localeName != _language) return {};
    if (weather['error'] == 'permission')
      return {
        'temp': '—',
        'desc': language.enableLocationWeather,
        'location': language.permissionRequired
      };
    final temp = weather['main']?['temp'];
    final conditions = weather['weather'];
    if (temp is! num || conditions is! List || conditions.isEmpty) {
      return {
        'temp': '—',
        'desc': language.weatherError,
        'location': language.locationUnavailable
      };
    }
    if (temp > 35 || temp < 10) {
      NotificationService.showWeatherAlert(
          language,
          temp > 35 ? language.hotTitle : language.coldTitle,
          '${temp.toStringAsFixed(1)}°C · ${temp > 35 ? language.hotBody : language.coldBody}');
    }
    final code = (conditions.first['id'] as int?) ?? 0;
    final description = switch (code) {
      800 => language.weatherClear,
      >= 801 && <= 804 => language.weatherCloud,
      >= 200 && < 300 => language.weatherStorm,
      >= 300 && < 400 => language.weatherDrizzle,
      500 => language.lightRain,
      501 => language.moderateRain,
      >= 502 && <= 504 => language.heavyRain,
      >= 500 && < 600 => language.rainfallLabel,
      >= 600 && < 700 => language.weatherSnow,
      >= 700 && < 800 => language.weatherFog,
      _ => language.weather,
    };
    return {
      'temp': '$temp°C',
      'desc': description,
      'location': weather['name'] ?? language.locationUnavailable
    };
  }

  Timer? _newsTimer;

  void _startNewsAutoSlide() {
    _newsTimer?.cancel();
    _newsTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      newsFuture.then((articles) {
        if (!mounted || articles.isEmpty || !_newsPageController.hasClients)
          return;
        setState(() {
          _currentNewsIndex = (_currentNewsIndex + 1) % articles.length;
        });
        _newsPageController.animateToPage(
          _currentNewsIndex,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      });
    });
  }

  @override
  void dispose() {
    _speechToText.stop();
    _flutterTts.stop();
    _newsTimer?.cancel();
    _newsPageController.dispose();
    super.dispose();
  }

  Future<void> _loadProfileData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _userName = prefs.getString('userName') ?? "";
      _showWelcome = _userName.isNotEmpty;
    });
  }

  void _dismissWelcome() {
    setState(() => _showWelcome = false);
  }

  Future<void> _launchUrl(String url) async {
    if (url != '#') {
      final Uri uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      }
    }
  }

  Future<void> _refreshWeather() async {
    final weatherService = WeatherService();
    final hasPermission = await weatherService.ensureLocationPermission();
    if (!mounted) return;

    setState(() {
      weatherFuture = hasPermission
          ? _getWeather()
          : Future.value({
              "location": AppLocalizations.of(context)!.permissionRequired,
              "temp": "❌",
              "desc": AppLocalizations.of(context)!.enableLocationWeather,
            });
      _showWeatherUpdated = true;
    });

    await Future.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _showWeatherUpdated = false);
  }

  Future<void> _refreshNews() async {
    setState(() {
      newsFuture = _getNews();
      _showNewsUpdated = true;
    });
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _showNewsUpdated = false);
  }

  Future<void> _showForecast() async {
    final lang = Localizations.localeOf(context).languageCode;
    final forecast = WeatherService().fetchDailyForecast(lang);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _ForecastSheet(
        forecastFuture: forecast,
      ),
    );
  }

  Widget _buildVoiceFloatingButton() {
    return FloatingActionButton(
      backgroundColor: _isListening ? Colors.green.shade700 : Colors.grey,
      onPressed: _toggleVoiceAssistant,
      child: Icon(
        _isListening ? Icons.mic : Icons.mic_off,
        color: Colors.white,
      ),
      tooltip: loc.voiceControl,
    );
  }

  Widget _buildDraggableVoiceButton() {
    final media = MediaQuery.of(context);
    final maxX = media.size.width - 56 - 16;
    final maxY =
        media.size.height - media.padding.top - media.padding.bottom - 56 - 16;

    return Positioned(
      left: fabX,
      top: fabY,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onPanUpdate: (details) {
          setState(() {
            fabX = (fabX + details.delta.dx).clamp(0.0, maxX);
            fabY = (fabY + details.delta.dy).clamp(0.0, maxY);
          });
        },
        child: _buildVoiceFloatingButton(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green.shade50,
      body: Stack(
        fit: StackFit.expand,
        children: [
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_showWelcome)
                    Dismissible(
                      key: const Key('welcome_banner'),
                      direction: DismissDirection.up,
                      onDismissed: (_) => _dismissWelcome(),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                        margin: const EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(
                          color: Colors.green.shade600,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.eco, color: Colors.white),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                "${AppLocalizations.of(context)!.welcome}, $_userName!",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 19,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: _dismissWelcome,
                              child:
                                  const Icon(Icons.close, color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    ),

                  const SizedBox(height: 12),

                  StreamBuilder<List<String>>(
                    stream: _firestoreService.getUserCrops(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      List<String> cropNames = snapshot.data!;
                      List<CircleData> selectedCircles =
                          availableCircles.where((circle) {
                        return cropNames.contains(circle.name);
                      }).toList();

                      return SizedBox(
                        height: 102,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            ...selectedCircles.map((circle) {
                              return Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8),
                                child: Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    GestureDetector(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                              builder: (_) =>
                                                  DataScreen(circle: circle)),
                                        );
                                      },
                                      child: SizedBox(
                                          width: 76,
                                          child: Column(children: [
                                            CircleAvatar(
                                                radius: 27,
                                                backgroundImage:
                                                    circle.imageUrl.isEmpty
                                                        ? null
                                                        : AssetImage(
                                                            circle.imageUrl),
                                                child: circle.imageUrl.isEmpty
                                                    ? const Icon(Icons.grass)
                                                    : null),
                                            const SizedBox(height: 4),
                                            Text(
                                                loc.cropNames[circle.name] ??
                                                    circle.name,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis)
                                          ])),
                                    ),
                                    Positioned(
                                      top: -5,
                                      right: -5,
                                      child: GestureDetector(
                                        onTap: () => _firestoreService
                                            .removeCrop(circle.name),
                                        child: Container(
                                          decoration: const BoxDecoration(
                                              color: Colors.red,
                                              shape: BoxShape.circle),
                                          padding: const EdgeInsets.all(4),
                                          child: const Icon(Icons.close,
                                              size: 14, color: Colors.white),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  GestureDetector(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => SelectCircleScreen(
                                              availableCircles:
                                                  availableCircles),
                                        ),
                                      );
                                    },
                                    child: const CircleAvatar(
                                      radius: 30,
                                      backgroundColor: Colors.green,
                                      child:
                                          Icon(Icons.add, color: Colors.white),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),

                  FutureBuilder<List<Map<String, dynamic>>>(
                    future: newsFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return _buildNewsLoading();
                      } else if (snapshot.hasError ||
                          !snapshot.hasData ||
                          snapshot.data!.isEmpty) {
                        return const SizedBox.shrink();
                      } else {
                        return _buildNewsCarousel(snapshot.data!);
                      }
                    },
                  ),
                  const SizedBox(height: 16),

                  FutureBuilder<Map<String, dynamic>>(
                    future: weatherFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return GestureDetector(
                          onTap: _showForecast,
                          child: _buildWeatherBox(loc.fetchLocation,
                              loc.plotLoading, loc.waitWeather),
                        );
                      } else if (snapshot.hasError) {
                        return GestureDetector(
                          onTap: _showForecast,
                          child: _buildWeatherBox(
                              loc.locationUnavailable, "❌", loc.weatherError),
                        );
                      } else {
                        var data = snapshot.data ?? {};
                        return GestureDetector(
                          onTap: _showForecast,
                          child: _buildWeatherBox(
                              data["location"], data["temp"], data["desc"]),
                        );
                      }
                    },
                  ),

                  const SizedBox(height: 16),

                  Padding(
                    padding: const EdgeInsets.only(top: 28, bottom: 12),
                    child: Center(
                      child: Text(
                        AppLocalizations.of(context)!.features,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.green.shade800,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // ✅ YOUR FIXED FEATURE SECTION
                  Column(
                    children: [
                      GridView.count(
                        crossAxisCount: 2,
                        crossAxisSpacing: 18,
                        mainAxisSpacing: 18,
                        childAspectRatio: 0.95,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        children: [
                          _buildFeatureBox(
                            AppLocalizations.of(context)!.fertilizerCalculator,
                            FontAwesomeIcons.seedling,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      const FertilizerCalculatorPage()),
                            ),
                          ),
                          _buildFeatureBox(
                            AppLocalizations.of(context)!.cropDetection,
                            FontAwesomeIcons.camera,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const ImageDetectionPage()),
                            ),
                          ),
                          _buildFeatureBox(
                            AppLocalizations.of(context)!.tutorials,
                            FontAwesomeIcons.bookOpen,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const TutorialPage()),
                            ),
                          ),
                          _buildFeatureBox(
                            AppLocalizations.of(context)!.yojna,
                            FontAwesomeIcons.handshake,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => YojnaPage()),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        height: 140,
                        child: _buildFeatureBox(
                          loc.rainComparison,
                          FontAwesomeIcons.chartLine,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const YieldMapScreen()),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green.shade700,
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 6,
                          ),
                          icon: const Icon(Icons.check_circle_outline,
                              color: Colors.white),
                          label: Text(
                            AppLocalizations.of(context)!.toDoList,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const TodoPage()),
                          ),
                        ),
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ],
              ),
            ),
          ),
          _buildDraggableVoiceButton(),
        ],
      ),
    );
  }

  Widget _buildWeatherBox(
      String location, String temperature, String description) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
            colors: [Colors.green.shade600, Colors.green.shade900],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.green.shade900.withValues(alpha: 0.5),
              blurRadius: 8,
              offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.wb_sunny, size: 48, color: Colors.yellowAccent),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(location,
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white)),
                    Text(temperature,
                        style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            color: Colors.white)),
                    Text(description,
                        style: const TextStyle(
                            fontSize: 14,
                            color: Colors.white70,
                            fontStyle: FontStyle.italic)),
                  ],
                ),
              ),
              Column(
                children: [
                  Container(
                    decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        shape: BoxShape.circle),
                    child: IconButton(
                        icon: const Icon(Icons.refresh,
                            color: Colors.white, size: 20),
                        onPressed: _refreshWeather),
                  ),
                  const SizedBox(height: 4),
                  AnimatedOpacity(
                    opacity: _showWeatherUpdated ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 400),
                    child: Text(AppLocalizations.of(context)!.updated,
                        style: TextStyle(color: Colors.white70, fontSize: 11)),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.touch_app, color: Colors.white54, size: 14),
              const SizedBox(width: 4),
              Text(AppLocalizations.of(context)!.tapForecast,
                  style: TextStyle(color: Colors.white54, fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNewsLoading() {
    return Container(
      height: 150,
      decoration: BoxDecoration(
          color: Colors.grey.shade200, borderRadius: BorderRadius.circular(16)),
      child:
          const Center(child: CircularProgressIndicator(color: Colors.green)),
    );
  }

  Widget _buildNewsCarousel(List<Map<String, dynamic>> articles) {
    return Container(
      height: 205,
      decoration:
          BoxDecoration(borderRadius: BorderRadius.circular(16), boxShadow: [
        BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 4))
      ]),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: PageView.builder(
              controller: _newsPageController,
              onPageChanged: (index) =>
                  setState(() => _currentNewsIndex = index),
              itemCount: articles.length,
              itemBuilder: (context, index) {
                final article = articles[index];
                return GestureDetector(
                  onTap: () => _launchUrl(article['url']),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(article['imageUrl'],
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              const ColoredBox(color: Color(0xff245e3a))),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withValues(alpha: 0.7)
                              ]),
                        ),
                      ),
                      Positioned(
                        left: 16,
                        right: 16,
                        bottom: 16,
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              NewsStamp(article, light: true),
                              const SizedBox(height: 6),
                              Text(article['title'],
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis)
                            ]),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Positioned(
            top: 10,
            right: 10,
            child: Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.35),
                      shape: BoxShape.circle),
                  child: IconButton(
                      icon: const Icon(Icons.refresh,
                          color: Colors.white, size: 20),
                      onPressed: _refreshNews),
                ),
                const SizedBox(height: 4),
                AnimatedOpacity(
                  opacity: _showNewsUpdated ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 400),
                  child: Text(loc.updated,
                      style: TextStyle(color: Colors.white, fontSize: 11)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureBox(String title, IconData icon,
      {required VoidCallback onTap}) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      elevation: 5,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        splashColor: Colors.green.shade100,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 48, color: Colors.green.shade700),
              const SizedBox(height: 16),
              Flexible(
                  child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(title,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                              color: Colors.green.shade800)))),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Forecast Bottom Sheet Widget (100% unchanged) ─────────────────────────────
class _ForecastSheet extends StatelessWidget {
  final Future<List<Map<String, dynamic>>> forecastFuture;

  const _ForecastSheet({required this.forecastFuture});

  String _getRainText(BuildContext context, String type) {
    switch (type) {
      case "no_rain":
        return AppLocalizations.of(context)!.noRain;
      case "light_rain":
        return AppLocalizations.of(context)!.lightRain;
      case "moderate_rain":
        return AppLocalizations.of(context)!.moderateRain;
      case "heavy_rain":
        return AppLocalizations.of(context)!.heavyRain;
      default:
        return "";
    }
  }

  String _getSuggestion(BuildContext context, double rainMM) {
    if (rainMM > 10) return AppLocalizations.of(context)!.avoidIrrigation;
    if (rainMM >= 2) return AppLocalizations.of(context)!.noIrrigationNeeded;
    if (rainMM > 0)
      return AppLocalizations.of(context)!.lightIrrigationOptional;
    return AppLocalizations.of(context)!.irrigationNeeded;
  }

  IconData _iconForCode(String code) {
    if (code.startsWith('01')) return Icons.wb_sunny;
    if (code.startsWith('02') || code.startsWith('03') || code.startsWith('04'))
      return Icons.cloud;
    if (code.startsWith('09') || code.startsWith('10')) return Icons.water_drop;
    if (code.startsWith('11')) return Icons.thunderstorm;
    if (code.startsWith('13')) return Icons.ac_unit;
    if (code.startsWith('50')) return Icons.foggy;
    return Icons.wb_cloudy;
  }

  Color _iconColor(String code) {
    if (code.startsWith('01')) return Colors.amber;
    if (code.startsWith('02') || code.startsWith('03') || code.startsWith('04'))
      return Colors.blueGrey;
    if (code.startsWith('09') || code.startsWith('10')) return Colors.blue;
    if (code.startsWith('11')) return Colors.deepPurple;
    if (code.startsWith('13')) return Colors.lightBlue.shade200;
    return Colors.grey;
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.65,
      minChildSize: 0.4,
      maxChildSize: 0.92,
      builder: (ctx, scrollController) {
        return Container(
          decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Icon(Icons.calendar_month,
                        color: Colors.green.shade700, size: 22),
                    const SizedBox(width: 8),
                    Expanded(
                        child: Text(AppLocalizations.of(context)!.forecastTitle,
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.green.shade800))),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(AppLocalizations.of(context)!.forecastNote,
                    style:
                        TextStyle(fontSize: 11, color: Colors.grey.shade500)),
              ),
              const SizedBox(height: 12),
              const Divider(height: 1),
              Expanded(
                child: FutureBuilder<List<Map<String, dynamic>>>(
                  future: forecastFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                          child:
                              CircularProgressIndicator(color: Colors.green));
                    }
                    if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return Center(
                          child: Text(AppLocalizations.of(context)!
                              .forecastUnavailable));
                    }
                    final days = snapshot.data!;
                    return ListView.separated(
                      controller: scrollController,
                      padding: const EdgeInsets.all(16),
                      itemCount: days.length,
                      separatorBuilder: (_, __) =>
                          Divider(color: Colors.grey.shade200),
                      itemBuilder: (context, index) {
                        final day = days[index];
                        final date = day['date'] as DateTime;
                        final minT = day['minTemp'];
                        final maxT = day['maxTemp'];
                        final icon = day['icon'];
                        final rainMM = day['rainMM'];
                        final rainType = day['rainType'];
                        final rainChance = day['rainChance'];

                        return Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12)),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 90,
                                child: Text(
                                    MaterialLocalizations.of(context)
                                        .formatMediumDate(date),
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600)),
                              ),
                              Icon(_iconForCode(icon),
                                  color: _iconColor(icon), size: 28),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(_getRainText(context, rainType),
                                        style: const TextStyle(fontSize: 13)),
                                    Text("$rainMM mm • $rainChance%",
                                        style: TextStyle(
                                            fontSize: 11,
                                            color: Colors.grey.shade600)),
                                    Text(_getSuggestion(context, rainMM),
                                        style: TextStyle(
                                            fontSize: 11,
                                            color: Colors.green.shade700,
                                            fontWeight: FontWeight.w500)),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text("${maxT.toStringAsFixed(0)}°",
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold)),
                                  Text("${minT.toStringAsFixed(0)}°",
                                      style: TextStyle(
                                          color: Colors.grey.shade500)),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
