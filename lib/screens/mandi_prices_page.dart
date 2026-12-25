import 'farm_picker.dart';
import 'commodity_catalog.dart';
import '../services/auto_translate_service.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

// Public, ten-row test credential from the government's Swagger specification.
// https://www.data.gov.in/backend/dataapi/v1/swagger/9ef84268-d588-465a-a308-a864a43d0070
const _publicTestKey =
    '579b464db66ec23bdd000001cdd3946e44ce4aad7209ff7b23ac571b';

class MandiQuote {
  final String market, district, state, crop, variety, grade, day;
  final double price;
  final double? low, high;
  late final DateTime date = DateFormat('dd/MM/yyyy', 'en_US').parseStrict(day);

  MandiQuote(this.market, this.district, this.state, this.crop, this.variety,
      this.grade, this.day, this.price, this.low, this.high);

  static MandiQuote? parse(Map row) {
    String field(String name) => row[name]?.toString().trim() ?? '';
    final price = double.tryParse(field('modal_price'));
    final fields = [
      'market',
      'district',
      'state',
      'commodity',
      'variety',
      'grade',
      'arrival_date'
    ].map(field).toList();
    if (fields.any((v) => v.isEmpty) ||
        price == null ||
        !price.isFinite ||
        price <= 0) {
      return null;
    }
    try {
      DateFormat('dd/MM/yyyy', 'en_US').parseStrict(fields[6]);
    } on FormatException {
      return null;
    }
    final low = double.tryParse(field('min_price')),
        high = double.tryParse(field('max_price'));
    final valid = low != null &&
        high != null &&
        low.isFinite &&
        high.isFinite &&
        low > 0 &&
        low <= price &&
        price <= high;
    return MandiQuote(fields[0], fields[1], fields[2], fields[3], fields[4],
        fields[5], fields[6], price, valid ? low : null, valid ? high : null);
  }

  String get location => '$market · $district, $state';

  bool matches(String commodity, String region) =>
      crop.toLowerCase() == commodity.trim().toLowerCase() &&
      (region.trim().isEmpty ||
          state.toLowerCase() == region.trim().toLowerCase());
}

class MandiPricesPage extends StatefulWidget {
  const MandiPricesPage({super.key});
  @override
  State<MandiPricesPage> createState() => _MandiPricesPageState();
}

