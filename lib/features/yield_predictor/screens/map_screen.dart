import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_map_tile_caching/flutter_map_tile_caching.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class YieldMapScreen extends StatefulWidget {
  const YieldMapScreen({super.key});

  @override
  State<YieldMapScreen> createState() => _YieldMapScreenState();
}

class _YieldMapScreenState extends State<YieldMapScreen> {
  final List<LatLng> _points = [];
  late final FMTCTileProvider tileProvider;
  late final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    tileProvider = FMTCStore('mapStore').getTileProvider(
      settings: FMTCTileProviderSettings(behavior: CacheBehavior.onlineFirst),
    );
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return;

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) return;

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      _mapController.move(LatLng(position.latitude, position.longitude), 15.0);
    } catch (_) {
      _mapController.move(const LatLng(20.5937, 78.9629), 6.0); // Default to India
    }
  }

  void _onTap(TapPosition tapPosition, LatLng latlng) {
    setState(() => _points.add(latlng));
  }

  void _removePoint(int index) {
    setState(() => _points.removeAt(index));
  }

  void _clearPoints() {
    setState(() => _points.clear());
  }

  double _calculateAreaInHectares() {
    if (_points.length < 3) return 0.0;

    double area = 0.0;
    for (int i = 0; i < _points.length; i++) {
      int j = (i + 1) % _points.length;
      area += _points[i].longitude * _points[j].latitude;
      area -= _points[j].longitude * _points[i].latitude;
    }
    area = (area.abs() / 2) * 12300000000 / 10000; // Rough conversion to hectares
    return area;
  }

  Future<void> _confirmSelection() async {
    final loc = AppLocalizations.of(context)!;

    if (_points.length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(loc.selectAtLeast3Points)),
      );
      return;
    }

    final String? landName = await showDialog<String>(
      context: context,
      builder: (context) {
        final controller = TextEditingController();
        return AlertDialog(
          title: Text(loc.nameYourLandPlot),
          content: TextField(
            controller: controller,
            decoration: InputDecoration(hintText: loc.enterLandNameHint),
            autofocus: true,
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(loc.cancel)),
            TextButton(
                onPressed: () => Navigator.pop(context, controller.text.trim()),
                child: Text(loc.next)),
          ],
        );
      },
    );

    if (landName == null || landName.isEmpty) return;

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) => YieldPredictionDialog(
        landName: landName,
        areaHectares: _calculateAreaInHectares(),
      ),
    );

    // Save to preferences
    final prefs = await SharedPreferences.getInstance();
    final pointsList = _points.map((p) => [p.latitude, p.longitude]).toList();
    await prefs.setString('selected_land_points', jsonEncode(pointsList));
    await prefs.setString('selected_land_name', landName);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.selectLand),
        backgroundColor: Colors.green.shade700,
      ),
      body: FlutterMap(
        mapController: _mapController,
        options: MapOptions(
          initialCenter: const LatLng(20.5937, 78.9629),
          initialZoom: 6,
          minZoom: 3,
          maxZoom: 19,
          onTap: _onTap,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            tileProvider: tileProvider,
            userAgentPackageName: 'com.example.annadaauth1',
          ),
          PolygonLayer(
            polygons: [
              if (_points.length >= 3)
                Polygon(
                  points: _points,
                  borderStrokeWidth: 4,
                  borderColor: Colors.green,
                  color: Colors.green.withOpacity(0.35),
                ),
            ],
          ),
          MarkerLayer(
            markers: _points.asMap().entries.map((entry) {
              final index = entry.key;
              final point = entry.value;
              return Marker(
                point: point,
                width: 36,
                height: 36,
                child: GestureDetector(
                  onLongPress: () => _removePoint(index),
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        "${index + 1}",
                        style: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: "location",
            onPressed: _getCurrentLocation,
            backgroundColor: Colors.blue,
            child: const Icon(Icons.my_location, color: Colors.white),
          ),
          const SizedBox(height: 10),
          FloatingActionButton(
            heroTag: "clear",
            onPressed: _clearPoints,
            backgroundColor: Colors.red.shade400,
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          const SizedBox(height: 10),
          FloatingActionButton(
            heroTag: "confirm",
            onPressed: _confirmSelection,
            backgroundColor: Colors.green.shade700,
            child: const Icon(Icons.check, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

// ==================== Improved Yield Prediction Dialog ====================
// ==================== Improved Yield Prediction Dialog (Fully Multilingual) ====================
class YieldPredictionDialog extends StatefulWidget {
  final String landName;
  final double areaHectares;

  const YieldPredictionDialog({
    super.key,
    required this.landName,
    required this.areaHectares,
  });

  @override
  State<YieldPredictionDialog> createState() => _YieldPredictionDialogState();
}

class _YieldPredictionDialogState extends State<YieldPredictionDialog> {
  String selectedCropKey = "Rice";
  String selectedSoilKey = "Loamy";

  String aiPrediction = "";
  bool isLoadingAI = false;

  // English keys (used for AI prompt)
  final List<String> cropKeys = [
    "Rice", "Wheat", "Cotton", "Sugarcane", "Maize",
    "Soybean", "Groundnut", "Turmeric", "Onion", "Tomato"
  ];

  final List<String> soilKeys = [
    "Loamy", "Clay", "Sandy", "Black Soil", "Red Soil",
    "Laterite", "Alluvial", "Silty"
  ];

  String _getLocalizedCrop(String key, BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    switch (key) {
      case 'Rice': return loc.cropRice;
      case 'Wheat': return loc.cropWheat;
      case 'Cotton': return loc.cropCotton;
      case 'Sugarcane': return loc.cropSugarcane;
      case 'Maize': return loc.cropMaize;
      case 'Soybean': return loc.cropSoybean;
      case 'Groundnut': return loc.cropGroundnut;
      case 'Turmeric': return loc.cropTurmeric;
      case 'Onion': return loc.cropOnion;
      case 'Tomato': return loc.cropTomato;
      default: return key;
    }
  }

  String _getLocalizedSoil(String key, BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    switch (key) {
      case 'Loamy': return loc.soilLoamy;
      case 'Clay': return loc.soilClay;
      case 'Sandy': return loc.soilSandy;
      case 'Black Soil': return loc.soilBlackSoil;
      case 'Red Soil': return loc.soilRedSoil;
      case 'Laterite': return loc.soilLaterite;
      case 'Alluvial': return loc.soilAlluvial;
      case 'Silty': return loc.soilSilty;
      default: return key;
    }
  }

  String _getCurrentLanguageName(BuildContext context) {
    final code = Localizations.localeOf(context).languageCode;
    const map = {
      'en': 'English',
      'hi': 'Hindi',
      'mr': 'Marathi',
      'gu': 'Gujarati',
      'kn': 'Kannada',
      'te': 'Telugu',
      'ta': 'Tamil',
      'bn': 'Bengali',
      'pa': 'Punjabi',
      'or': 'Odia',
      'as': 'Assamese',
      'ml': 'Malayalam',
      'sa': 'Sanskrit',
      'ur': 'Urdu',
    };
    return map[code] ?? 'English';
  }

  Future<void> _getGeminiPrediction() async {
    final loc = AppLocalizations.of(context)!;
    setState(() => isLoadingAI = true);
    aiPrediction = "";

    try {
      await http.get(Uri.parse('https://www.google.com')).timeout(const Duration(seconds: 5));

      final language = _getCurrentLanguageName(context);

      final prompt = """
You are an expert Indian agriculturist for Maharashtra.

Land: ${widget.landName}
Area: ${widget.areaHectares.toStringAsFixed(2)} hectares
Crop: $selectedCropKey
Soil: $selectedSoilKey

Reply **completely in ${language} language** only. Use simple, natural farming language that farmers understand.

Output must follow this exact format (translate everything including headings):

- Predicted Yield per Hectare: X Quintals
- Total Expected Yield: Y Quintals
- Time Period: 
- Confidence: High / Medium / Low
- Key Advice: 

Give realistic values for current season in Maharashtra. Keep Key Advice in 2-3 short points.
""";

      final response = await http.post(
        Uri.parse("https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=${dotenv.env['GEMINI_API_KEY']}"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "contents": [{"parts": [{"text": prompt}]}]
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          aiPrediction = data["candidates"]?[0]["content"]["parts"]?[0]["text"] ?? loc.somethingWentWrong;
        });
      } else {
        throw Exception("API Error");
      }
    } catch (e) {
      setState(() {
        aiPrediction = "⚠️ ${loc.noInternetForAIPrediction}";
      });
    } finally {
      setState(() => isLoadingAI = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return AlertDialog(
      title: Text("${loc.yieldPrediction} - ${widget.landName}"),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "📍 ${loc.area}: ${widget.areaHectares.toStringAsFixed(2)} ${loc.hectares}",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),

              DropdownButtonFormField<String>(
                value: selectedCropKey,
                decoration: InputDecoration(labelText: loc.selectCrop),
                items: cropKeys.map((key) => DropdownMenuItem(
                  value: key,
                  child: Text(_getLocalizedCrop(key, context)),
                )).toList(),
                onChanged: (v) => setState(() => selectedCropKey = v!),
              ),

              const SizedBox(height: 12),

              DropdownButtonFormField<String>(
                value: selectedSoilKey,
                decoration: InputDecoration(labelText: loc.soilType),
                items: soilKeys.map((key) => DropdownMenuItem(
                  value: key,
                  child: Text(_getLocalizedSoil(key, context)),
                )).toList(),
                onChanged: (v) => setState(() => selectedSoilKey = v!),
              ),

              const SizedBox(height: 24),

              ElevatedButton.icon(
                onPressed: isLoadingAI ? null : _getGeminiPrediction,
                icon: const Icon(Icons.auto_awesome),
                label: Text(isLoadingAI ? loc.gettingAIPrediction : loc.getAccurateAIPrediction),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade700,
                  minimumSize: const Size(double.infinity, 48),
                ),
              ),

              if (aiPrediction.isNotEmpty) ...[
                const Divider(height: 32),
                Text(aiPrediction, style: const TextStyle(fontSize: 15, height: 1.5)),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(loc.close)),
      ],
    );
  }
}