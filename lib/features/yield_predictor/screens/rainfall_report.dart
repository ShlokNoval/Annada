import 'dart:convert';
import 'dart:math' as math;
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

// Local tangent-plane projection for small farm boundaries.
double plotHectares(List<LatLng> points) {
  if (points.length < 3) return 0;
  const metersPerDegree = 6371008.8 * math.pi / 180;
  final origin = points.first;
  final meanLatitude =
      points.map((p) => p.latitude).reduce((a, b) => a + b) / points.length;
  final eastScale = metersPerDegree * math.cos(meanLatitude * math.pi / 180);
  double twiceArea = 0;
  for (var i = 0; i < points.length; i++) {
    final a = points[i], b = points[(i + 1) % points.length];
    twiceArea += ((a.longitude - origin.longitude) *
                (b.latitude - origin.latitude) -
            (b.longitude - origin.longitude) * (a.latitude - origin.latitude)) *
        eastScale *
        metersPerDegree;
  }
  return twiceArea.abs() / 20000;
}

String isoDay(DateTime day) => day.toIso8601String().substring(0, 10);
String _key(DateTime day) => isoDay(day).replaceAll('-', '');

String rainNumber(double n) {
  if (n.abs() < 0.0000001) return '0.00';
  if (n.abs() < 0.01) return n.toStringAsPrecision(2);
  return n.toStringAsFixed(2);
}

class RainfallReport {
  int get wetDays => days.where((mm) => mm > 0).length;
  final DateTime end;
  final List<double> days;
  final Uri source;
  RainfallReport(this.end, this.days, this.source);
  double get previous => days.take(7).reduce((a, b) => a + b);
  double get recent => days.skip(7).reduce((a, b) => a + b);
  double grossCubicMeters(double hectares) => recent * hectares * 10;

  static Future<RainfallReport> load(LatLng point, DateTime end) async {
    final start = end.subtract(const Duration(days: 13));
    final uri = Uri.https('power.larc.nasa.gov', '/api/temporal/daily/point', {
      'parameters': 'PRECTOTCORR',
      'community': 'AG',
      'format': 'JSON',
      'latitude': point.latitude.toStringAsFixed(5),
      'longitude': point.longitude.toStringAsFixed(5),
      'start': _key(start),
      'end': _key(end)
    });
    final response = await http.get(uri).timeout(const Duration(seconds: 25));
    if (response.statusCode != 200)
      throw const FormatException('NASA request failed');
    final data = jsonDecode(response.body);
    if (data['parameters']?['PRECTOTCORR']?['units'] != 'mm/day') {
      throw const FormatException('Unexpected rainfall unit');
    }
    return RainfallReport(end,
        readDays(data['properties']['parameter']['PRECTOTCORR'], start), uri);
  }

  static List<double> readDays(Map<String, dynamic> values, DateTime start) =>
      List.generate(14, (i) {
        final value = values[_key(start.add(Duration(days: i)))];
        if (value is! num || !value.isFinite || value < 0)
          throw const FormatException('Missing rainfall');
        return value.toDouble();
      });
}
