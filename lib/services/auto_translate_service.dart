import '../screens/commodity_catalog.dart';
import 'dart:convert';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:http/http.dart' as http;

extension FarmerLanguage on AppLocalizations {
  String get languageName =>
      const {
        'en': 'English',
        'hi': 'Hindi',
        'mr': 'Marathi',
        'ta': 'Tamil',
        'te': 'Telugu',
        'kn': 'Kannada',
        'ml': 'Malayalam',
        'gu': 'Gujarati',
        'pa': 'Punjabi',
        'bn': 'Bengali',
        'or': 'Odia',
        'as': 'Assamese',
        'ur': 'Urdu',
        'sa': 'Sanskrit',
      }[localeName] ??
      'English';

  String get responseInstruction =>
      'Write the complete answer in $languageName, including headings and follow-up questions. Use the native script and simple farming terms. Preserve proper names, units and numerical values.';

  // Reject obviously wrong-script generated prose. Several languages share
  // a script, so this is a sanity check, not language identification.
  bool matchesScript(String text) {
    final script = switch (localeName) {
      'hi' || 'mr' || 'sa' => 'Devanagari',
      'as' || 'bn' => 'Bengali',
      'or' => 'Oriya',
      'pa' => 'Gurmukhi',
      'ur' => 'Arabic',
      'en' => 'Latin',
      _ => languageName,
    };
    return RegExp('\\p{Script=$script}', unicode: true).hasMatch(text);
  }

  Map<String, String> get cropNames => {
        ...catalogFor(localeName),
        'Tomato': cropTomato,
        'Potato': crop_potato,
        'Wheat': cropWheat,
        'Mango': mangoName,
        'Rice': cropRice,
        'Cabbage': crop_cabbage,
        'Cauliflower': cauliflowerName,
        'Grapes': grapesName,
        'Onion': cropOnion,
        'Cotton': cropCotton,
        'Sugarcane': cropSugarcane,
        'Maize': cropMaize,
        'Soyabean': cropSoybean,
        'Groundnut': cropGroundnut,
        'Turmeric': cropTurmeric,
        'Carrot': crop_carrot,
        'Banana': crop_banana,
        'Apple': crop_apple,
        'Green Chilli': crop_chili,
      };

  String cropInfo(String name) =>
      {
        'Tomato': tomatoInfo,
        'Potato': potatoInfo,
        'Wheat': wheatInfo,
        'Mango': mangoInfo,
        'Rice': riceInfo,
        'Cabbage': cabbageInfo,
        'Cauliflower': cauliflowerInfo,
        'Grapes': grapesInfo,
      }[name] ??
      noDescriptionAvailable;

  Map<String, String> get regionNames => {
        'Maharashtra': stateMaharashtra,
        'Karnataka': stateKarnataka,
        'Tamil Nadu': stateTamilNadu,
        'Punjab': statePunjab,
        'Gujarat': stateGujarat,
        'Madhya Pradesh': stateMP,
        'Uttar Pradesh': stateUP,
        'Kerala': stateKerala,
        'Rajasthan': stateRajasthan,
        'Bihar': stateBihar,
        'Assam': stateAssam,
        'Odisha': stateOdisha,
        'Telangana': stateTelangana,
        'Andhra Pradesh': stateAndhra,
        'West Bengal': stateBengal,
        'Haryana': stateHaryana,
        'Delhi': stateDelhi,
        'Goa': stateGoa,
        'Jharkhand': stateJharkhand,
        'Uttarakhand': stateUttarakhand,
        'Himachal Pradesh': stateHimachal,
        'Chhattisgarh': stateChhattisgarh,
        'Tripura': stateTripura,
        'Mizoram': stateMizoram,
        'Arunachal Pradesh': stateArunachal,
        'Nagaland': stateNagaland,
        'Meghalaya': stateMeghalaya,
        'Manipur': stateManipur,
        'Sikkim': stateSikkim,
        'Chandigarh': stateChandigarh,
        'Puducherry': statePuducherry,
        'Jammu and Kashmir': stateJammu,
        'Ladakh': stateLadakh,
        'Andaman and Nicobar Islands': stateAndaman,
        'Lakshadweep': stateLakshadweep,
        'Dadra and Nagar Haveli and Daman and Diu': stateDadra,
      };

  String soilLabel(String key) =>
      {
        'Soil pH': soilAcidity,
        'Electrical conductivity (dS/m)': soilConductivity,
        'Organic carbon (%)': soilOrganic,
        'Earlier organic carbon (%)': soilEarlier,
        'Sample date': sampleDate,
        'Earlier sample date': oldSampleDate,
        'Unknown': ratingUnknown,
        'Low': ratingLow,
        'Medium': ratingMedium,
        'High': ratingHigh,
        'Deficient': ratingDeficient,
        'Sufficient': ratingSufficient,
        'Unsure': unsure,
        'One plant': plantOne,
        'A patch': patch,
        'Most of the field': fieldMost,
        'Water stands in the field': standingWater,
        'Water drains away': drainedWater,
        'No recent rain or watering': noWater,
        'Nitrogen (N)': '$nutrientN (N)',
        'Phosphorus (P)': '$nutrientP (P)',
        'Potassium (K)': '$nutrientK (K)',
        'Sulphur (S)': '$nutrientS (S)',
        'Zinc (Zn)': '$nutrientZn (Zn)',
        'Iron (Fe)': '$nutrientFe (Fe)',
        'Copper (Cu)': '$nutrientCu (Cu)',
        'Manganese (Mn)': '$nutrientMn (Mn)',
        'Boron (B)': '$nutrientB (B)',
      }[key] ??
      key;
}

// Only public news copy is sent for translation. Each entry is keyed by locale.
class AutoTranslateService {
  static final _cache = <(String, String), String>{};

  static Future<String?> news(String text, String language) async {
    if (text.isEmpty || language == 'en') return text;
    final key = (language, text);
    if (_cache.containsKey(key)) return _cache[key];
    try {
      final uri = Uri.https('translate.googleapis.com', '/translate_a/single', {
        'client': 'gtx',
        'sl': 'en',
        'tl': language,
        'dt': 't',
        'q': text,
      });
      final response = await http.get(uri).timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) return null;
      final parts = jsonDecode(utf8.decode(response.bodyBytes))[0] as List;
      final translated = parts.map((line) => line[0] as String).join().trim();
      if (translated.isEmpty) return null;
      if (_cache.length >= 100) _cache.remove(_cache.keys.first);
      _cache[key] = translated;
      return translated;
    } catch (_) {
      return null;
    }
  }
}
