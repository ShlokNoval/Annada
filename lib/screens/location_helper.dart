import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// Request location permission and get current user location
Future<Position> determinePosition() async {
  bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if (!serviceEnabled) {
    throw Exception('Location services are disabled.');
  }

  LocationPermission permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied) {
      throw Exception('Location permissions are denied.');
    }
  }

  if (permission == LocationPermission.deniedForever) {
    throw Exception('Location permissions are permanently denied.');
  }

  return await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
}

// Fetch nearby places by type and optional keyword using Geoapify API
Future<List<dynamic>> fetchNearbyPlaces({
  required double lat,
  required double lng,
  required String type,
  required String apiKey, // This will now expect the Geoapify API Key
  String? keyword,
}) async {
  
  String categories = '';

  // Map our UI search types to safe Geoapify Categories to avoid 400 Errors
  if (type == 'hardware_store' || keyword == 'fertilizer') {
    categories = 'commercial';
  } else if (type == 'market' || type == 'supermarket' || keyword == 'mandi' || keyword == 'grocery') {
    categories = 'commercial.supermarket,commercial.marketplace';
  } else if (keyword != null && keyword.contains('recycling')) {
    categories = 'service.recycling,office,service';
  } else {
    categories = 'commercial'; // Safe fallback
  }

  // Geoapify requires longitude first, then latitude for the circle filter
  final url = 'https://api.geoapify.com/v2/places?categories=$categories&filter=circle:$lng,$lat,5000&bias=proximity:$lng,$lat&limit=30&apiKey=$apiKey';

  final response = await http.get(Uri.parse(url));

  if (response.statusCode == 200) {
    final jsonResponse = json.decode(response.body);
    final features = jsonResponse['features'] as List<dynamic>? ?? [];

    // Map Geoapify JSON to exactly match Google Places format
    List<dynamic> googleFormatResults = features.map((feature) {
      final properties = feature['properties'] ?? {};
      
      String name = properties['name'] ?? 'Unknown Location';
      
      // Fallback if name is missing but category is known
      if (name == 'Unknown Location') {
        final List<dynamic> catList = properties['categories'] ?? [];
        if (catList.isNotEmpty) {
          name = catList.last.toString().split('.').last.toUpperCase().replaceAll('_', ' ');
        }
      }

      final elLat = properties['lat'] ?? 0.0;
      final elLon = properties['lon'] ?? 0.0;

      final street = properties['street'] ?? '';
      final city = properties['city'] ?? properties['county'] ?? '';
      final vicinity = [street, city].where((s) => s.toString().isNotEmpty).join(', ');

      return {
        'name': name,
        'vicinity': vicinity.isEmpty ? (properties['formatted'] ?? 'Address not available') : vicinity,
        'geometry': {
          'location': {
            'lat': elLat,
            'lng': elLon,
          }
        },
        'opening_hours': {
          'open_now': true, // Geoapify free tier doesn't always provide reliable real-time opening hours
        }
      };
    }).toList();

    return googleFormatResults;
  } else {
    throw Exception('Failed to fetch from Geoapify: ${response.statusCode}');
  }
}