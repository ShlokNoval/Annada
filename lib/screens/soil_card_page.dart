import 'farm_picker.dart';
import '../services/auto_translate_service.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

const soilNutrients = [
  'Nitrogen (N)',
  'Phosphorus (P)',
  'Potassium (K)',
  'Sulphur (S)',
  'Zinc (Zn)',
  'Iron (Fe)',
  'Copper (Cu)',
  'Manganese (Mn)',
  'Boron (B)'
];

class SoilCardPage extends StatefulWidget {
  const SoilCardPage({super.key, this.initial = const {}});
  final Map<String, String> initial;
  @override
  State<SoilCardPage> createState() => _SoilCardPageState();
}

class _SoilCardPageState extends State<SoilCardPage> {
  AppLocalizations get loc => AppLocalizations.of(context)!;
  static const carbon = 'Organic carbon (%)';
  static const previous = 'Earlier organic carbon (%)';
  static const date = 'Sample date';
  static const earlierDate = 'Earlier sample date';
  late final values = Map<String, String>.of(widget.initial);
  final form = GlobalKey<FormState>();
  bool comparable = false;

  void update(String name, String? value) {
    setState(() {
      if (value == null || value.trim().isEmpty) {
        values.remove(name);
      } else {
        values[name] = value.trim();
      }
    });
  }

  Widget reading(String name, {double? maximum}) => TextFormField(
        initialValue: values[name],
        decoration: InputDecoration(labelText: loc.soilLabel(name)),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        onChanged: (value) => update(name, value),
        autovalidateMode: AutovalidateMode.onUserInteraction,
        validator: (text) {
          if (text == null || text.trim().isEmpty) return null;
          final v = double.tryParse(text);
          if (v == null ||
              !v.isFinite ||
              v < 0 ||
              (maximum != null && v > maximum)) {
            return loc.soilCheck;
          }
          return null;
        },
      );

  Widget sampleDate(String name) => ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.calendar_month),
        title: Text(loc.soilLabel(name)),
        subtitle: Text(values[name] ?? loc.dateFromReport),
        onTap: () async {
          final now = DateTime.now();
          final picked = await showDatePicker(
              context: context,
              firstDate: DateTime(1900),
              lastDate: now,
              initialDate: DateTime.tryParse(values[name] ?? '') ?? now);
          if (picked != null && mounted) {
            update(name, DateFormat('yyyy-MM-dd').format(picked));
          }
        },
      );

  Widget heading(String title) => Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 6),
      child: Text(title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.green.shade900, fontWeight: FontWeight.bold)));

  @override
  Widget build(BuildContext context) {
    final current = double.tryParse(values[carbon] ?? ''),
        old = double.tryParse(values[previous] ?? '');
    final validDates = values[date] != null &&
        values[earlierDate] != null &&
        values[date]!.compareTo(values[earlierDate]!) > 0;
    final flagged = soilNutrients
        .where((n) => ['Low', 'Deficient'].contains(values[n]))
        .toList();
    return Scaffold(
        appBar: AppBar(title: Text(loc.soilCardTitle)),
        body: Form(
            key: form,
            child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 36),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(loc.soilInstructions),
                      sampleDate(date),
                      reading('Soil pH', maximum: 14),
                      reading('Electrical conductivity (dS/m)'),
                      reading(carbon, maximum: 100),
                      ExpansionTile(
                          tilePadding: EdgeInsets.zero,
                          title: Text(loc.carbonCompare),
                          children: [
                            sampleDate(earlierDate),
                            reading(previous, maximum: 100),
                            CheckboxListTile(
                                contentPadding: EdgeInsets.zero,
                                value: comparable,
                                title: Text(loc.sampleConfirmation),
                                onChanged: (v) =>
                                    setState(() => comparable = v!)),
                            if (!validDates && values[earlierDate] != null)
                              Text(loc.dateOrder),
                            if (comparable &&
                                validDates &&
                                current != null &&
                                old != null &&
                                current >= 0 &&
                                current <= 100 &&
                                old >= 0 &&
                                old <= 100)
                              Text(
                                  loc.carbonChange(
                                      (current - old).toStringAsFixed(3)),
                                  style:
                                      Theme.of(context).textTheme.titleMedium),
                          ]),
                      heading(loc.nutrientRatings),
                      Text(loc.labRatings),
                      for (final n in soilNutrients)
                        FarmPicker<String>(
                            value: values[n] ?? 'Unknown',
                            decoration:
                                InputDecoration(labelText: loc.soilLabel(n)),
                            items: [
                              for (final rating in const [
                                'Unknown',
                                'Low',
                                'Medium',
                                'High',
                                'Deficient',
                                'Sufficient'
                              ])
                                DropdownMenuItem(
                                    value: rating,
                                    child: Text(loc.soilLabel(rating)))
                            ],
                            onChanged: (v) =>
                                update(n, v == 'Unknown' ? null : v)),
                      if (flagged.isNotEmpty)
                        heading(
                            '${loc.labFlag} ${flagged.map(loc.soilLabel).join(', ')}.'),
                      const SizedBox(height: 16),
                      FilledButton(
                          onPressed: () {
                            if (!form.currentState!.validate()) return;
                            final result = Map<String, String>.of(values)
                              ..remove(previous)
                              ..remove(earlierDate);
                            if (result.keys.every((k) => k == date)) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(loc.missingReading)));
                              return;
                            }
                            Navigator.pop(context, result);
                          },
                          child: Text(loc.attachSoil)),
                    ]))));
  }
}
