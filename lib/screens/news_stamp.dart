import 'package:flutter/material.dart';

class NewsStamp extends StatelessWidget {
  const NewsStamp(this.article, {super.key, this.light = false});
  final Map<String, dynamic> article;
  final bool light;
  @override
  Widget build(BuildContext context) {
    final time =
        DateTime.tryParse(article['publishedAt']?.toString() ?? '')?.toLocal();
    final source = article['source']?.toString() ?? '';
    final style = TextStyle(
        color: light ? Colors.white : const Color(0xff336049),
        fontSize: 13,
        fontWeight: FontWeight.w600);
    return Wrap(spacing: 14, runSpacing: 5, children: [
      if (source.isNotEmpty)
        Text(source,
            maxLines: 1, overflow: TextOverflow.ellipsis, style: style),
      if (time != null)
        Text(MaterialLocalizations.of(context).formatMediumDate(time),
            style: style),
      if (time != null)
        Text(TimeOfDay.fromDateTime(time).format(context), style: style)
    ]);
  }
}
