import 'package:discscanner/data/database.dart';
import 'package:discscanner/data/scan_history_repository.dart';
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
}
