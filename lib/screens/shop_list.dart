import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/auto_translate_service.dart';
import 'farm_picker.dart';
import 'fertilizer_plan.dart';
import 'soil_card_page.dart';

// Kept only for the active planner session and crop guide.
class ShopDetails {
  SspLabel label = SspLabel.standard;
  final ratings = <String, String>{};
  void clear() {
    label = SspLabel.standard;
    ratings.clear();
  }
}

class ShopList extends StatefulWidget {
  const ShopList(
      {super.key,
      required this.title,
      required this.area,
      required this.hectares,
      required this.weights,
      required this.details});
  final String Function(AppLocalizations) title;
  final String area;
  final bool hectares;
  final ProductWeights weights;
  final ShopDetails details;
  @override
  State<ShopList> createState() => _ShopListState();
}

class _ShopListState extends State<ShopList> {
  ShopDetails get details => widget.details;
  Future<void> edit() async {
    final saved = await Navigator.push<Map<String, String>>(context,
        MaterialPageRoute(builder: (_) => _Ratings(initial: details.ratings)));
    if (saved == null || !mounted) return;
    setState(() => details.ratings
      ..clear()
      ..addAll(saved));
  }

  // Small amounts are easier to read in grams.
  String mass(double kg) => kg < 1
      ? '${(kg * 1000).toStringAsFixed(2)} g'
      : '${kg.toStringAsFixed(2)} kg';
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final w = widget.weights;
    final supply = w.supplied(details.label);
    final ratings = details.ratings;
    final flags = soilNutrients
        .where((k) => ['Low', 'Deficient'].contains(ratings[k]))
        .map(l.soilLabel)
        .join(', ');
    const green = Color(0xff135739);
    Widget heading(String text) => Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 6),
        child: Text(text,
            style: const TextStyle(
                fontWeight: FontWeight.bold, fontSize: 17, color: green)));
    Widget product(String name, String grade, double kg) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(children: [
          Expanded(
              flex: 3,
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    Text(grade, textDirection: TextDirection.ltr)
                  ])),
          const SizedBox(width: 8),
          Flexible(
              flex: 2,
              child: Text('${kg.toStringAsFixed(2)} kg',
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold, color: green)))
        ]));
    Widget row(String key, double? quantity, {String? symbol, String? range}) {
      final rating = ratings[key];
      final flagged = rating == 'Low' || rating == 'Deficient';
      return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(children: [
            Expanded(
                flex: 5,
                child: Text(symbol ?? l.soilLabel(key),
                    style: const TextStyle(fontWeight: FontWeight.w600))),
            Expanded(
                flex: 4,
                child: Text(
                    range ??
                        (quantity == null ? l.shopUndeclared : mass(quantity)),
                    textAlign: TextAlign.center)),
            if (ratings.isNotEmpty)
              Expanded(
                  flex: 4,
                  child: Text(
                      key == 'Calcium (Ca)'
                          ? '—'
                          : l.soilLabel(rating ?? 'Unknown'),
                      textAlign: TextAlign.end,
                      style: flagged
                          ? const TextStyle(
                              color: Color(0xff92400e),
                              fontWeight: FontWeight.bold)
                          : null))
          ]));
    }

    return Scaffold(
        appBar: AppBar(title: Text(l.shopList), actions: [
          IconButton(
              tooltip: ratings.isEmpty ? l.shopRatings : l.shopEdit,
              onPressed: edit,
              icon: const Icon(Icons.science_outlined))
        ]),
        body: SafeArea(
            child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(widget.title(l),
                          style: Theme.of(context).textTheme.titleMedium),
                      Text(
                          '${widget.area} ${widget.hectares ? l.hectare : l.acre} · ${l.referenceProducts}',
                          style: const TextStyle(
                              color: green, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      Container(
                          decoration: BoxDecoration(
                              color: const Color(0xffeaf4e6),
                              borderRadius: BorderRadius.circular(16)),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 4),
                          child: Column(children: [
                            if (w.urea > 0)
                              product(l.ureaProduct, '46-0-0 · N 46%', w.urea),
                            const Divider(height: 1),
                            if (w.ssp > 0)
                              product(
                                  l.sspProduct,
                                  'SSP 0-16-0 · ${details.label.analysis}',
                                  w.ssp),
                            const Divider(height: 1),
                            if (w.mop > 0)
                              product(
                                  l.mopProduct, 'MOP · 0-0-60 · K₂O 60%', w.mop)
                          ])),
                      const SizedBox(height: 8),
                      Text(l.shopGuide),
                      if (w.ssp > 0) ...[
                        Text(l.shopLabel),
                        FarmPicker<SspLabel>(
                            value: details.label,
                            decoration: InputDecoration(labelText: l.shopGrade),
                            items: [
                              for (final label in SspLabel.values)
                                DropdownMenuItem(
                                    value: label,
                                    child: Text(label.analysis,
                                        textDirection: TextDirection.ltr))
                            ],
                            onChanged: (v) =>
                                setState(() => details.label = v!)),
                      ],
                      if (flags.isNotEmpty)
                        Container(
                            margin: const EdgeInsets.only(top: 8),
                            padding: const EdgeInsets.all(10),
                            color: const Color(0xffffefcf),
                            child: Text('${l.shopCheck} · $flags',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold))),
                      if (details.label == SspLabel.boron) Text(l.shopNote),
                      if (details.label == SspLabel.zinc)
                        Text(l.shopFortified,
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      Row(children: [
                        Expanded(flex: 5, child: Text(l.nutrientRatings)),
                        Expanded(
                            flex: 4,
                            child: Text(l.shopDeclared,
                                textAlign: TextAlign.center)),
                        if (ratings.isNotEmpty)
                          Expanded(
                              flex: 4,
                              child: Text(l.shopSoil, textAlign: TextAlign.end))
                      ]),
                      const Divider(height: 8),
                      heading(l.shopMacro),
                      row('Nitrogen (N)', supply.n),
                      row('Phosphorus (P)', supply.phosphate,
                          symbol: '${l.nutrientP} (P₂O₅)'),
                      row('Potassium (K)', supply.potash,
                          symbol: '${l.nutrientK} (K₂O)'),
                      heading(l.shopSecondary),
                      row('Sulphur (S)', supply.sulphur),
                      if (supply.calcium != null)
                        row('Calcium (Ca)', supply.calcium,
                            symbol: '${l.shopCalcium} (Ca)'),
                      heading(l.shopMicro),
                      if (supply.zinc == null && supply.boron == null)
                        Text(l.noMicroLabel),
                      if (supply.zinc != null) row('Zinc (Zn)', supply.zinc),
                      if (supply.boron case (final low, final high))
                        row('Boron (B)', null,
                            range: '${mass(low)} – ${mass(high)}'),
                      for (final key in soilNutrients.skip(4))
                        if (ratings[key] != null &&
                            ratings[key] != 'Unknown' &&
                            !(key == 'Zinc (Zn)' && supply.zinc != null) &&
                            !(key == 'Boron (B)' && supply.boron != null))
                          row(key, null),
                      const Divider(),
                      Text(ratings.isEmpty ? l.shopNoTest : l.shopNote),
                      OutlinedButton.icon(
                          onPressed: edit,
                          icon: const Icon(Icons.science_outlined),
                          label: Text(
                              ratings.isEmpty ? l.shopRatings : l.shopEdit)),
                      const SizedBox(height: 12),
                      Text(l.shopUnits),
                      if (w.ssp > 0)
                        TextButton.icon(
                            icon: const Icon(Icons.open_in_new),
                            label: Text(l.shopReference),
                            onPressed: () async {
                              try {
                                if (await launchUrl(
                                    Uri.parse(details.label.reference),
                                    mode: LaunchMode.externalApplication))
                                  return;
                              } catch (_) {}
                              if (context.mounted)
                                ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(l.serviceFailed)));
                            })
                    ]))));
  }
}

