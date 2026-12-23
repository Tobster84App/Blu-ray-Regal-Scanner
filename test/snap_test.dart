// Zuordnung KI-Titel → ML-Kit-Rahmen mit echten Daten der acht Testfotos.
import 'dart:convert';
import 'dart:io';

import 'package:discscanner/config/app_config.dart';
import 'package:discscanner/metadata/metadata_provider.dart';
import 'package:discscanner/recognition/ai_recognizer.dart';
import 'package:discscanner/recognition/matcher.dart';
import 'package:discscanner/recognition/models.dart';
import 'package:discscanner/recognition/spine_grouper.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final ocr = jsonDecode(File('test/fixtures/ocr_lines_run15.json').readAsStringSync()) as Map<String, dynamic>;
  final boxes = jsonDecode(File('test/fixtures/ai_boxes.json').readAsStringSync()) as Map<String, dynamic>;

  (List<AiSpine>, List<Spine>) load(String n) {
    final d = ocr[n] as Map<String, dynamic>;
    final lines = [
      for (final l in (d['lines'] as List).cast<Map<String, dynamic>>())
        () {
          final c = [
            for (final q in (l['corners'] as List).cast<Map<String, dynamic>>())
              Pt((q['x'] as num).toDouble(), (q['y'] as num).toDouble()),
          ];
          return OcrLine(text: l['text'] as String, box: Box.around(c),
              rotation: ScanRotation.values.byName(l['rot'] as String),
              confidence: (l['conf'] as num?)?.toDouble(), corners: c);
        }(),
    ];
    return (
      [
        for (final s in (boxes[n] as List).cast<Map<String, dynamic>>())
          AiSpine(title: s['t'] as String, box: s['b'] == null ? null : Box.fromJson(s['b'] as Map<String, dynamic>)),
      ],
      groupSpines(lines, imageWidth: (d['width'] as num).toDouble(), imageHeight: (d['height'] as num).toDouble()),
    );
  }

  test('Kein Rahmen landet auf einer Hülle mit anderem Titel', () {
    var fits = 0;
    for (final n in boxes.keys) {
      final (ai, spines) = load(n);
      final snap = snapToOcrSpines(ai, spines);
      expect(snap.where((j) => j >= 0).toSet().length, snap.where((j) => j >= 0).length);
      for (var i = 0; i < ai.length; i++) {
        if (snap[i] < 0) continue;
        final spine = spines[snap[i]];
        if (textFit(ai[i].title, spine) >= 0.6) {
          fits++;
        } else {
          expect(ai.where((x) => textFit(x.title, spine) >= 0.6), isEmpty,
              reason: '$n: ${ai[i].title} -> ${spine.cleanedText}');
        }
      }
    }
    expect(fits, greaterThanOrEqualTo(85));
  });

  test('Regal vom 23.12.: jeder Titel auf seiner Hülle', () {
    final (ai, spines) = load('shelf_08.jpg');
    final snap = snapToOcrSpines(ai, spines);
    String on(String part) {
      final i = ai.indexWhere((s) => s.title.toLowerCase().contains(part));
      return snap[i] < 0 ? '' : spines[snap[i]].cleanedText;
    }

    expect(on('zwei türme'), contains('zwei turme'));
    expect(on('rückkehr'), contains('kkehr'));
    expect(on('gravity'), 'gra vity');
    expect(on('walk the line'), 'walkthe line');
    expect(on('meerjungfrau'), 'die meerjungfrau');
  });

  test('Zu breiter KI-Rahmen wird an den Nachbarn gekürzt', () {
    Spine sp(double l, double r) => Spine(box: Box(l, 0, r, 100), polygon: Box(l, 0, r, 100).corners,
        lines: const [], cleanedLines: const ['x'], format: null, cutOff: false);
    const ai = [AiSpine(title: 'A', box: Box(0, 0, 10, 100)), AiSpine(title: 'B', box: Box(5, 0, 25, 100)),
      AiSpine(title: 'C', box: Box(20, 0, 30, 100))];
    final t = trimUnsnapped(ai, [sp(0, 10), sp(20, 30)], [0, -1, 1]);
    expect(t[0], isNull);
    expect((t[1]!.left, t[1]!.right), (10, 20));
  });

  test('Exakter langer Titel wird trotz geringer Beliebtheit grün', () {
    MatchStatus s(String title) => classify(
        [ScoredHit(SearchHit(id: '1', type: MediaType.movie, title: title, popularity: 0.9), 1)],
        cutOff: false, cfg: const RecognitionConfig(), spineText: title.toLowerCase());
    expect(s('X Men Erste Entscheidung'), MatchStatus.green);
    expect(s('Home Video'), MatchStatus.yellow);
  });
}
