import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'location_helper.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class Map2Page extends StatefulWidget {
  const Map2Page({super.key});

  @override
  State<Map2Page> createState() => _Map2PageState();
}

class _Map2PageState extends State<Map2Page> {
  List<dynamic> markets = [];
  bool isLoading = true;
  String? error;
  String searchInfo = '';

  late final String googleApiKey = dotenv.env['PLACES_MAPS_API_KEY']!;

  @override
  void initState() {
    super.initState();
    loadNearbyMarkets();
  }

  Future<void> loadNearbyMarkets() async {
    setState(() {
      isLoading = true;
      error = null;
      markets = [];
      searchInfo = '';
    });

    try {
      Position pos = await determinePosition();

      List<dynamic> results = [];

      // Strategy 1: Market + mandi
      try {
        results = await fetchNearbyPlaces(
          lat: pos.latitude,
          lng: pos.longitude,
          type: 'market',
          keyword: 'mandi',
          apiKey: googleApiKey,
        );
      } catch (_) {}

      // Strategy 2: General markets
      if (results.isEmpty) {
        try {
          results = await fetchNearbyPlaces(
            lat: pos.latitude,
            lng: pos.longitude,
            type: 'market',
            keyword: null,
            apiKey: googleApiKey,
          );
          if (results.isNotEmpty) searchInfo = 'general';
        } catch (_) {}
      }

      // Strategy 3: Supermarket / grocery (most reliable)
      if (results.isEmpty) {
        try {
          results = await fetchNearbyPlaces(
            lat: pos.latitude,
            lng: pos.longitude,
            type: 'supermarket',
            keyword: 'grocery',
            apiKey: googleApiKey,
          );
          if (results.isNotEmpty) searchInfo = 'grocery';
        } catch (_) {}
      }

      setState(() {
        markets = results;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        error = e.toString();
        isLoading = false;
      });
    }
  }

  // ✅ Exactly same as your working map1.dart
  Future<void> openGoogleMaps(double lat, double lng) async {
    final Uri googleUrl = Uri.parse(
      "https://www.google.com/maps/search/?api=1&query=$lat,$lng",
    );

    await launchUrl(
      googleUrl,
      mode: LaunchMode.externalApplication,
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(loc.nearbyMarkets)),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? Center(child: Text(loc.nearbyError))
              : markets.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.search_off,
                                size: 60, color: Colors.grey),
                            const SizedBox(height: 16),
                            Text(
                              loc.emptyMarkets,
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    )
                  : Column(
                      children: [
                        if (searchInfo.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              searchInfo == 'general'
                                  ? loc.generalMarkets
                                  : loc.groceryStores,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w500),
                            ),
                          ),
                        Expanded(
                          child: ListView.builder(
                            itemCount: markets.length,
                            itemBuilder: (context, index) {
                              final market = markets[index];
                              final lat = market['geometry']['location']['lat']
                                  as double;
                              final lng = market['geometry']['location']['lng']
                                  as double;

                              return Card(
                                margin: const EdgeInsets.all(8),
                                child: ListTile(
                                  onTap: () => openGoogleMaps(lat, lng),
                                  leading: const Icon(Icons.storefront,
                                      color: Colors.green),
                                  title: Text(
                                      market['name'] ?? loc.nameUnavailable),
                                  subtitle: Text(market['vicinity'] ??
                                      loc.addressUnavailable),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
    );
  }
}
