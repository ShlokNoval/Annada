import 'fertilizer_plan.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../features/yield_predictor/screens/map_screen.dart';
import 'Fertilizer_Calculator.dart';
import 'gemini_page.dart';
import 'image_detection.dart';
import 'mandi_prices_page.dart';
import 'map1.dart';
import 'todo_page.dart';
import 'yojna_page.dart';

class TutorialPage extends StatefulWidget {
  const TutorialPage({super.key});
  @override
  State<TutorialPage> createState() => _TutorialPageState();
}

enum Topic { app, crops, inputs, weather, markets, schemes, regional }

class Lesson {
  const Lesson(this.topic, this.icon, this.title, this.steps, [this.open]);
  final Topic topic;
  final IconData icon;
  final String title;
  final List<String> steps;
  final Widget? open;
}

List<Lesson> farmerLessons(AppLocalizations l) {
  const planner = FertilizerCalculatorPage();
  const map = YieldMapScreen();
  const assessment = ImageDetectionPage();
  const schemes = YojnaPage();
  const prices = MandiPricesPage();
  return [
    Lesson(Topic.inputs, Icons.grass, l.tutorialFertilizerTitle,
        [l.guideFertilizer, l.timingNotice, l.beforeBuying], planner),
    Lesson(Topic.crops, Icons.add_a_photo_outlined, l.cropDetectionTitle,
        [l.guideDetection, l.fieldExample, l.uploadAndAnalyze], assessment),
    Lesson(Topic.app, Icons.touch_app_outlined, l.tutorialGettingStartedTitle,
        [l.selectLanguage, l.newsHint, l.guideVoice]),
    Lesson(Topic.inputs, Icons.storefront_outlined, l.showShop,
        [l.guideFertilizer, l.shopLabel, l.shopUnits, l.shopGuide], planner),
    Lesson(
        Topic.weather,
        Icons.map_outlined,
        l.harvestTitle,
        [l.outlineField, '${l.selectCrop} → ${l.stateLabel}', l.harvestNote],
        map),
    Lesson(Topic.markets, Icons.price_change_outlined, l.mandiTitle,
        [l.marketHint, l.mandiSource, l.moreMarkets], prices),
    Lesson(
        Topic.schemes,
        Icons.account_balance_outlined,
        l.guideStatus,
        [l.guideRegistration, l.registrationReady, l.findRegistration],
        schemes),
    Lesson(Topic.app, Icons.alarm, l.todoTitle,
        [l.taskHint, l.timePassed, l.reminderLate], const TodoPage()),
    Lesson(
        Topic.crops,
        Icons.science_outlined,
        l.tutorialSoilTitle,
        [l.optionalField, l.soilAdd, l.soilInstructions, l.attachSoil],
        assessment),
    Lesson(
        Topic.inputs,
        Icons.calculate_outlined,
        l.productBasis,
        [
          l.regionalBasis,
          l.nutrientMath,
          '60 kg P₂O₅ ÷ 0.16 = 375 kg SSP',
          l.shopUnits
        ],
        planner),
    Lesson(
        Topic.crops,
        Icons.compare_arrows,
        l.carbonCompare,
        [
          l.guideSoil,
          l.sampleConfirmation,
          l.dateOrder,
          '0.45% → 0.60% · ${l.carbonChange("0.15")}'
        ],
        assessment),
    Lesson(Topic.weather, Icons.cloud_outlined, l.forecastTitle,
        [l.tapForecast, l.forecastNote]),
    Lesson(Topic.inputs, Icons.description_outlined, l.adviserPlan,
        [l.missingGuide, l.seasonalUnits, l.beforeBuying], planner),
    Lesson(Topic.app, Icons.record_voice_over_outlined, l.voiceName,
        [l.guideVoice, '${l.voiceHome} · ${l.voiceNews} · ${l.voiceBack}']),
    Lesson(Topic.crops, Icons.eco_outlined, l.tutorialRotationTitle,
        [l.tutorialRotationContent, l.taskHint], const TodoPage()),
    Lesson(Topic.markets, Icons.pin_drop_outlined, l.nearbyShops,
        [l.checkStock, l.shopLabel, l.beforeBuying], const Map1Page()),
    Lesson(Topic.inputs, Icons.event_note_outlined, l.growthStage,
        [l.guideFertilizer, l.timingNotice, l.taskHint], planner),
    Lesson(
        Topic.weather,
        Icons.water_drop_outlined,
        l.grossRain,
        [
          l.outlineField,
          l.rainMethod,
          '0.5 ha × 70 mm × 10 = 350 m³',
          l.inspectRain
        ],
        map),
    Lesson(Topic.crops, Icons.bug_report_outlined, l.tutorialIPMTitle,
        [l.tutorialIPMContent, l.guideDetection, l.fieldExample], assessment),
    Lesson(Topic.schemes, Icons.verified_user_outlined, l.pmfbName,
        [l.cropInsurance, l.cropWindow, l.farmerCorner], schemes),
    Lesson(
        Topic.schemes,
        Icons.fact_check_outlined,
        '${l.pmfbName} · ${l.checkStatus}',
        [l.policyReady, l.policyStatus],
        schemes),
    Lesson(
        Topic.schemes,
        Icons.assignment_ind_outlined,
        '${l.pmKisanName} · ${l.prepareApply}',
        [l.identityReady, l.landCheck, l.newRegistration],
        schemes),
    Lesson(Topic.schemes, Icons.biotech_outlined, l.soilHealthName,
        [l.soilHealthDesc, l.guideSoil, l.soilInstructions], schemes),
    Lesson(Topic.app, Icons.forum_outlined, l.tutorialAssistantTitle,
        [l.chatHint, l.fieldExample, l.shopCheck], const GeminiPage()),
    Lesson(Topic.app, Icons.newspaper_outlined, l.latestNews,
        [l.selectCrop, l.newsHint]),
    Lesson(Topic.crops, Icons.water_outlined, l.tutorialIrrigationTitle,
        [l.tutorialIrrigationContent, l.forecastNote, l.rainMethod], map),
    Lesson(Topic.inputs, Icons.balance_outlined, l.shopMicro,
        [l.labRatings, l.shopLabel, l.shopFortified, l.shopNote], planner),
    Lesson(Topic.markets, Icons.find_in_page_outlined, l.findMarket,
        [l.guideMandi, l.mandiSource, l.priceRange], prices),
    for (final g in CropGuide.values)
      Lesson(
          Topic.regional,
          Icons.menu_book_outlined,
          guideTitle(l, g),
          [
            '${g.publisher}${g.page == null ? "" : " · Kharif 2025 · p. ${g.page}"} · ${l.regionalBasis}',
            '${l.seasonPlan} · N / P₂O₅ / K₂O\n${g.n} / ${g.p} / ${g.k} kg/ha',
            if (g.splits.isNotEmpty)
              '${g.crop == "Rice" ? l.afterTransplant : l.sowingDays} · ${g.splits.map((r) => "${r.day} d").join(" · ")}',
            l.beforeBuying
          ],
          FertilizerCalculatorPage(initialGuide: g)),
  ];
}

