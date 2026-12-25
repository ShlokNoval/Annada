import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../screens/farm_picker.dart';
import '../../../services/auto_translate_service.dart';

// Directorate of Economics and Statistics, Agricultural Statistics at a Glance 2024.
// State yield, kg/ha (annual totals across seasons), 2022-23 and 2023-24.
// Never substitute national averages for missing state observations.
const statisticsUrl =
    'https://desagri.gov.in/wp-content/uploads/2025/11/Agricultural-Statistics-at-a-Glance-2024_%E0%A4%95%E0%A5%83%E0%A4%B7%E0%A4%BF-%E0%A4%B8%E0%A4%BE%E0%A4%82%E0%A4%96%E0%A5%8D%E0%A4%AF%E0%A4%BF%E0%A4%95%E0%A5%80-%E0%A4%8F%E0%A4%95-%E0%A4%9D%E0%A4%B2%E0%A4%95-2024.pdf';
const yieldTables = {
  'Wheat': '2.32',
  'Rice': '2.31',
  'Maize': '2.34',
  'Groundnut': '2.41',
  'Soyabean': '2.46'
};
const stateYields = <String, Map<String, (int, int)>>{
  'Wheat': {
    'Arunachal Pradesh': (1977, 1974),
    'Assam': (1322, 1434),
    'Bihar': (2958, 3150),
    'Chandigarh': (4696, 5000),
    'Chhattisgarh': (1427, 1350),
    'Delhi': (4650, 4650),
    'Gujarat': (3248, 3027),
    'Haryana': (4704, 4723),
    'Himachal Pradesh': (1853, 2480),
    'Jharkhand': (2146, 2110),
    'Karnataka': (1373, 1309),
    'Ladakh': (1553, 1553),
    'Madhya Pradesh': (3179, 3012),
    'Maharashtra': (1948, 1899),
    'Manipur': (2481, 2600),
    'Meghalaya': (1790, 1790),
    'Nagaland': (1838, 1840),
    'Odisha': (1548, 1894),
    'Punjab': (4748, 5045),
    'Rajasthan': (3807, 3540),
    'Sikkim': (1155, 1160),
    'Uttar Pradesh': (3531, 3708),
    'Uttarakhand': (2916, 3244),
  },
  'Rice': {
    'Andhra Pradesh': (3730, 3822),
    'Arunachal Pradesh': (1854, 1856),
    'Assam': (2426, 2413),
    'Bihar': (2453, 2541),
    'Chandigarh': (3950, 4979),
    'Chhattisgarh': (2602, 2539),
    'Delhi': (3067, 3067),
    'Goa': (2804, 2916),
    'Gujarat': (2530, 2485),
    'Haryana': (3362, 3822),
    'Himachal Pradesh': (1942, 2474),
    'Jharkhand': (1747, 1378),
    'Karnataka': (3223, 3282),
    'Kerala': (3108, 2762),
    'Madhya Pradesh': (2057, 2080),
    'Maharashtra': (2269, 2304),
    'Manipur': (1874, 2042),
    'Meghalaya': (2591, 2456),
    'Mizoram': (1151, 1610),
    'Nagaland': (1751, 1753),
    'Odisha': (2030, 2081),
    'Puducherry': (3304, 3133),
    'Punjab': (4193, 4516),
    'Rajasthan': (2464, 2786),
    'Sikkim': (1241, 1242),
    'Tamil Nadu': (3500, 3235),
    'Telangana': (3406, 3602),
    'Tripura': (3263, 3263),
    'Uttar Pradesh': (2737, 2772),
    'Uttarakhand': (2548, 2647),
    'West Bengal': (3057, 3064),
  },
  'Maize': {
    'Andhra Pradesh': (7138, 6225),
    'Arunachal Pradesh': (1579, 1581),
    'Assam': (3698, 5143),
    'Bihar': (5854, 5975),
    'Chandigarh': (2875, 3000),
    'Chhattisgarh': (3267, 3144),
    'Gujarat': (2140, 2244),
    'Haryana': (3328, 3685),
    'Himachal Pradesh': (2654, 2403),
    'Jammu and Kashmir': (1979, 2041),
    'Jharkhand': (1910, 2098),
    'Karnataka': (3092, 2855),
    'Madhya Pradesh': (2943, 2554),
    'Maharashtra': (2913, 1847),
    'Manipur': (2220, 2256),
    'Mizoram': (1674, 1671),
    'Nagaland': (2003, 1999),
    'Odisha': (2980, 3480),
    'Punjab': (4393, 3827),
    'Rajasthan': (2277, 2464),
    'Sikkim': (1787, 1793),
    'Tamil Nadu': (7007, 6239),
    'Telangana': (5557, 5671),
    'Tripura': (2338, 2338),
    'Uttar Pradesh': (2191, 2417),
    'Uttarakhand': (2305, 2444),
    'West Bengal': (6285, 6633),
  },
  'Groundnut': {
    'Andhra Pradesh': (1011, 1038),
    'Goa': (1582, 1584),
    'Gujarat': (2570, 2739),
    'Karnataka': (1248, 648),
    'Kerala': (1540, 1446),
    'Madhya Pradesh': (1912, 2051),
    'Maharashtra': (1278, 1257),
    'Manipur': (863, 880),
    'Odisha': (1881, 1989),
    'Puducherry': (2951, 3000),
    'Rajasthan': (2400, 2276),
    'Tamil Nadu': (2598, 2694),
    'Telangana': (2448, 2450),
    'Tripura': (1492, 1492),
    'West Bengal': (2561, 3060),
  },
  'Soyabean': {
    'Andhra Pradesh': (1838, 1364),
    'Arunachal Pradesh': (1419, 1421),
    'Bihar': (957, 676),
    'Chhattisgarh': (973, 949),
    'Gujarat': (1682, 1386),
    'Himachal Pradesh': (790, 790),
    'Jharkhand': (802, 1556),
    'Karnataka': (1184, 1062),
    'Madhya Pradesh': (969, 903),
    'Maharashtra': (1343, 1028),
    'Manipur': (864, 960),
    'Meghalaya': (1929, 1929),
    'Mizoram': (1190, 1300),
    'Nagaland': (1248, 1260),
    'Rajasthan': (1023, 1038),
    'Telangana': (1612, 1483),
    'Uttar Pradesh': (545, 627),
    'Uttarakhand': (1265, 1162),
    'West Bengal': (817, 736),
  },
};

