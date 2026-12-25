import '../services/auto_translate_service.dart';
import 'shop_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';
import 'farm_picker.dart';
import 'fertilizer_plan.dart';
import 'field_plan.dart';
export 'field_plan.dart' show guideTitle;

const _pine = Color(0xff124e3d);

class FertilizerCalculatorPage extends StatefulWidget {
  const FertilizerCalculatorPage({super.key, this.initialGuide});
  final CropGuide? initialGuide;
  @override
  State<FertilizerCalculatorPage> createState() => _Planner();
}

class _Planner extends State<FertilizerCalculatorPage> {
  String region = '', crop = '', selection = '', areaText = '';
  Stage stage = Stage.season;
  LocalTarget? target;
  bool hectares = true;
  final shop = ShopDetails();
  final areaController = TextEditingController();
  @override
  void dispose() {
    areaController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    final guide = widget.initialGuide;
    if (guide != null) {
      region = guide.region;
      crop = guide.crop;
      selection = guide.name;
    }
  }

  void reset() {
    selection = '';
    target = null;
    stage = Stage.season;
    areaText = '';
    areaController.clear();
    shop.clear();
  }

  Future<void> open(String url) async {
    try {
      if (await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication))
        return;
    } catch (_) {}
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.serviceFailed)));
    }
  }

  Future<void> pickCrop(String value) async {
    if (value == '*') {
      final l = AppLocalizations.of(context)!;
      String draft = '';
      final input = await showDialog<String>(
          context: context,
          builder: (ctx) => AlertDialog(
                  title: Text(l.enterCropType),
                  content: TextField(
                      maxLength: 70,
                      autofocus: true,
                      onChanged: (v) => draft = v.trim()),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: Text(l.cancel)),
                    FilledButton(
                        onPressed: () => Navigator.pop(ctx, draft),
                        child: Text(l.next))
                  ]));
      if (!mounted || input == null || input.isEmpty) return;
      value = '@$input';
    }
    if (crop != value)
      setState(() {
        reset();
        crop = value;
      });
  }

  Future<void> useTarget(String name) async {
    final v = await showModalBottomSheet<LocalTarget>(
        context: context,
        useSafeArea: true,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => LocalTargetForm(crop: name));
    if (v == null || !mounted) return;
    setState(() {
      reset();
      target = v;
      selection = 'other';
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final regionNames = l.regionNames;
    final crops = l.cropNames;
    final guides = CropGuide.values
        .where((g) =>
            (region.isEmpty || region == g.region) &&
            (crop.isEmpty || crop == g.crop))
        .toList();
    final guide = guides.where((g) => g.name == selection).firstOrNull;
    final manual = target;
    final area = double.tryParse(areaText) ?? 0;
    final result = manual == null
        ? guide?.estimate(area, hectares: hectares)
        : convertNutrients(area, hectares, manual.n, manual.p, manual.k);
    final cropName =
        crop.startsWith('@') ? crop.substring(1) : crops[crop] ?? crop;
    final showFallback = selection == 'other' || guides.isEmpty;
    final ready = manual != null || guide != null;
    final regionalCrops = CropGuide.values
        .where((g) => g.region == region)
        .map((g) => g.crop)
        .toSet();
    final labels = <String>[...fieldCrops]
      ..sort((a, b) => (crops[a] ?? a).compareTo(crops[b] ?? b));
    final List<String> states = [
      ...CropGuide.values.map((g) => g.region),
      ...regionNames.keys
    ].toSet().toList();
    Widget section(String number, String title, IconData icon,
            List<Widget> children) =>
        Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: const Color(0xffdce8df)),
                borderRadius: BorderRadius.circular(20)),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(children: [
                    CircleAvatar(
                        radius: 18,
                        backgroundColor: const Color(0xffe6f3e7),
                        child: Icon(icon, color: _pine, size: 20)),
                    const SizedBox(width: 10),
                    Expanded(
                        child: Text(title,
                            style: const TextStyle(
                                color: _pine,
                                fontSize: 17,
                                fontWeight: FontWeight.bold))),
                    Text(number,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xff467563)))
                  ]),
                  const SizedBox(height: 10),
                  ...children
                ]));
    Widget product(String name, String grade, double amount) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(children: [
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.w700)),
                Text(grade, style: const TextStyle(color: Color(0xff50655b)))
              ])),
          Flexible(
              child: Text('${amount.toStringAsFixed(2)} kg',
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(
                      color: _pine, fontSize: 20, fontWeight: FontWeight.bold)))
        ]));
    return Scaffold(
        backgroundColor: const Color(0xfff2f6f1),
        appBar: AppBar(
            title: Text(l.fertilizerCalculator),
            backgroundColor: _pine,
            foregroundColor: Colors.white,
            elevation: 0),
        body: SafeArea(
            child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                          padding: const EdgeInsets.fromLTRB(20, 6, 20, 22),
                          decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                  colors: [_pine, Color(0xff20664a)],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomRight),
                              borderRadius: BorderRadius.vertical(
                                  bottom: Radius.circular(26))),
                          child: Row(children: [
                            Expanded(
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                  Text(l.seasonPlan,
                                      style: const TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white)),
                                  const SizedBox(height: 4),
                                  Text(l.guideFertilizer,
                                      style: const TextStyle(
                                          color: Color(0xffedf7ee),
                                          height: 1.35)),
                                ])),
                            const SizedBox(width: 12),
                            const Icon(Icons.grass_rounded,
                                color: Color(0xffbfdf98), size: 54)
                          ])),
                      Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                section('01', l.cropGuide,
                                    Icons.agriculture_outlined, [
                                  FarmPicker<({String state})>(
                                      decoration: InputDecoration(
                                          labelText: l.stateLabel),
                                      value: (state: region),
                                      items: [
                                        DropdownMenuItem(
                                            value: (state: ''),
                                            child: Text(l.allRegions)),
                                        for (final key in states)
                                          DropdownMenuItem(
                                              value: (state: key),
                                              child: Text(regionNames[key]!)),
                                      ],
                                      onChanged: (v) {
                                        if (v!.state != region)
                                          setState(() {
                                            reset();
                                            region = v.state;
                                            crop = '';
                                          });
                                      }),
                                  FarmPicker<({String crop})>(
                                      value: (crop: crop),
                                      decoration: InputDecoration(
                                          labelText: l.cropType),
                                      items: [
                                        DropdownMenuItem(
                                            value: (crop: ''),
                                            child: Text(l.selectCrop)),
                                        DropdownMenuItem(
                                            value: (crop: '*'),
                                            child: Text(l.otherVariety)),
                                        if (crop.startsWith('@'))
                                          DropdownMenuItem(
                                              value: (crop: crop),
                                              child: Text(cropName)),
                                        for (final c in labels)
                                          DropdownMenuItem(
                                              value: (crop: c),
                                              child: Text(crops[c] ?? c))
                                      ],
                                      onChanged: (v) => pickCrop(v!.crop)),
                                  if (regionalCrops.isNotEmpty &&
                                      crop.isEmpty &&
                                      selection.isEmpty)
                                    Wrap(spacing: 6, runSpacing: 2, children: [
                                      for (final c in regionalCrops)
                                        ActionChip(
                                            avatar: const Icon(
                                                Icons.menu_book_outlined,
                                                size: 16,
                                                color: _pine),
                                            backgroundColor:
                                                const Color(0xffeef7ef),
                                            label: Text(crops[c] ?? c),
                                            onPressed: () => pickCrop(c))
                                    ]),
                                  if (guides.isNotEmpty)
                                    FarmPicker<String>(
                                        decoration: InputDecoration(
                                            labelText: l.varietyConditions),
                                        value: selection,
                                        items: [
                                          DropdownMenuItem(
                                              value: '',
                                              child: Text(l.chooseGuide)),
                                          for (final g in guides)
                                            DropdownMenuItem(
                                                value: g.name,
                                                child: Text(guideTitle(l, g))),
                                          DropdownMenuItem(
                                              value: 'other',
                                              child: Text(l.otherGuide))
                                        ],
                                        onChanged: (v) {
                                          if (selection != v)
                                            setState(() {
                                              reset();
                                              selection = v!;
                                            });
                                        }),
                                  if (showFallback) ...[
                                    if (manual == null) Text(l.missingGuide),
                                    if (kharifPages[region] case final int page)
                                      TextButton.icon(
                                          onPressed: () => open(
                                              '${CropGuide.kharif}#page=${page + 16}'),
                                          icon: const Icon(
                                              Icons.menu_book_outlined),
                                          label: Text(
                                              'ICAR · Kharif 2025 · ${regionNames[region]} · p. $page')),
                                    if (region.isNotEmpty && crop.isNotEmpty)
                                      OutlinedButton.icon(
                                          onPressed: () => useTarget(
                                              '${regionNames[region]} · $cropName'),
                                          icon: const Icon(
                                              Icons.description_outlined),
                                          label: Text(l.adviserPlan)),
                                    if (manual != null)
                                      Text(
                                          '${l.localPlan} · ${describeTarget(l, manual)}',
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold)),
                                    TextButton.icon(
                                        onPressed: () => open(
                                            'https://soilhealth.dac.gov.in/'),
                                        icon: const Icon(Icons.open_in_new),
                                        label: Text(l.soilCardTitle))
                                  ],
                                  if (guide != null)
                                    Align(
                                        alignment:
                                            AlignmentDirectional.centerStart,
                                        child: TextButton.icon(
                                            onPressed: () => open(guide.page ==
                                                    null
                                                ? guide.source
                                                : "${guide.source}#page=${guide.page! + 16}"),
                                            icon: const Icon(Icons.open_in_new,
                                                size: 17),
                                            label: Text(
                                                '${guide.publisher}${guide.page == null ? "" : " · p. ${guide.page}"} · ${l.viewGuide}'))),
                                ]),
                                if (ready) ...[
                                  section('02', l.area, Icons.straighten, [
                                    FarmPicker<bool>(
                                        value: hectares,
                                        decoration: InputDecoration(
                                            labelText: l.areaUnit),
                                        items: [
                                          DropdownMenuItem(
                                              value: true,
                                              child: Text(l.hectare)),
                                          DropdownMenuItem(
                                              value: false, child: Text(l.acre))
                                        ],
                                        onChanged: (v) =>
                                            setState(() => hectares = v!)),
                                    const SizedBox(height: 8),
                                    TextField(
                                        controller: areaController,
                                        keyboardType: const TextInputType
                                            .numberWithOptions(decimal: true),
                                        decoration: InputDecoration(
                                            labelText: l.plotSize,
                                            suffixText:
                                                hectares ? l.hectare : l.acre,
                                            border: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(14)),
                                            errorText: areaText.isNotEmpty &&
                                                    result == null
                                                ? l.invalidAmount
                                                : null),
                                        onChanged: (v) => setState(
                                            () => areaText = v.trim())),
                                    const SizedBox(height: 10),
                                    TimingPanel(
                                        guide: guide,
                                        area: result == null
                                            ? null
                                            : area *
                                                (hectares ? 1 : .40468564224),
                                        stage: stage,
                                        onStage: (v) =>
                                            setState(() => stage = v)),
                                  ]),
                                  if (result != null)
                                    section('03', l.referenceProducts,
                                        Icons.shopping_basket_outlined, [
                                      if (result.urea > 0)
                                        product(l.ureaProduct, '46-0-0',
                                            result.urea),
                                      if (result.ssp > 0)
                                        product(l.sspProduct, 'SSP 0-16-0',
                                            result.ssp),
                                      if (result.mop > 0)
                                        product(l.mopProduct, 'MOP 0-0-60',
                                            result.mop),
                                      const Divider(),
                                      if (result.ssp > 0)
                                        Text(
                                            '${l.shopSecondary} · S ${(result.ssp * .11).toStringAsFixed(2)} kg'),
                                      const SizedBox(height: 12),
                                      FilledButton.icon(
                                          style: FilledButton.styleFrom(
                                              backgroundColor: _pine,
                                              padding:
                                                  const EdgeInsets.all(14)),
                                          icon: const Icon(
                                              Icons.storefront_outlined),
                                          label: Text(l.showShop),
                                          onPressed: () {
                                            FocusScope.of(context).unfocus();
                                            Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                    builder: (_) => ShopList(
                                                        title: (loc) {
                                                          final title = guide !=
                                                                  null
                                                              ? guideTitle(
                                                                  loc, guide)
                                                              : '${loc.localPlan} · ${loc.regionNames[region]} · ${loc.cropNames[crop] ?? cropName} · ${describeTarget(loc, manual!)}';
                                                          return stage ==
                                                                  Stage.season
                                                              ? title
                                                              : '$title · ${stageLabel(loc, stage)}';
                                                        },
                                                        area: areaText,
                                                        hectares: hectares,
                                                        weights: result,
                                                        details: shop)));
                                          }),
                                      const SizedBox(height: 12),
                                      Text(l.beforeBuying,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w600)),
                                    ]),
                                  ExpansionTile(
                                      title: Text(l.productBasis),
                                      childrenPadding: const EdgeInsets.all(14),
                                      children: [
                                        Text(
                                            '${manual == null ? l.regionalBasis : l.adviserPlan}\nN · P₂O₅ · K₂O   ${guide?.n ?? manual!.n} – ${guide?.p ?? manual!.p} – ${guide?.k ?? manual!.k} kg/ha'),
                                        const SizedBox(height: 10),
                                        Text(l.nutrientMath),
                                        TextButton(
                                            onPressed: () =>
                                                open(CropGuide.gradesSource),
                                            child: Text(l.gradeGuide))
                                      ])
                                ]
                              ]))
                    ]))));
  }
}
