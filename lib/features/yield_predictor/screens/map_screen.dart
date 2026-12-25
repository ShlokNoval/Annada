import 'harvest.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_map_tile_caching/flutter_map_tile_caching.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

import 'rainfall_report.dart';
import 'package:url_launcher/url_launcher.dart';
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
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) return;

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      if (!mounted) return;
      _mapController.move(LatLng(position.latitude, position.longitude), 15.0);
    } catch (_) {
      if (!mounted) return;
      _mapController.move(
          const LatLng(20.5937, 78.9629), 6.0); // Default to India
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

  Future<void> _confirmSelection() async {
    final loc = AppLocalizations.of(context)!;

    if (_points.length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(loc.selectAtLeast3Points)),
      );
      return;
    }

    final area = plotHectares(_points);
    if (area < 0.0001) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(loc.invalidPlot)));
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

    if (landName == null) return;

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) => RainfallDialog(
        landName: landName.isEmpty ? loc.rainComparison : landName,
        areaHectares: area,
        point: LatLng(
            _points.map((p) => p.latitude).reduce((a, b) => a + b) /
                _points.length,
            _points.map((p) => p.longitude).reduce((a, b) => a + b) /
                _points.length),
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
            userAgentPackageName: 'com.shlok.annadaauth1',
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
          Align(
              alignment: Alignment.bottomLeft,
              child: ColoredBox(
                  color: Colors.white,
                  child: Text('© OpenStreetMap contributors'))),
          Align(
              alignment: Alignment.topCenter,
              child: Card(
                  child: Padding(
                      padding: EdgeInsets.all(8),
                      child: Text(loc.outlineField)))),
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

class RainfallDialog extends StatefulWidget {
  final LatLng point;
  final double areaHectares;
  final String landName;
  const RainfallDialog(
      {super.key,
      required this.point,
      required this.areaHectares,
      required this.landName});
  @override
  State<RainfallDialog> createState() => _RainfallDialogState();
}

class _RainfallDialogState extends State<RainfallDialog> {
  late DateTime end;
  late Future<RainfallReport> report;
  @override
  void initState() {
    super.initState();
    final now = DateTime.now().toUtc();
    end = DateTime.utc(now.year, now.month, now.day)
        .subtract(const Duration(days: 7));
    report = RainfallReport.load(widget.point, end);
  }

  Future<void> changeDate() async {
    final picked = await showDatePicker(
        context: context,
        initialDate: end,
        firstDate: DateTime(1982),
        lastDate: DateTime.now().subtract(const Duration(days: 1)));
    if (picked == null || !mounted) return;
    setState(() {
      end = DateTime.utc(picked.year, picked.month, picked.day);
      report = RainfallReport.load(widget.point, end);
    });
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final prevStart = isoDay(end.subtract(const Duration(days: 13)));
    final recentStart = isoDay(end.subtract(const Duration(days: 6)));
    return AlertDialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
        contentPadding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
        title:
            Text(widget.landName, maxLines: 2, overflow: TextOverflow.ellipsis),
        content: SingleChildScrollView(
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Text(
                  '${loc.mappedArea} · ${widget.areaHectares.toStringAsPrecision(4)} ha'),
              HarvestPanel(area: widget.areaHectares),
              const Divider(),
              Text('NASA POWER · ${loc.rainfallLabel}',
                  style: Theme.of(context).textTheme.titleMedium),
              Text(
                  '${loc.samplePoint} · ${widget.point.latitude.toStringAsFixed(4)}, ${widget.point.longitude.toStringAsFixed(4)}'),
              TextButton.icon(
                  onPressed: changeDate,
                  icon: const Icon(Icons.calendar_month),
                  label: Text('${loc.ending} ${isoDay(end)}')),
              FutureBuilder<RainfallReport>(
                  future: report,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done)
                      return const LinearProgressIndicator();
                    if (!snapshot.hasData)
                      return Column(children: [
                        Text(loc.rainMissing),
                        TextButton(
                            onPressed: () => setState(() => report =
                                RainfallReport.load(widget.point, end)),
                            child: Text(loc.retryRequest))
                      ]);
                    final r = snapshot.requireData;
                    return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                              r.wetDays == 0
                                  ? loc.noRainPeriod
                                  : '${loc.rainDays} · ${r.wetDays} / 14',
                              style: Theme.of(context).textTheme.titleMedium),
                          Text('${rainNumber(r.recent)} mm',
                              style:
                                  Theme.of(context).textTheme.headlineMedium),
                          Text(
                              '${loc.rainfallLabel} · $recentStart – ${isoDay(end)}'),
                          const Divider(),
                          Text(
                              '${loc.priorWeek} $prevStart · ${rainNumber(r.previous)} mm'),
                          Text(
                              '${loc.rainDifference} · ${rainNumber(r.recent - r.previous)} mm'),
                          _DailyRainChart(report: r),
                          const SizedBox(height: 8),
                          Text(
                              '${loc.grossRain} · ${rainNumber(r.grossCubicMeters(widget.areaHectares))} m³'),
                          Text(loc.rainMethod),
                          TextButton(
                              onPressed: () async {
                                if (!await launchUrl(r.source) &&
                                    context.mounted)
                                  ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                          content: Text(loc.openRainError)));
                              },
                              child: Text(loc.inspectRain)),
                        ]);
                  })
            ])),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context), child: Text(loc.close))
        ]);
  }
}

class _DailyRainChart extends StatelessWidget {
  const _DailyRainChart({required this.report});
  final RainfallReport report;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final peak = report.days.reduce((a, b) => a > b ? a : b);
    final start = report.end.subtract(const Duration(days: 13));
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      title: Text(loc.rainDaily),
      children: [
        for (final (i, mm) in report.days.indexed)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(children: [
              Text(isoDay(start.add(Duration(days: i))).substring(5)),
              const SizedBox(width: 8),
              Expanded(
                  child: LinearProgressIndicator(
                minHeight: 10,
                backgroundColor: Colors.grey.shade200,
                color: i < 7 ? Colors.blueGrey : Colors.teal.shade700,
                value: peak == 0 ? 0 : mm / peak,
              )),
              const SizedBox(width: 8),
              Text(rainNumber(mm)),
            ]),
          ),
      ],
    );
  }
}
