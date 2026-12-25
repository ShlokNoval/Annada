import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../services/auto_translate_service.dart';
import 'commodity_catalog.dart';
import 'fertilizer_plan.dart';
import 'farm_picker.dart';

// Retain stable crop identifiers across language changes. Do not offer non-crops,
// processed goods, generic market groups or alternate market grades as species.
final fieldCrops =
    (<String>{...catalogEn.keys, 'Sugarcane', 'Turmeric'}..removeAll({
            'Amranthas Red',
            'Banana - Green',
            'Broken Rice',
            'Fish',
            'Firewood',
            'Gur(Jaggery)',
            'Khandsari(Desi Khand)',
            'Mentha Oil',
            'Prawn',
            'Wood',
            'Groundnut pods(raw)',
            'Other green and fresh vegetables',
            'Ladies Finger',
            'Mango(Raw-Ripe)',
            'Papaya(Raw)',
            'Paddy(Fine/Superfine/Grade A)',
            'Paddy(Common)',
            'Tender Coconut',
            'Leafy Vegetable',
            'Seetapal',
            'Tube Flower',
            'Thondekai',
            'Peas Wet',
            'Pea Pod/Pea Cod/हरी मटर',
            'Mushroom'
          }))
        .toList()
      ..sort();

enum Stage {
  season,
  planting,
  seedling,
  growth,
  flowering,
  fruiting,
  maturity,
  harvest
}

String stageLabel(AppLocalizations l, Stage stage) => switch (stage) {
      Stage.season => l.seasonPlan,
      Stage.planting => l.sowPlant,
      Stage.seedling => l.stage_seedling,
      Stage.growth => l.stage_vegetative,
      Stage.flowering => l.stage_flowering,
      Stage.fruiting => l.stage_fruiting,
      Stage.maturity => l.stage_maturity,
      Stage.harvest => l.stage_harvesting
    };

String guideTitle(AppLocalizations l, CropGuide g) {
  final crop = l.cropNames[g.crop] ?? g.crop;
  final name = switch (g) {
    CropGuide.timelyWheat || CropGuide.jharkhandTimely => l.timelyWheat,
    CropGuide.lateWheat || CropGuide.jharkhandLate => l.lateWheat,
    CropGuide.hybridMaize => l.maizeHybrid,
    CropGuide.hybridRice => l.hybridRice,
    CropGuide.shortRice => l.shortRice,
    CropGuide.smallOnion => l.smallOnion,
    CropGuide.bellaryOnion => l.bellaryOnion,
    CropGuide.vidarbhaSoy => '$crop · ${l.vidarbhaClay}',
    CropGuide.modanLocal => '$crop · Modan · ${l.localGrade}',
    CropGuide.onattukkaraDhanya => '$crop · Onattukkara · Dhanya',
    CropGuide.punjabHD ||
    CropGuide.haryanaHD ||
    CropGuide.delhiHD =>
      'HD 3086 · ${l.timelyWheat}',
    CropGuide.jammuHD => 'Jammu / Kathua · HD 3086 · ${l.timelyWheat}',
    CropGuide.hpHD => 'Una / Paonta Valley · HD 3086 · ${l.timelyWheat}',
    CropGuide.ukHD => 'Tarai · HD 3086 · ${l.timelyWheat}',
    CropGuide.tnHybridBrinjal => '$crop · ${l.hybridLabel}',
    CropGuide.tnBrinjal => '$crop · ${l.nonHybridLabel}',
    CropGuide.tnGarlic => crop,
    CropGuide.hpRice ||
    CropGuide.jhPaddy ||
    CropGuide.apRice =>
      '$crop · Kharif · ${l.transplantedLabel}',
    CropGuide.hpHybridHigh ||
    CropGuide.hpHybridLow ||
    CropGuide.hpLocalHigh ||
    CropGuide.hpLocalLow =>
      '$crop · Kharif · ${[
        CropGuide.hpHybridLow,
        CropGuide.hpHybridHigh
      ].contains(g) ? l.hybridLabel : l.localGrade} · ${l.rainfallLabel} (${[
        CropGuide.hpHybridHigh,
        CropGuide.hpLocalHigh
      ].contains(g) ? l.ratingHigh : l.ratingLow})',
    CropGuide.biharGroundnut =>
      '$crop · Kharif · IIIA / IIIB · ${l.rainfedLabel}',
    CropGuide.marathMaize ||
    CropGuide.marathSorghum =>
      '$crop · ${l.marathwada} · Kharif',
    CropGuide.marathRain ||
    CropGuide.marathIrr =>
      '$crop · ${l.marathwada} · Kharif · ${g == CropGuide.marathRain ? l.rainfedLabel : l.irrigatedLabel}',
    CropGuide.kaRain ||
    CropGuide.kaIrr =>
      '$crop · Kharif · ${g == CropGuide.kaRain ? l.rainfedLabel : l.irrigatedLabel}',
    CropGuide.gjTom => '$crop · Kharif · GAT-8 / Arka Rakshak',
    CropGuide.mhMaize => '$crop · ${l.westMaharashtra} · Kharif',
    CropGuide.mhSoy =>
      '$crop · ${l.westMaharashtra} · Kharif · KDS 726 / 753 / 992',
    CropGuide.hpSoy ||
    CropGuide.hpUrd ||
    CropGuide.mpSoy ||
    CropGuide.cgSoy ||
    CropGuide.mnTom ||
    CropGuide.mnBrinjal ||
    CropGuide.mnOkra ||
    CropGuide.mnChilli ||
    CropGuide.nagalandMaize ||
    CropGuide.mizGroundnut ||
    CropGuide.apMaize =>
      '$crop · Kharif',
  };
  return '${l.regionNames[g.region]} · $name';
}

