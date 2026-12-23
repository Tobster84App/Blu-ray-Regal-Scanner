import 'dart:convert';

import '../metadata/metadata_provider.dart';
import 'format_detector.dart';
import 'matcher.dart';
import 'models.dart';
import 'spine_matcher.dart';

/// Speichert/liest Scan-Ergebnisse als JSON (für den Scan-Verlauf).
String encodeResults(List<SpineResult> results) => jsonEncode([
      for (final r in results)
        {
          'box': r.box.toJson(),
          'poly': [for (final p in r.polygon) p.toJson()],
          'raw': r.rawText,
          'clean': r.cleanedText,
          'fmt': r.format?.name,
          'status': r.status.name,
          'cands': [
            for (final c in r.candidates) {'hit': _hitToJson(c.hit), 'score': c.score},
          ],
          if (r.chosen != null) 'chosen': _hitToJson(r.chosen!),
          'accepted': r.accepted,
          'manual': r.manual,
          'ai': r.fromAi,
          if (r.duplicate) 'dup': true,
          if (r.error != null) 'error': r.error,
        },
    ]);

List<SpineResult> decodeResults(String json) {
  final list = jsonDecode(json) as List;
  return [
    for (final m in list.cast<Map<String, dynamic>>())
      SpineResult(
        box: Box.fromJson(m['box'] as Map<String, dynamic>),
        polygon: [
          for (final p in (m['poly'] as List).cast<Map<String, dynamic>>())
            Pt((p['x'] as num).toDouble(), (p['y'] as num).toDouble()),
        ],
        rawText: m['raw'] as String? ?? '',
        cleanedText: m['clean'] as String? ?? '',
        format: m['fmt'] == null ? null : DiscFormat.values.byName(m['fmt'] as String),
        status: MatchStatus.values.byName(m['status'] as String),
        candidates: [
          for (final c in (m['cands'] as List? ?? const []).cast<Map<String, dynamic>>())
            ScoredHit(_hitFromJson(c['hit'] as Map<String, dynamic>), (c['score'] as num).toDouble()),
        ],
        manual: m['manual'] == true,
        fromAi: m['ai'] == true,
        error: m['error'] as String?,
      )
        ..chosen = m['chosen'] == null ? null : _hitFromJson(m['chosen'] as Map<String, dynamic>)
        ..duplicate = m['dup'] == true
        ..accepted = m['accepted'] == true,
  ];
}

Map<String, dynamic> _hitToJson(SearchHit h) => {
      'id': h.id,
      'type': h.type.name,
      'title': h.title,
      'orig': h.originalTitle,
      'year': h.year,
      'poster': h.posterUrl,
      'pop': h.popularity,
    };

SearchHit _hitFromJson(Map<String, dynamic> j) => SearchHit(
      id: j['id'] as String,
      type: mediaTypeFromString(j['type'] as String),
      title: j['title'] as String,
      originalTitle: j['orig'] as String?,
      year: j['year'] as int?,
      posterUrl: j['poster'] as String?,
      popularity: (j['pop'] as num?)?.toDouble(),
    );

/// Kurzübersicht für die Verlaufsliste.
({int green, int yellow, int red, int grey, int accepted}) summarize(List<SpineResult> r) => (
      green: r.where((x) => x.status == MatchStatus.green).length,
      yellow: r.where((x) => x.status == MatchStatus.yellow).length,
      red: r.where((x) => x.status == MatchStatus.red).length,
      grey: r.where((x) => x.status == MatchStatus.grey).length,
      accepted: r.where((x) => x.accepted).length,
    );