class _Ratings extends StatefulWidget {
  const _Ratings({required this.initial});
  final Map<String, String> initial;
  @override
  State<_Ratings> createState() => _RatingsState();
}

class _RatingsState extends State<_Ratings> {
  late final draft = Map<String, String>.of(widget.initial);
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
        appBar: AppBar(title: Text(l.soilCardTitle)),
        body: SafeArea(
            child: Column(children: [
          Expanded(
              child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(children: [
                    Text(l.labRatings),
                    for (final key in soilNutrients)
                      FarmPicker<String>(
                          value: draft[key] ?? 'Unknown',
                          decoration:
                              InputDecoration(labelText: l.soilLabel(key)),
                          items: [
                            for (final grade in [
                              'Unknown',
                              'Low',
                              'Medium',
                              'High',
                              'Deficient',
                              'Sufficient'
                            ])
                              DropdownMenuItem(
                                  value: grade, child: Text(l.soilLabel(grade)))
                          ],
                          onChanged: (v) => setState(() {
                                if (v == 'Unknown') {
                                  draft.remove(key);
                                } else {
                                  draft[key] = v!;
                                }
                              }))
                  ]))),
          Padding(
              padding: const EdgeInsets.all(12),
              child: FilledButton(
                  onPressed: () => Navigator.pop(context, draft),
                  child: Text(l.shopSave)))
        ])));
  }
}
