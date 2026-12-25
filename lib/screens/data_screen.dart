import 'news_stamp.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/auto_translate_service.dart';
import 'package:flutter/material.dart';
import 'package:annadaauth1/models/circle_data.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import 'news_service.dart';

class DataScreen extends StatefulWidget {
  final CircleData circle;

  const DataScreen({super.key, required this.circle});

  @override
  State<DataScreen> createState() => _DataScreenState();
}

class _DataScreenState extends State<DataScreen> {
  List<Map<String, dynamic>> newsList = [];
  bool isLoading = true;

  String? language;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final loc = AppLocalizations.of(context)!;
    if (language == loc.localeName) return;
    language = loc.localeName;
    isLoading = true;
    newsList = [];
    fetchNews(loc);
  }

  Future<void> fetchNews(AppLocalizations loc) async {
    try {
      final articles =
          await NewsService().fetchFarmingNews(loc, crop: widget.circle.name);
      if (mounted && language == loc.localeName) {
        setState(() {
          newsList = articles;
        });
      }
    } catch (e) {
      debugPrint("Error loading local news: $e");
    } finally {
      if (mounted && language == loc.localeName) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final local = AppLocalizations.of(context)!;

    final cropName = local.cropNames[widget.circle.name] ?? widget.circle.name;

    return Scaffold(
        backgroundColor: const Color(0xffeef4eb),
        appBar: AppBar(title: Text(cropName)),
        body: RefreshIndicator(
            onRefresh: () => fetchNews(local),
            child: ListView(
                padding: const EdgeInsets.all(16),
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(22),
                          gradient: const LinearGradient(
                              colors: [Color(0xff144d37), Color(0xff40784a)])),
                      child: Row(children: [
                        if (widget.circle.imageUrl.isNotEmpty)
                          CircleAvatar(
                              radius: 32,
                              backgroundImage:
                                  AssetImage(widget.circle.imageUrl))
                        else
                          const Icon(Icons.grass,
                              size: 44, color: Colors.white),
                        const SizedBox(width: 16),
                        Expanded(
                            child: Text(
                                local.cropInfo(widget.circle.name) ==
                                        local.noDescriptionAvailable
                                    ? local.newsHint
                                    : local.cropInfo(widget.circle.name),
                                style: const TextStyle(
                                    color: Colors.white, height: 1.45)))
                      ])),
                  Padding(
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      child: Text(local.latestNews,
                          style: Theme.of(context).textTheme.titleLarge)),
                  if (isLoading)
                    const LinearProgressIndicator()
                  else if (newsList.isEmpty)
                    Text(local.noNewsAvailable)
                  else
                    for (final article in newsList)
                      Card(
                          color: Colors.white,
                          clipBehavior: Clip.antiAlias,
                          margin: const EdgeInsets.only(bottom: 16),
                          child: InkWell(
                              onTap: () async {
                                try {
                                  final uri = Uri.parse(article['url']);
                                  if (['https', 'http'].contains(uri.scheme) &&
                                      await launchUrl(uri)) return;
                                } catch (_) {}
                                if (context.mounted)
                                  ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                          content: Text(local.serviceFailed)));
                              },
                              child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Image.network(article['imageUrl'],
                                        height: 155,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) =>
                                            const SizedBox.shrink()),
                                    Padding(
                                        padding: const EdgeInsets.all(16),
                                        child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              NewsStamp(article),
                                              const SizedBox(height: 12),
                                              Row(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Expanded(
                                                        child: Text(
                                                            article['title'],
                                                            style: const TextStyle(
                                                                fontSize: 18,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                                height: 1.3))),
                                                    const Icon(
                                                        Icons.open_in_new,
                                                        size: 19,
                                                        color: Colors.green)
                                                  ]),
                                              if (article['description'] != '')
                                                Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                            top: 10),
                                                    child: Text(
                                                        article['description'],
                                                        style: const TextStyle(
                                                            height: 1.45,
                                                            color: Color(
                                                                0xff425348))))
                                            ]))
                                  ])))
                ])));
  }
}
