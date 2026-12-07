import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../data/local/app_database.dart';
import '../../data/repositories/providers.dart';

/// Exchange rates for 1 unit of [base].
class RateTable {
  final String base;
  final Map<String, double> rates;

  /// When the rates were published (online) or entered (manual).
  final DateTime asOf;

  /// False when the rates came from the device's saved copy, not the internet.
  final bool isLive;

  const RateTable({required this.base, required this.rates, required this.asOf, required this.isLive});
}

/// One exchange rate: 1 [from] = [rate] [to].
class RateQuote {
  final String from;
  final String to;
  final double rate;
  final DateTime asOf;
  final bool isLive;

  /// 'online' or 'manual'.
  final String source;

  const RateQuote({
    required this.from,
    required this.to,
    required this.rate,
    required this.asOf,
    required this.isLive,
    required this.source,
  });
}

final exchangeRateServiceProvider = Provider<ExchangeRateService>((ref) {
  return ExchangeRateService(ref.watch(databaseProvider));
});

/// Market exchange rates from the free open.er-api.com service (no key,
/// updated daily). Every download is saved in the exchange_rates table, so
/// the app still has rates offline.
class ExchangeRateService {
  ExchangeRateService(this._db, {http.Client? client}) : _client = client ?? http.Client();

  static const attribution = 'Rates by Exchange Rate API (open.er-api.com)';
  static const _timeout = Duration(seconds: 12);

  /// Downloads in this session, so screens reopening do not download again.
  static final Map<String, RateTable> _session = {};
  static const _sessionMaxAge = Duration(minutes: 30);
  static final Map<String, DateTime> _downloadedAt = {};

  final AppDatabase _db;
  final http.Client _client;

  /// Rates for 1 [base]: downloaded when possible, else the saved copy.
  /// Null when there is neither (offline on first use).
  Future<RateTable?> latest(String base, {bool forceRefresh = false}) async {
    base = base.toUpperCase();
    final recent = _session[base];
    final fetchedAt = _downloadedAt[base];
    if (!forceRefresh &&
        recent != null &&
        fetchedAt != null &&
        DateTime.now().difference(fetchedAt) < _sessionMaxAge) {
      return recent;
    }
    final RateTable table;
    try {
      table = await _download(base);
    } catch (_) {
      return _savedTable(base); // offline or service down
    }
    _session[base] = table;
    _downloadedAt[base] = DateTime.now();
    try {
      await _save(table);
    } catch (_) {
      // Not saved for offline use this time; the live rates still work.
    }
    return table;
  }

  /// Every rate is worked out through US dollars: the service publishes the
  /// dollar table with the most digits, while a table based on a small unit
  /// is rounded hard (1 IDR = 0.005063 INR, 1 VND = 0.000038 USD).
  static const _pivot = 'USD';

  /// The rate from [from] to [to]: live when online, else the newest saved
  /// rate (from the saved dollar table, or one the user typed in).
  Future<RateQuote?> quote(String from, String to, {bool forceRefresh = false}) async {
    from = from.toUpperCase();
    to = to.toUpperCase();
    if (from == to) {
      return RateQuote(from: from, to: to, rate: 1, asOf: DateTime.now(), isLive: true, source: 'online');
    }
    final table = await latest(_pivot, forceRefresh: forceRefresh);
    final perFrom = table?.rates[from];
    final perTo = table?.rates[to];
    if (table != null && perFrom != null && perTo != null && perFrom > 0 && perTo > 0) {
      final viaDollar = RateQuote(
        from: from,
        to: to,
        rate: perTo / perFrom,
        asOf: table.asOf,
        isLive: table.isLive,
        source: 'online',
      );
      if (table.isLive) return viaDollar;
      // Offline: a rate typed in after the saved table was published wins.
      final saved = await _savedQuote(from, to);
      return saved != null && saved.asOf.isAfter(viaDollar.asOf) ? saved : viaDollar;
    }
    // A currency missing from the dollar table: saved or typed-in rates only.
    return _savedQuote(from, to);
  }

