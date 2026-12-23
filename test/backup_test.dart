import 'package:discscanner/data/backup_service.dart';
import 'package:discscanner/data/collection_repository.dart';
import 'package:discscanner/data/database.dart';
import 'package:discscanner/metadata/metadata_provider.dart';
import 'package:discscanner/recognition/format_detector.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

MediaDetails details(String id, String title) => MediaDetails(
      provider: 'tmdb', id: id, type: MediaType.movie, language: 'de-DE', title: title,
      genres: const ['Action', 'Drama'], directors: const ['Regisseur; mit "Anführung"'],
    );

void main() {
  late AppDatabase db;
  late CollectionRepository repo;
  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = CollectionRepository(db);
  });
  tearDown(() => db.close());

  Future<void> seed() async {
    final (_, id) = await repo.addOrMerge(details('1', 'Joker'), formats: {DiscFormat.uhd}, scanPhotoPath: '/foto.jpg');
    await repo.updateFields(id, const MediaItemsCompanion(
        watched: Value(true), userRating: Value(9), location: Value('Regal 2'), notes: Value('Steelbook; "selten"')));
    await repo.addOrMerge(details('2', 'Dune'), formats: {DiscFormat.bluray});
  }

  test('Backup -> Einlesen -> Ersetzen ergibt dieselbe Sammlung', () async {
    await seed();
    final json = buildBackupJson(await repo.all());
    expect(json, isNot(contains('/foto.jpg')));
    final parsed = parseBackupJson(json).items;
    expect(parsed.length, 2);
    final r = await restoreBackup(db, repo, parsed, mode: RestoreMode.replace);
    expect(r.created, 2);
    final all = await repo.all();
    final joker = all.firstWhere((i) => i.title == 'Joker');
    expect(joker.hasUhd, isTrue);
    expect(joker.watched, isTrue);
    expect(joker.userRating, 9);
    expect(joker.notes, 'Steelbook; "selten"');
    expect(joker.genres, ['Action', 'Drama']);
    expect(joker.scanPhotoPath, isNull);
  });

  test('Zusammenführen: nichts doppelt, Formate und eigene Angaben ergänzt', () async {
    await seed();
    final backup = parseBackupJson(buildBackupJson(await repo.all())).items;
    // Gerät hat inzwischen eine Blu-ray von Joker ergänzt, aber keine Notiz.
    final joker = (await repo.all()).firstWhere((i) => i.title == 'Joker');
    await repo.updateFields(joker.id, const MediaItemsCompanion(hasBluray: Value(true), notes: Value(null)));
    await repo.addOrMerge(details('3', 'Venom'), formats: {DiscFormat.dvd});
    final r = await restoreBackup(db, repo, backup, mode: RestoreMode.merge);
    expect(r.created, 0);
    expect(r.updated, 2);
    final all = await repo.all();
    expect(all.length, 3);
    final j = all.firstWhere((i) => i.title == 'Joker');
    expect(j.formats, {DiscFormat.uhd, DiscFormat.bluray});
    expect(j.notes, 'Steelbook; "selten"');
  });

  test('Fremde oder neuere Dateien werden abgelehnt', () {
    expect(() => parseBackupJson('kein json'), throwsA(isA<BackupException>()));
    expect(() => parseBackupJson('{"app":"Anders","items":[]}'), throwsA(isA<BackupException>()));
    expect(() => parseBackupJson('{"app":"DiscScanner","format":99,"items":[]}'), throwsA(isA<BackupException>()));
  });

  test('Unlesbares Backup wird abgelehnt statt die Sammlung zu leeren', () async {
    expect(() => parseBackupJson('{"app":"DiscScanner","format":1,"items":[{"title":"kaputt"}]}'),
        throwsA(isA<BackupException>().having((e) => e.error, 'error', BackupError.unreadable)));
    expect(() => parseBackupJson('{"app":"DiscScanner","format":1,"items":[]}'), throwsA(isA<BackupException>()));
    await seed();
    final json = buildBackupJson(await repo.all()).replaceFirst('"title": "Joker"', '"title": 5');
    final c = parseBackupJson(json);
    expect((c.items.length, c.skipped), (1, 1));
  });

  test('CSV: Semikolon, Anführungszeichen, BOM, Kopfzeile', () async {
    await seed();
    final csv = buildCsv(await repo.all(), german: true);
    expect(csv.startsWith('﻿Titel;Originaltitel;Jahr'), isTrue);
    final lines = csv.trim().split('\r\n');
    expect(lines.length, 3);
    expect(lines[1], startsWith('Dune;'));
    expect(lines[2], contains('"Steelbook; ""selten"""'));
    expect(lines[2], contains('"Regisseur; mit ""Anführung"""'));
    expect(lines[2], contains(';ja;'));
  });
}
