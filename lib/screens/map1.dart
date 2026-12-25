import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'location_helper.dart';

typedef FertilizerShop = ({String name, double lat, double lon, double metres});

// An agricultural shop might sell only seeds or tools.
bool fertilizerListing(Map tags) {
  final shop = tags['shop'];
  if (![
        'agrarian',
        'farm',
        'trade',
        'yes',
        'fertilizer',
        'fertiliser',
        'agricultural_supplies',
        'agricultural',
        'agrochemicals',
        'garden_centre',
        'country_store',
        'other'
      ].contains(shop) ||
      tags['disused'] == 'yes' ||
      tags['fertilizer'] == 'no' ||
      tags['fertiliser'] == 'no') {
    return false;
  }
  if (shop == 'fertilizer' ||
      shop == 'fertiliser' ||
      tags['fertilizer'] == 'yes' ||
      tags['fertiliser'] == 'yes') {
    return true;
  }
  final terms = RegExp(
      r'\bfertili[sz]ers?\b|(?:^|\s)(?:खाद|खत|खते|खतांचा|ખાતર|ਖਾਦ|সার|உரம்|ఎరువులు|ಗೊಬ್ಬರ|വളം|ସାର|کھاد)(?:\s|$)',
      caseSensitive: false);
  return ['agrarian', 'name', 'name:en', 'name:mr', 'name:hi'].any((key) =>
      terms.hasMatch(tags[key].toString().replaceAll(RegExp('[;,/_-]'), ' ')));
}

List<FertilizerShop> nearbyDealers(List entries, double lat, double lon) {
  final shops = <FertilizerShop>[];
  for (final e in entries.whereType<Map>()) {
    final t = e['tags'], p = e['center'] ?? e;
    if (t is! Map || !fertilizerListing(t) || p is! Map) continue;
    final name = t['name'] ?? t['name:en'];
    final a = p['lat'], b = p['lon'];
    if (name is! String ||
        name.trim().isEmpty ||
        a is! num ||
        b is! num ||
        !a.isFinite ||
        !b.isFinite ||
        a.abs() > 90 ||
        b.abs() > 180) {
      continue;
    }
    final x = a.toDouble(), y = b.toDouble();
    final distance = Geolocator.distanceBetween(lat, lon, x, y);
    if (distance > 15000 ||
        shops.any((s) =>
            s.name.toLowerCase() == name.trim().toLowerCase() &&
            Geolocator.distanceBetween(x, y, s.lat, s.lon) < 60)) {
      continue;
    }
    shops.add((name: name.trim(), lat: x, lon: y, metres: distance));
  }
  return shops..sort((a, b) => a.metres.compareTo(b.metres));
}

class Map1Page extends StatefulWidget {
  const Map1Page({super.key});
  @override
  State<Map1Page> createState() => _Map1PageState();
}

class _Map1PageState extends State<Map1Page> {
  List<FertilizerShop> shops = [];
  bool loading = true, failed = false;
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final pos =
          await determinePosition().timeout(const Duration(seconds: 20));
      if (!mounted) return;
      final circle =
          '(around:15100,${pos.latitude.toStringAsFixed(3)},${pos.longitude.toStringAsFixed(3)})';
      final query = '[out:json][timeout:8];('
          'nwr["shop"~"^(agrarian|fertili[sz]er)\$"]$circle;'
          'nwr["shop"]["agrarian"~"fertili[sz]er",i]$circle;'
          'nwr["shop"]["name"~"fertili[sz]er|खाद|खत|ખાતર|ਖਾਦ|সার|உரம்|ఎరువులు|ಗೊಬ್ಬರ|വളം|ସାର|کھاد",i]$circle;'
          'nwr["shop"]["fertilizer"="yes"]$circle;'
          'nwr["shop"]["fertiliser"="yes"]$circle;'
          ');out center 500;';
      final res = await http.post(
          Uri.https('overpass-api.de', '/api/interpreter'),
          headers: {'User-Agent': 'Annada/1.0 (Android farm shop search)'},
          body: {'data': query}).timeout(const Duration(seconds: 11));
      if (res.statusCode != 200) throw const FormatException();
      final data = jsonDecode(utf8.decode(res.bodyBytes));
      if (data['remark'] != null) throw const FormatException();
      shops =
          nearbyDealers(data['elements'] as List, pos.latitude, pos.longitude);
    } catch (_) {
      failed = true;
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> open(Uri uri) async {
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } catch (_) {}
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.linkError)));
    }
  }

  Uri maps(String query) => Uri.https(
      'www.google.com', '/maps/search/', {'api': '1', 'query': query});
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
        appBar: AppBar(title: Text(l.nearbyShops)),
        body: SafeArea(
            child: ListView(padding: const EdgeInsets.all(16), children: [
          FilledButton.icon(
              onPressed: () => open(maps('fertilizer shops near me')),
              icon: const Icon(Icons.open_in_new),
              label: Text('Google Maps · ${l.nearbyShops}')),
          const SizedBox(height: 12),
          if (loading)
            const LinearProgressIndicator()
          else if (shops.isEmpty)
            Text(failed ? l.nearbyError : l.noDealers)
          else ...[
            Text(l.checkStock),
            for (final s in shops)
              Card(
                  child: ListTile(
                      leading: const Icon(Icons.storefront),
                      title: Text(s.name),
                      subtitle:
                          Text('≈ ${(s.metres / 1000).toStringAsFixed(1)} km'),
                      trailing: const Icon(Icons.directions),
                      onTap: () => open(maps([s.lat, s.lon].join(','))))),
          ],
          const SizedBox(height: 16),
          if (!loading && shops.isEmpty)
            TextButton(
                onPressed: () {
                  setState(() {
                    loading = true;
                    failed = false;
                  });
                  load();
                },
                child: Text(l.retryRequest)),
          TextButton(
              onPressed: () =>
                  open(Uri.parse('https://www.openstreetmap.org/copyright')),
              child: const Text('© OpenStreetMap contributors · Overpass')),
        ])));
  }
}