double? harvestKg(String crop, String state, double area) {
  final rates = stateYields[crop]?[state];
  if (rates == null || !area.isFinite || area <= 0) return null;
  return area * (rates.$1 + rates.$2) / 2;
}

class HarvestPanel extends StatefulWidget {
  const HarvestPanel({super.key, required this.area});
  final double area;
  @override
  State<HarvestPanel> createState() => _HarvestState();
}

class _HarvestState extends State<HarvestPanel> {
  String crop = '', state = '';
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final rates = stateYields[crop]?[state];
    final amount = harvestKg(crop, state, widget.area);
    final names = l.regionNames;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(l.harvestTitle, style: Theme.of(context).textTheme.titleMedium),
      FarmPicker<String>(
          value: crop,
          decoration: InputDecoration(labelText: l.selectCrop),
          items: [
            DropdownMenuItem(value: '', child: Text(l.selectCrop)),
            for (final c in stateYields.keys)
              DropdownMenuItem(value: c, child: Text(l.cropNames[c]!))
          ],
          onChanged: (v) => setState(() {
                crop = v!;
                state = '';
              })),
      if (crop.isNotEmpty)
        FarmPicker<String>(
            value: state,
            decoration: InputDecoration(labelText: l.stateLabel),
            items: [
              DropdownMenuItem(value: '', child: Text(l.stateLabel)),
              for (final k in stateYields[crop]!.keys)
                DropdownMenuItem(value: k, child: Text(names[k] ?? k))
            ],
            onChanged: (v) => setState(() => state = v!)),
      if (amount != null && rates != null) ...[
        Card(
            color: const Color(0xffe8f5e9),
            child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('≈ ${amount.toStringAsFixed(1)} kg',
                          style: Theme.of(context).textTheme.headlineSmall),
                      Text(l.harvestNote),
                      Text(
                          '2022-23 · ${rates.$1} kg/ha\n2023-24 · ${rates.$2} kg/ha'),
                      Text(
                          '${((rates.$1 + rates.$2) / 2).toStringAsFixed(1)} kg/ha × ${widget.area.toStringAsPrecision(4)} ha',
                          textDirection: TextDirection.ltr),
                    ]))),
        TextButton.icon(
            icon: const Icon(Icons.open_in_new),
            onPressed: () async {
              try {
                if (await launchUrl(Uri.parse(statisticsUrl),
                    mode: LaunchMode.externalApplication)) {
                  return;
                }
              } catch (_) {}
              if (context.mounted) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(l.linkError)));
              }
            },
            label: Text(
                'DES · Agricultural Statistics 2024 · ${yieldTables[crop]!}')),
      ],
    ]);
  }
}
