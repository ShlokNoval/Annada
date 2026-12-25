import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../main.dart';

class QuickTour extends StatefulWidget {
  const QuickTour({super.key, this.replay = false});
  final bool replay;
  static const seenKey = 'annada_quick_tour_v1';
  @override
  State<QuickTour> createState() => _QuickTourState();
}

class _QuickTourState extends State<QuickTour> {
  final controller = PageController();
  int page = 0;
  bool leaving = false;
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> finish() async {
    if (leaving) return;
    leaving = true;
    if (widget.replay) {
      Navigator.pop(context);
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(QuickTour.seenKey, true);
    if (mounted)
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => const AuthWrapper()));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final slides = [
      (Icons.grass_rounded, l.selectCrop, l.newsHint),
      (Icons.camera_alt_outlined, l.cropDetection, l.guideDetection),
      (Icons.storefront_outlined, l.mandiTitle, l.marketHint),
      (Icons.compost, l.fertilizerCalculator, l.guideFertilizer),
      (Icons.notifications_active_outlined, l.todoTitle, l.taskHint)
    ];
    return Scaffold(
        backgroundColor: const Color(0xfff3f8ee),
        body: SafeArea(
            child: Column(children: [
          Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(children: [
                Expanded(
                    child: Text(l.appTitle,
                        style: Theme.of(context).textTheme.titleLarge)),
                TextButton(onPressed: finish, child: Text(l.skipTour))
              ])),
          Expanded(
              child: PageView.builder(
                  controller: controller,
                  itemCount: slides.length,
                  onPageChanged: (v) => setState(() => page = v),
                  itemBuilder: (_, i) {
                    final (icon, title, body) = slides[i];
                    return Center(
                        child: SingleChildScrollView(
                            padding: const EdgeInsets.all(28),
                            child: Column(children: [
                              TweenAnimationBuilder<double>(
                                  tween: Tween(begin: .7, end: 1),
                                  duration: const Duration(milliseconds: 500),
                                  curve: Curves.easeOutBack,
                                  builder: (_, scale, child) => Transform.scale(
                                      scale: scale, child: child),
                                  child: CircleAvatar(
                                      radius: 84,
                                      backgroundColor: const Color(0xffdbeed2),
                                      child: Icon(icon,
                                          size: 88,
                                          color: const Color(0xff205a39)))),
                              const SizedBox(height: 32),
                              Text(title,
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(fontWeight: FontWeight.bold)),
                              const SizedBox(height: 14),
                              Text(body,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                      fontSize: 17, height: 1.5))
                            ])));
                  })),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (int i = 0; i < slides.length; i++)
              AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  margin: const EdgeInsets.all(4),
                  height: 8,
                  width: i == page ? 30 : 8,
                  decoration: BoxDecoration(
                      color: i == page
                          ? Colors.green.shade800
                          : Colors.green.shade200,
                      borderRadius: BorderRadius.circular(8)))
          ]),
          Padding(
              padding: const EdgeInsets.all(24),
              child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                      onPressed: page == slides.length - 1
                          ? finish
                          : () => controller.nextPage(
                              duration: const Duration(milliseconds: 330),
                              curve: Curves.easeOutCubic),
                      child: Text(page == slides.length - 1
                          ? l.continueButton
                          : l.next))))
        ])));
  }
}
