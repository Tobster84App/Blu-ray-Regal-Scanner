import 'dart:io';

import 'package:drift/drift.dart';

import 'database.dart';

/// Scan-Verlauf speichern, anzeigen, löschen.
class ScanHistoryRepository {
  ScanHistoryRepository(this.db);
  final AppDatabase db;

  Stream<List<ScanRecord>> watchAll() => (db.select(db.scanRecords)
        ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
      .watch();

  Future<int> create({
    required String photoPath,
    required int width,
    required int height,
    required bool usedAi,
    required String resultsJson,
  }) =>
      db.into(db.scanRecords).insert(ScanRecordsCompanion.insert(
            createdAt: DateTime.now(),
            photoPath: photoPath,
            width: width,
            height: height,
            usedAi: Value(usedAi),
            resultsJson: Value(resultsJson),
          ));

  Future<void> updateResults(int id, String resultsJson, {bool? usedAi}) =>
      (db.update(db.scanRecords)..where((t) => t.id.equals(id))).write(ScanRecordsCompanion(
        resultsJson: Value(resultsJson),
        usedAi: usedAi == null ? const Value.absent() : Value(usedAi),
      ));

  /// Eintrag und Foto löschen.
  Future<void> delete(ScanRecord r) async {
    await (db.delete(db.scanRecords)..where((t) => t.id.equals(r.id))).go();
    final f = File(r.photoPath);
    if (await f.exists()) await f.delete();
  }
}
