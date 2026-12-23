import 'package:discscanner/data/database.dart';
import 'package:discscanner/data/scan_history_repository.dart';
import 'package:discscanner/data/scan_history_writer.dart';
import 'package:discscanner/metadata/metadata_provider.dart';
import 'package:discscanner/recognition/format_detector.dart';
import 'package:discscanner/recognition/matcher.dart';
import 'package:discscanner/recognition/models.dart';
import 'package:discscanner/recognition/scan_record_codec.dart';
import 'package:discscanner/recognition/spine_matcher.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Ergebnisse speichern und unverändert wieder einlesen', () {
    final r = SpineResult(
      box: const Box(10, 20, 30, 400),
      polygon: const [Pt(10, 20), Pt(30, 20), Pt(30, 400), Pt(10, 400)],
      rawText: 'JOKER | 4K',
      cleanedText: 'joker',
      format: DiscFormat.uhd,
      status: MatchStatus.green,
      candidates: [const ScoredHit(SearchHit(id: '475557', type: MediaType.movie, title: 'Joker', year: 2019, popularity: 50), 1)],
      fromAi: true,
    )..accepted = true;
    final back = decodeResults(encodeResults([r])).single;
    expect(back.best!.title, 'Joker');
    expect(back.format, DiscFormat.uhd);
    expect(back.accepted, isTrue);
    expect(back.fromAi, isTrue);
    expect(back.polygon.length, 4);
    expect(summarize([back]).green, 1);
  });

  test('Verlauf: anlegen, aktualisieren, löschen', () async {
    final db = AppDatabase(NativeDatabase.memory());
    final h = ScanHistoryRepository(db);
    final id = await h.create(photoPath: '/nicht/vorhanden.jpg', width: 4, height: 3, usedAi: true, resultsJson: '[]');
    await h.updateResults(id, '[{"x":1}]');
    final all = await h.watchAll().first;
    expect(all.single.resultsJson, '[{"x":1}]');
    await h.delete(all.single);
    expect(await h.watchAll().first, isEmpty);
    await db.close();
  });

  SpineResult result(String id, {MatchStatus status = MatchStatus.green, bool manual = false}) => SpineResult(
        box: const Box(0, 0, 1, 1), rawText: '', cleanedText: 'x', format: null, status: status, manual: manual,
        candidates: [ScoredHit(SearchHit(id: id, type: MediaType.movie, title: 'T$id'), 1)]);

  test('Mehrere Speichervorgänge gleichzeitig ergeben genau einen Eintrag', () async {
    final db = AppDatabase(NativeDatabase.memory());
    final repo = ScanHistoryRepository(db);
    final w = ScanHistoryWriter(repo);
    expect(await w.hasRecord, isFalse);
    Future<void> save(String json, {bool ai = false}) =>
        w.save(photoPath: 'p', width: 1, height: 1, usedAi: ai, resultsJson: json);
    await Future.wait([save('[1]'), save('[2]'), save('[3]', ai: true)]);
    final all = await repo.watchAll().first;
    expect(all.single.resultsJson, '[3]');
    expect(all.single.usedAi, isTrue);
    expect(await w.hasRecord, isTrue);
    await db.close();
  });

  test('Gleicher Titel mehrfach auf dem Foto wird unsicher', () {
    final r = [result('1'), result('1', status: MatchStatus.grey), result('2'), result('3'), result('3')];
    markDuplicates(r);
    expect(r.map((x) => x.status), [MatchStatus.yellow, MatchStatus.grey, MatchStatus.green, MatchStatus.yellow, MatchStatus.yellow]);
    expect(decodeResults(encodeResults(r)).map((x) => x.duplicate), [true, true, false, true, true]);
  });

  test('Erneuter KI-Versuch behält Übernommenes und eigene Rahmen', () {
    final old = [result('1')..accepted = true, result('9', manual: true), result('5')];
    final fresh = carryOver(old, [result('1', status: MatchStatus.yellow), result('2')]);
    expect(fresh.map((x) => (x.best!.id, x.accepted)), [('1', true), ('2', false), ('9', false)]);
  });
}