  /// Saves a rate the user typed in, for use when offline.
  Future<void> saveManualRate(String from, String to, double rate) async {
    from = from.toUpperCase();
    to = to.toUpperCase();
    await _db.into(_db.exchangeRates).insertOnConflictUpdate(ExchangeRatesCompanion.insert(
          id: '${from}_$to',
          baseCurrency: from,
          quoteCurrency: to,
          rate: rate,
          source: const Value('manual'),
          updatedAt: Value(DateTime.now()),
        ));
  }

  Future<RateTable> _download(String base) async {
    final response = await _client
        .get(Uri.parse('https://open.er-api.com/v6/latest/$base'))
        .timeout(_timeout);
    if (response.statusCode != 200) {
      throw Exception('Exchange rates unavailable (HTTP ${response.statusCode})');
    }
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    if (body['result'] != 'success') {
      throw Exception('Exchange rates unavailable (${body['error-type'] ?? 'unknown error'})');
    }
    final raw = body['rates'] as Map<String, dynamic>;
    final rates = <String, double>{
      for (final e in raw.entries)
        if (e.value is num && (e.value as num) > 0) e.key.toUpperCase(): (e.value as num).toDouble(),
    };
    rates[base] = 1;
    final unix = body['time_last_update_unix'];
    final asOf = unix is int ? DateTime.fromMillisecondsSinceEpoch(unix * 1000) : DateTime.now();
    return RateTable(base: base, rates: rates, asOf: asOf, isLive: true);
  }

  Future<void> _save(RateTable table) async {
    await _db.batch((batch) {
      for (final e in table.rates.entries) {
        if (e.key == table.base) continue;
        batch.insert(
          _db.exchangeRates,
          ExchangeRatesCompanion.insert(
            id: '${table.base}_${e.key}',
            baseCurrency: table.base,
            quoteCurrency: e.key,
            rate: e.value,
            source: const Value('online'),
            updatedAt: Value(table.asOf),
          ),
          mode: InsertMode.insertOrReplace,
        );
      }
    });
  }

  Future<RateTable?> _savedTable(String base) async {
    final rows = await (_db.select(_db.exchangeRates)
          ..where((r) => r.baseCurrency.equals(base) & r.source.equals('online')))
        .get();
    if (rows.isEmpty) return null;
    final asOf = rows.map((r) => r.updatedAt).reduce((a, b) => a.isAfter(b) ? a : b);
    return RateTable(
      base: base,
      rates: {for (final r in rows) r.quoteCurrency: r.rate, base: 1},
      asOf: asOf,
      isLive: false,
    );
  }

  /// The newest saved rate, found directly, inverted, or through a third
  /// currency both are saved against.
  Future<RateQuote?> _savedQuote(String from, String to) async {
    final rows = await _db.select(_db.exchangeRates).get();
    RateQuote? best;
    void consider(double rate, DateTime asOf, String source) {
      if (!(rate > 0) || !rate.isFinite) return;
      if (best == null || asOf.isAfter(best!.asOf)) {
        best = RateQuote(from: from, to: to, rate: rate, asOf: asOf, isLive: false, source: source);
      }
    }

    final byBase = <String, Map<String, ExchangeRate>>{};
    for (final r in rows) {
      if (r.baseCurrency == from && r.quoteCurrency == to) consider(r.rate, r.updatedAt, r.source);
      if (r.baseCurrency == to && r.quoteCurrency == from) consider(1 / r.rate, r.updatedAt, r.source);
      byBase.putIfAbsent(r.baseCurrency, () => {})[r.quoteCurrency] = r;
    }
    if (best != null) return best;

    // Across a third currency: rate(base -> to) / rate(base -> from).
    for (final quotes in byBase.values) {
      final viaFrom = quotes[from];
      final viaTo = quotes[to];
      if (viaFrom == null || viaTo == null) continue;
      final older = viaFrom.updatedAt.isBefore(viaTo.updatedAt) ? viaFrom.updatedAt : viaTo.updatedAt;
      final manual = viaFrom.source == 'manual' || viaTo.source == 'manual';
      consider(viaTo.rate / viaFrom.rate, older, manual ? 'manual' : 'online');
    }
    return best;
  }
}