class _MandiPricesPageState extends State<MandiPricesPage> {
  String crop = 'Onion', state = '';
  final extraNames = <String>{};
  bool refreshing = false;
  Future<void> refreshNames() async {
    final l = AppLocalizations.of(context)!;
    setState(() => refreshing = true);
    try {
      final key = dotenv.env['DATA_GOV_IN_API_KEY']!;
      int offset = 0;
      final names = <String>{};
      while (mounted) {
        final uri = Uri.https('api.data.gov.in',
            '/resource/9ef84268-d588-465a-a308-a864a43d0070', {
          'format': 'json',
          'limit': '5000',
          'offset': '$offset',
          'api-key': key
        });
        final response =
            await http.get(uri).timeout(const Duration(seconds: 30));
        if (response.statusCode != 200) throw const FormatException();
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final rows = data['records'] as List;
        for (final row in rows) {
          final name = row['commodity']?.toString().trim();
          if (name != null && name.isNotEmpty) names.add(name);
        }
        offset += rows.length;
        if (rows.isEmpty || offset >= int.parse(data['total'].toString()))
          break;
      }
      if (mounted) setState(() => extraNames.addAll(names));
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l.feedUnavailable)));
    } finally {
      if (mounted) setState(() => refreshing = false);
    }
  }

  final scroll = ScrollController();
  final search = TextEditingController();
  bool searching = false;
  final quotes = <MandiQuote>[];
  String activeCrop = '', activeState = '';
  String Function(AppLocalizations)? message;
  int offset = 0;
  bool loading = false, more = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (activeCrop.isEmpty) fetch();
  }

  @override
  void dispose() {
    scroll.dispose();
    search.dispose();
    super.dispose();
  }

  Future<void> fetch({bool append = false}) async {
    if (loading) return;
    if (!append && crop.isEmpty) {
      setState(() => message = (l) => l.enterCommodity);
      return;
    }
    setState(() {
      loading = true;
      message = null;
      if (!append) {
        activeCrop = crop;
        activeState = state;
        offset = 0;
        quotes.clear();
        search.clear();
        searching = false;
        more = false;
      }
    });
    try {
      final key = dotenv.env['DATA_GOV_IN_API_KEY']?.trim() ?? '';
      final limit = key.isEmpty ? 10 : 500;
      final uri = Uri.https(
          'api.data.gov.in', '/resource/9ef84268-d588-465a-a308-a864a43d0070', {
        'api-key': key.isEmpty ? _publicTestKey : key,
        'format': 'json',
        'limit': '$limit',
        'offset': '$offset',
        'filters[commodity]': activeCrop,
        if (activeState.isNotEmpty) 'filters[state.keyword]': activeState,
      });
      final res = await http.get(uri).timeout(const Duration(seconds: 20));
      if (!mounted) return;
      if (res.statusCode == 401 || res.statusCode == 403) {
        setState(() => message = (l) => l.feedDenied);
        return;
      }
      if (res.statusCode == 429) {
        setState(() => message = (l) => l.feedLimit);
        return;
      }
      if (res.statusCode != 200) throw const FormatException();
      final data = jsonDecode(utf8.decode(res.bodyBytes));
      if (data['status'] != 'ok' || data['records'] is! List) {
        throw const FormatException();
      }
      final rows = data['records'] as List;
      // The government commodity filter may include related crops, e.g. Onion Green.
      final parsed = rows
          .whereType<Map>()
          .map(MandiQuote.parse)
          .whereType<MandiQuote>()
          .where((r) => r.matches(activeCrop, activeState));
      setState(() {
        quotes.addAll(parsed);
        quotes.sort((a, b) {
          final byDate = b.date.compareTo(a.date);
          if (byDate != 0) return byDate;
          final byPrice = b.price.compareTo(a.price);
          return byPrice != 0 ? byPrice : a.location.compareTo(b.location);
        });
        offset += rows.length;
        final total = int.tryParse(data['total'].toString());
        more = rows.isNotEmpty &&
            (total == null ? rows.length == limit : offset < total);
        if (quotes.isEmpty) {
          message = (l) => l.noPrices;
        }
      });
    } catch (_) {
      if (mounted) {
        setState(() => message = (l) => l.feedUnavailable);
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final names = {
      ...loc.cropNames,
      for (final c in extraNames)
        if (!catalogEn.containsKey(c) && !loc.cropNames.containsKey(c)) c: c
    };
    final regions = loc.regionNames;
    final filter = search.text.trim().toLowerCase();
    final visible = quotes
        .where((r) =>
            filter.isEmpty ||
            ('${r.location} ${regions[r.state] ?? ''}')
                .toLowerCase()
                .contains(filter))
        .toList();
    final priceFormat = NumberFormat('#,##,##0.##', 'en_IN');
    String money(double n) => '₹${priceFormat.format(n)}';
    String display(String value) => switch (value.toLowerCase()) {
          'local' => loc.localGrade,
          'other' => loc.otherVariety,
          'red' => loc.redVariety,
          'white' => loc.whiteVariety,
          _ => value
        };
    return Scaffold(
        appBar: AppBar(title: Text(loc.mandiTitle), actions: [
          if (quotes.isNotEmpty)
            IconButton(
                tooltip: loc.findMarket,
                icon: Icon(searching ? Icons.close : Icons.search),
                onPressed: () => setState(() {
                      scroll.jumpTo(0);
                      searching = !searching;
                      search.clear();
                    })),
          IconButton(
              tooltip: loc.searchPrices,
              onPressed: loading || refreshing
                  ? null
                  : () {
                      scroll.jumpTo(0);
                      fetch();
                      refreshNames();
                    },
              icon: refreshing
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.refresh))
        ]),
        body: CustomScrollView(controller: scroll, slivers: [
          SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              sliver: SliverToBoxAdapter(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                    Text(loc.mandiSource),
                    FarmPicker<String>(
                        decoration: InputDecoration(labelText: loc.commodity),
                        value: crop,
                        items: [
                          for (final e
                              in names.entries.toList()
                                ..sort((a, b) => a.value.compareTo(b.value)))
                            DropdownMenuItem(value: e.key, child: Text(e.value))
                        ],
                        onChanged: loading
                            ? null
                            : (v) {
                                crop = v!;
                                fetch();
                              }),
                    FarmPicker<String>(
                        decoration: InputDecoration(labelText: loc.stateLabel),
                        value: state,
                        items: [
                          DropdownMenuItem(
                              value: '', child: Text(loc.allRegions)),
                          for (final e
                              in regions.entries.toList()
                                ..sort((a, b) => a.value.compareTo(b.value)))
                            DropdownMenuItem(value: e.key, child: Text(e.value))
                        ],
                        onChanged: loading
                            ? null
                            : (v) {
                                state = v!;
                                fetch();
                              }),
                    if (loading) const LinearProgressIndicator(),
                    if (message != null) ...[
                      Text(message!(loc)),
                      TextButton(
                          onPressed: loading ? null : () => fetch(),
                          child: Text(loc.searchPrices))
                    ],
                    if (quotes.isEmpty && activeState.isNotEmpty && !loading)
                      TextButton(
                          onPressed: () {
                            state = '';
                            fetch();
                          },
                          child: Text(loc.searchAllRegions)),
                    if (searching)
                      TextField(
                          controller: search,
                          autofocus: true,
                          decoration: InputDecoration(
                              labelText: loc.findMarket,
                              prefixIcon: const Icon(Icons.search)),
                          onChanged: (_) => setState(() {})),
                    if (quotes.isNotEmpty)
                      Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Text(visible.isEmpty
                              ? loc.noMatchingMarket
                              : loc.reportsLoaded(visible.length))),
                  ]))),
          SliverList.builder(
              itemCount: visible.length,
              itemBuilder: (context, i) {
                final r = visible[i];
                return Card(
                    color: Colors.white,
                    margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                    child: Padding(
                        padding: const EdgeInsets.all(15),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(r.market,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(fontWeight: FontWeight.bold)),
                              Text(
                                  '${r.district} · ${regions[r.state] ?? r.state}'),
                              const SizedBox(height: 8),
                              Text('${money(r.price)}/${loc.quintalUnit}',
                                  style: const TextStyle(
                                      fontSize: 22,
                                      color: Color(0xff155534),
                                      fontWeight: FontWeight.bold)),
                              if (r.low != null)
                                Text(
                                    '${loc.priceRange}  ${money(r.low!)} – ${money(r.high!)}'),
                              const SizedBox(height: 6),
                              Text(
                                  '${display(r.variety)} · ${display(r.grade)} · ${r.day}',
                                  style: Theme.of(context).textTheme.bodyMedium)
                            ])));
              }),
          if (more)
            SliverToBoxAdapter(
                child: TextButton(
                    onPressed: loading ? null : () => fetch(append: true),
                    child: Text(loc.moreMarkets))),
          const SliverSafeArea(
              sliver: SliverToBoxAdapter(child: SizedBox(height: 12)),
              top: false)
        ]));
  }
}