typedef LocalTarget = ({
  String conditions,
  int water,
  double n,
  double p,
  double k
});

String describeTarget(AppLocalizations l, LocalTarget target) {
  final type = [
    l.ratingUnknown,
    l.irrigatedLabel,
    l.rainfedLabel,
    l.otherVariety
  ][target.water];
  return [target.conditions, if (target.water != 0) type].join(' · ');
}

class LocalTargetForm extends StatefulWidget {
  const LocalTargetForm({super.key, required this.crop});
  final String crop;
  @override
  State<LocalTargetForm> createState() => _LocalTargetFormState();
}

class _LocalTargetFormState extends State<LocalTargetForm> {
  final fields = List.generate(4, (_) => TextEditingController());
  int water = 0;
  final form = GlobalKey<FormState>();
  @override
  void dispose() {
    for (final c in fields) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final labels = [l.varietyConditions, 'N', 'P₂O₅', 'K₂O'];
    return SafeArea(
        child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
                20, 8, 20, MediaQuery.viewInsetsOf(context).bottom + 22),
            child: Form(
                key: form,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(widget.crop,
                          style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 10),
                      Text(l.seasonalUnits,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      FarmPicker<int>(
                          value: water,
                          decoration: InputDecoration(labelText: l.waterSupply),
                          items: [
                            for (final item in [
                              l.ratingUnknown,
                              l.irrigatedLabel,
                              l.rainfedLabel,
                              l.otherVariety
                            ].indexed)
                              DropdownMenuItem(
                                  value: item.$1, child: Text(item.$2))
                          ],
                          onChanged: (v) => setState(() => water = v!)),
                      for (int i = 0; i < 4; i++)
                        Padding(
                            padding: const EdgeInsets.only(top: 14),
                            child: TextFormField(
                                controller: fields[i],
                                maxLength: i == 0 ? 100 : 8,
                                keyboardType: i == 0
                                    ? TextInputType.text
                                    : const TextInputType.numberWithOptions(
                                        decimal: true),
                                decoration: InputDecoration(
                                    counterText: '',
                                    border: const OutlineInputBorder(),
                                    labelText: labels[i],
                                    suffixText: i == 0 ? null : 'kg/ha'),
                                validator: (v) {
                                  if (i == 0)
                                    return (v ?? '').trim().isEmpty
                                        ? l.varietyConditions
                                        : null;
                                  final x = double.tryParse(v!.trim());
                                  if (x == null ||
                                      !x.isFinite ||
                                      x < 0 ||
                                      x > 1000) return l.invalidAmount;
                                  if (i == 3 &&
                                      fields.skip(1).every(
                                          (c) => double.tryParse(c.text) == 0))
                                    return l.invalidAmount;
                                  return null;
                                })),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                          onPressed: () {
                            if (!form.currentState!.validate()) return;
                            Navigator.pop<LocalTarget>(context, (
                              conditions: fields[0].text.trim(),
                              water: water,
                              n: double.parse(fields[1].text),
                              p: double.parse(fields[2].text),
                              k: double.parse(fields[3].text)
                            ));
                          },
                          icon: const Icon(Icons.done),
                          label: Text(l.adviserPlan)),
                    ]))));
  }
}