class _TutorialPageState extends State<TutorialPage> {
  final search = TextEditingController();
  Topic? filter;
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  static const pine = Color(0xff124e3d);
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final labels = <Topic?, String>{
      null: l.allGuides,
      Topic.regional: l.cropGuide,
      Topic.app: l.appHelp,
      Topic.crops: l.farmingTips,
      Topic.inputs: l.fertilizerCalculator,
      Topic.weather: l.rainComparison,
      Topic.markets: l.mandiTitle,
      Topic.schemes: l.governmentSchemesTitle
    };
    final entries = farmerLessons(l);
    final query = search.text.trim().toLowerCase();
    final matches = entries
        .where((e) =>
            (filter == null || filter == e.topic) &&
            [e.title, labels[e.topic]!, ...e.steps]
                .join(' ')
                .toLowerCase()
                .contains(query))
        .toList();
    return Scaffold(
        backgroundColor: const Color(0xfff3f6f2),
        appBar: AppBar(
            backgroundColor: pine,
            foregroundColor: Colors.white,
            title: Text(l.farmersGuideTitle)),
        body: SafeArea(
            child: CustomScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                slivers: [
              SliverToBoxAdapter(
                  child: Container(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
                      decoration: const BoxDecoration(
                          color: pine,
                          borderRadius: BorderRadius.vertical(
                              bottom: Radius.circular(24))),
                      child: TextField(
                          controller: search,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                              filled: true,
                              fillColor: Colors.white,
                              prefixIcon: const Icon(Icons.search, color: pine),
                              hintText: l.searchTutorialHint,
                              border: OutlineInputBorder(
                                  borderSide: BorderSide.none,
                                  borderRadius: BorderRadius.circular(16)),
                              suffixIcon: search.text.isEmpty
                                  ? null
                                  : IconButton(
                                      tooltip: MaterialLocalizations.of(context)
                                          .deleteButtonTooltip,
                                      icon: const Icon(Icons.close),
                                      onPressed: () =>
                                          setState(search.clear)))))),
              SliverToBoxAdapter(
                  child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
                      child: Row(children: [
                        for (final entry in labels.entries)
                          Padding(
                              padding: const EdgeInsetsDirectional.only(end: 7),
                              child: ChoiceChip(
                                  selected: filter == entry.key,
                                  showCheckmark: false,
                                  selectedColor: pine,
                                  backgroundColor: Colors.white,
                                  labelStyle: TextStyle(
                                      color: filter == entry.key
                                          ? Colors.white
                                          : pine,
                                      fontWeight: FontWeight.w600),
                                  label: Text(entry.value),
                                  onSelected: (_) =>
                                      setState(() => filter = entry.key)))
                      ]))),
              SliverToBoxAdapter(
                  child: Padding(
                      padding: const EdgeInsets.fromLTRB(18, 8, 18, 10),
                      child: Text('${labels[filter]} · ${matches.length}',
                          style: const TextStyle(
                              color: pine,
                              fontWeight: FontWeight.bold,
                              fontSize: 17)))),
              if (matches.isEmpty)
                SliverToBoxAdapter(
                    child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(children: [
                          const Icon(Icons.search_off, size: 50, color: pine),
                          Text(l.noTutorialsFound),
                          TextButton(
                              onPressed: () => setState(() {
                                    filter = null;
                                    search.clear();
                                  }),
                              child: Text(l.allGuides))
                        ]))),
              SliverPadding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 20),
                  sliver: SliverList.builder(
                      itemCount: matches.length,
                      itemBuilder: (ctx, i) {
                        final item = matches[i];
                        final field = item.topic == Topic.crops ||
                            item.topic == Topic.inputs;
                        final color = field ? pine : const Color(0xff295e76);
                        return Card(
                            key: ValueKey(entries.indexOf(item)),
                            margin: const EdgeInsets.only(bottom: 10),
                            color: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                                side:
                                    const BorderSide(color: Color(0xffdfe7de)),
                                borderRadius: BorderRadius.circular(18)),
                            child: ExpansionTile(
                                shape: const Border(),
                                collapsedShape: const Border(),
                                iconColor: pine,
                                leading: CircleAvatar(
                                    backgroundColor: field
                                        ? const Color(0xffe5f4e6)
                                        : const Color(0xffe6f2fa),
                                    child: Icon(item.icon,
                                        color: color, size: 21)),
                                title: Text(item.title,
                                    style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xff163e32))),
                                subtitle: Text(labels[item.topic]!,
                                    style:
                                        TextStyle(fontSize: 12, color: color)),
                                childrenPadding:
                                    const EdgeInsets.fromLTRB(16, 4, 16, 16),
                                expandedCrossAxisAlignment:
                                    CrossAxisAlignment.stretch,
                                children: [
                                  for (final (j, step) in item.steps.indexed)
                                    Padding(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 6),
                                        child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              CircleAvatar(
                                                  radius: 12,
                                                  backgroundColor:
                                                      const Color(0xffedf5ee),
                                                  child: Text('${j + 1}',
                                                      style: const TextStyle(
                                                          color: pine,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          fontSize: 12))),
                                              const SizedBox(width: 10),
                                              Expanded(
                                                  child: Text(step,
                                                      style: const TextStyle(
                                                          height: 1.4,
                                                          fontSize: 15)))
                                            ])),
                                  if (item.open != null)
                                    Padding(
                                        padding: const EdgeInsets.only(top: 10),
                                        child: FilledButton.icon(
                                            style: FilledButton.styleFrom(
                                                backgroundColor: pine),
                                            onPressed: () {
                                              FocusScope.of(context).unfocus();
                                              Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                      builder: (_) =>
                                                          item.open!));
                                            },
                                            icon:
                                                const Icon(Icons.arrow_forward),
                                            label: Text(switch (item.open) {
                                              FertilizerCalculatorPage() =>
                                                l.fertilizerCalculator,
                                              YieldMapScreen() =>
                                                l.rainComparison,
                                              YojnaPage() =>
                                                l.governmentSchemesTitle,
                                              TodoPage() => l.todoTitle,
                                              ImageDetectionPage() =>
                                                l.cropDetectionTitle,
                                              _ => item.title
                                            }))),
                                ]));
                      }))
            ])));
  }
}
