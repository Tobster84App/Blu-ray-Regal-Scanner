import 'dart:convert';

import 'package:drift/drift.dart';

import 'collection_repository.dart';
import 'database.dart';

/// Kennung und Version des Backup-Formats.
const backupApp = 'DiscScanner';
const backupFormatVersion = 1;

enum BackupError { notABackup, newerFormat, unreadable }

class BackupException implements Exception {
  BackupException(this.error);
  final BackupError error;
  @override
  String toString() => 'BackupException(${error.name})';
}

/// Eingelesenes Backup; [skipped] = Einträge, die nicht lesbar waren.
class BackupContent {
  const BackupContent(this.items, this.skipped);
  final List<MediaItem> items;
  final int skipped;
}

enum RestoreMode {
  /// Vorhandene Einträge bleiben, fehlende kommen dazu, eigene Angaben aus
  /// dem Backup werden übernommen.
  merge,

  /// Sammlung wird vorher geleert.
  replace,
}

class RestoreResult {
  const RestoreResult(this.created, this.updated);
  final int created;
  final int updated;
}

/// Sammlung als JSON-Backup (alle Filmdaten und eigenen Angaben, ohne Fotos).
String buildBackupJson(List<MediaItem> items, {DateTime? now}) {
  return const JsonEncoder.withIndent(' ').convert({
    'app': backupApp,
    'format': backupFormatVersion,
    'exportedAt': (now ?? DateTime.now()).toUtc().toIso8601String(),
    'count': items.length,
    'items': [
      for (final i in items) Map.of(i.toJson())..remove('id')..remove('scanPhotoPath'),
    ],
  });
}

/// Liest ein Backup ein und prüft das Format.
BackupContent parseBackupJson(String text) {
  Object? decoded;
  try {
    decoded = jsonDecode(text);
  } on FormatException {
    throw BackupException(BackupError.notABackup);
  }
  if (decoded is! Map || decoded['app'] != backupApp || decoded['items'] is! List) {
    throw BackupException(BackupError.notABackup);
  }
  final format = decoded['format'];
  if (format is! int || format > backupFormatVersion) {
    throw BackupException(BackupError.newerFormat);
  }
  final out = <MediaItem>[];
  var skipped = 0;
  for (final raw in decoded['items'] as List) {
    try {
      out.add(MediaItem.fromJson(Map<String, dynamic>.from(raw as Map)
        ..['id'] = 0
        ..['scanPhotoPath'] = null));
    } on Object {
      skipped++;
    }
  }
  // Ohne einen einzigen lesbaren Titel würde „Ersetzen“ nur löschen.
  if (out.isEmpty) throw BackupException(BackupError.unreadable);
  return BackupContent(out, skipped);
}

/// Spielt ein Backup ein.
Future<RestoreResult> restoreBackup(
  AppDatabase db,
  CollectionRepository repo,
  List<MediaItem> items, {
  required RestoreMode mode,
}) async {
  var created = 0, updated = 0;
  await db.transaction(() async {
    if (mode == RestoreMode.replace) {
      await db.delete(db.mediaItems).go();
    }
    for (final b in items) {
      final existing = await repo.find(b.provider, b.externalId, b.type);
      if (existing == null) {
        await db.into(db.mediaItems).insert(
              b.toCompanion(true).copyWith(id: const Value.absent(), scanPhotoPath: const Value(null)),
            );
        created++;
      } else {
        // Eigene Angaben zusammenführen; Filmdaten des Geräts bleiben.
        await (db.update(db.mediaItems)..where((t) => t.id.equals(existing.id))).write(
          MediaItemsCompanion(
            hasDvd: Value(existing.hasDvd || b.hasDvd),
            hasBluray: Value(existing.hasBluray || b.hasBluray),
            hasUhd: Value(existing.hasUhd || b.hasUhd),
            isSteelbook: Value(existing.isSteelbook || b.isSteelbook),
            isMediabook: Value(existing.isMediabook || b.isMediabook),
            isBoxset: Value(existing.isBoxset || b.isBoxset),
            watched: Value(existing.watched || b.watched),
            userRating: Value(b.userRating ?? existing.userRating),
            location: Value(b.location ?? existing.location),
            notes: Value(b.notes ?? existing.notes),
            addedAt: Value(existing.addedAt.isBefore(b.addedAt) ? existing.addedAt : b.addedAt),
          ),
        );
        updated++;
      }
    }
  });
  return RestoreResult(created, updated);
}

/// CSV für Excel/Google Tabellen: Semikolon getrennt, UTF-8 mit BOM, damit
/// Umlaute im deutschen Excel richtig erscheinen.
String buildCsv(List<MediaItem> items, {required bool german}) {
  final header = german
      ? ['Titel', 'Originaltitel', 'Jahr', 'Art', 'DVD', 'Blu-ray', 'UHD', 'Steelbook', 'Mediabook',
          'Boxset', 'Gesehen', 'Eigene Bewertung', 'Standort', 'Notizen', 'Genres', 'Regie', 'Laufzeit (Min.)',
          'Freigabe', 'TMDB-Bewertung', 'Hinzugefügt', 'TMDB-ID']
      : ['Title', 'Original title', 'Year', 'Type', 'DVD', 'Blu-ray', 'UHD', 'Steelbook', 'Mediabook',
          'Box set', 'Watched', 'My rating', 'Location', 'Notes', 'Genres', 'Director', 'Runtime (min)',
          'Rating', 'TMDB rating', 'Added', 'TMDB ID'];
  String yes(bool v) => v ? (german ? 'ja' : 'yes') : '';
  String cell(Object? v) {
    final s = v == null ? '' : '$v';
    if (s.contains(RegExp('[;"\\n\\r]'))) return '"${s.replaceAll('"', '""')}"';
    return s;
  }

  final rows = <List<Object?>>[header];
  final sorted = [...items]..sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
  for (final i in sorted) {
    final d = i.addedAt.toLocal();
    rows.add([
      i.title,
      i.originalTitle,
      i.year,
      i.mediaType == 'tv' ? (german ? 'Serie' : 'TV show') : (german ? 'Film' : 'Movie'),
      yes(i.hasDvd),
      yes(i.hasBluray),
      yes(i.hasUhd),
      yes(i.isSteelbook),
      yes(i.isMediabook),
      yes(i.isBoxset),
      yes(i.watched),
      i.userRating,
      i.location,
      i.notes,
      i.genres.join(', '),
      i.directors.join(', '),
      i.runtimeMinutes,
      i.certification,
      i.voteAverage?.toStringAsFixed(1).replaceAll('.', german ? ',' : '.'),
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}',
      '${i.mediaType}/${i.externalId}',
    ]);
  }
  return '﻿${rows.map((r) => r.map(cell).join(';')).join('\r\n')}\r\n';
}
