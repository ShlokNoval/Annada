import '../services/auto_translate_service.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class NewsService {
  Future<List<Map<String, dynamic>>> fetchFarmingNews(AppLocalizations loc,
      {String? crop}) async {
    try {
      final keyword = const {
            'Ginger(Green)': 'Ginger',
            'Soyabean': 'Soybean',
            'Brinjal': 'Eggplant'
          }[crop] ??
          crop;
      final uri = Uri.https('newsapi.org', '/v2/everything', {
        'q': crop == null
            ? 'farming OR agriculture OR crops OR irrigation'
            : '"$keyword" AND agriculture',
        'language': 'en',
        'sortBy': 'publishedAt',
        'pageSize': '10',
        'apiKey': dotenv.env['NEWS_API_KEY']!,
      });
      final response = await http.get(uri).timeout(const Duration(seconds: 12));
      if (response.statusCode != 200) return [];
      final articles =
          jsonDecode(utf8.decode(response.bodyBytes))['articles'] as List;
      final items = <Map<String, dynamic>>[
        for (final a in articles.whereType<Map>())
          if (a['urlToImage'] != null && a['title'] != null && a['url'] != null)
            {
              'title': a['title'],
              'description': a['description'] ?? '',
              'imageUrl': a['urlToImage'],
              'publishedAt': a['publishedAt'],
              'url': a['url'],
              'source': a['source']?['name'] ?? ''
            }
      ];
      if (loc.localeName != 'en') {
        await Future.wait(items.map((item) async {
          final title =
              await AutoTranslateService.news(item['title'], loc.localeName);
          item['title'] = title ?? loc.newsTranslationFailed;
          item['description'] = crop == null
              ? ''
              : await AutoTranslateService.news(
                      item['description'], loc.localeName) ??
                  loc.newsTranslationFailed;
        }));
      }
      return items;
    } catch (_) {
      return [];
    }
  }
}
