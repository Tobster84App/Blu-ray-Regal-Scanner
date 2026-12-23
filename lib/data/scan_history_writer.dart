import 'scan_history_repository.dart';

/// Schreibt einen laufenden Scan in den Verlauf: genau ein Eintrag, auch wenn
/// mehrere Speichervorgänge kurz hintereinander kommen. Läuft weiter, wenn die
/// Scan-Ansicht schon verlassen wurde.
class ScanHistoryWriter {
  ScanHistoryWriter(this._repo, {int? recordId}) : _id = recordId;

  final ScanHistoryRepository _repo;
  int? _id;
  Future<void> _queue = Future.value();

  Future<void> save({
    required String photoPath,
    required int width,
    required int height,
    required bool usedAi,
    required String resultsJson,
  }) {
    final job = _queue.then((_) async {
      final id = _id;
      if (id == null) {
        _id = await _repo.create(
            photoPath: photoPath, width: width, height: height, usedAi: usedAi, resultsJson: resultsJson);
      } else {
        await _repo.updateResults(id, resultsJson, usedAi: usedAi);
      }
    });
    // Ein Fehler darf spätere Speichervorgänge nicht blockieren.
    _queue = job.catchError((Object _) {});
    return job;
  }

  /// Wartet auf laufende Speichervorgänge; true, wenn ein Eintrag existiert.
  Future<bool> get hasRecord async {
    await _queue;
    return _id != null;
  }
}