class TimingPanel extends StatefulWidget {
  const TimingPanel(
      {super.key,
      required this.guide,
      required this.area,
      required this.stage,
      required this.onStage});
  final CropGuide? guide;
  final double? area;
  final Stage stage;
  final ValueChanged<Stage> onStage;
  @override
  State<TimingPanel> createState() => _TimingState();
}

String splitDates(
        DateTime start, String days, String Function(DateTime) format) =>
    days
        .split('–')
        .map((day) => format(
            DateTime(start.year, start.month, start.day + int.parse(day))))
        .join(' – ');

class _TimingState extends State<TimingPanel> {
  DateTime? start;
  Stage get stage => widget.stage;
  double? get area => widget.area;
  CropGuide? get guide => widget.guide;
  @override
  void didUpdateWidget(TimingPanel old) {
    super.didUpdateWidget(old);
    if (old.guide != widget.guide) start = null;
  }

  Future<void> chooseDay() async {
    final now = DateTime.now();
    final date = await showDatePicker(
        context: context,
        initialDate: start ?? now,
        firstDate: DateTime(now.year - 2),
        lastDate: DateTime(now.year + 1, 12, 31));
    if (mounted && date != null) setState(() => start = date);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final rows = guide?.splits ?? const <NutrientSplit>[];
    final isRice = guide?.crop == 'Rice';
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      FarmPicker<Stage>(
          value: stage,
          decoration: InputDecoration(labelText: l.growthStageLabel),
          items: [
            for (final s in Stage.values)
              DropdownMenuItem(value: s, child: Text(stageLabel(l, s)))
          ],
          onChanged: (s) => widget.onStage(s!)),
      if (stage != Stage.season || rows.isNotEmpty)
        Container(
            margin: const EdgeInsets.only(top: 6, bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
                color: const Color(0xfffff4d9),
                borderRadius: BorderRadius.circular(16)),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (stage != Stage.season) ...[
                Text('${stageLabel(l, stage)} · ${l.shopCheck}',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(l.timingNotice),
              ],
              if (rows.isNotEmpty) ...[
                Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
                  TextButton.icon(
                      icon: const Icon(Icons.calendar_month),
                      label: Text(start == null
                          ? (isRice ? l.transplantedLabel : l.sowPlant)
                          : MaterialLocalizations.of(context)
                              .formatMediumDate(start!)),
                      onPressed: chooseDay),
                  if (start != null)
                    IconButton(
                        onPressed: () => setState(() => start = null),
                        tooltip: MaterialLocalizations.of(context)
                            .deleteButtonTooltip,
                        icon: const Icon(Icons.close)),
                ]),
                Text(isRice ? '${l.afterTransplant} · d' : l.sowingDays,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                Text('N · P₂O₅ · K₂O   (${area == null ? "kg/ha" : "kg"})'),
                for (final r in rows)
                  Padding(
                      padding: const EdgeInsets.only(top: 7),
                      child: Row(children: [
                        Icon(Icons.event_outlined,
                            size: 17, color: Colors.brown.shade600),
                        const SizedBox(width: 6),
                        Expanded(
                            child: Text(
                                start == null
                                    ? '${r.day} d'
                                    : splitDates(
                                        start!,
                                        r.day,
                                        MaterialLocalizations.of(context)
                                            .formatMediumDate),
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold))),
                        Flexible(
                            flex: 2,
                            child: Text(
                                [r.n, r.p, r.k]
                                    .map((v) =>
                                        (v * (area ?? 1)).toStringAsFixed(2))
                                    .join(' · '),
                                textDirection: TextDirection.ltr)),
                      ])),
                Text(l.shopUnits, style: Theme.of(context).textTheme.bodySmall),
              ],
            ])),
    ]);
  }
}
