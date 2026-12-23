import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../data/collection_repository.dart';
import '../data/database.dart';
import '../data/poster_store.dart';
import '../data/scan_history_repository.dart';
import '../metadata/metadata_provider.dart';
import '../metadata/tmdb_provider.dart';
import 'settings.dart';

/// Einfache Sammelstelle für die Dienste der App.
class AppServices {
  AppServices({
    required this.settings,
    required this.repository,
    required this.metadata,
    required this.history,
    this.posters,
  });

  static late AppServices instance;

  final Settings settings;
  final CollectionRepository repository;
  final MetadataProvider metadata;
  final ScanHistoryRepository history;
  final PosterStore? posters;

  static Future<AppServices> create() async {
    final settings = await Settings.load();
    final db = AppDatabase();
    return AppServices(
      settings: settings,
      repository: CollectionRepository(db),
      metadata: TmdbProvider(apiKey: () => settings.tmdbApiKey),
      history: ScanHistoryRepository(db),
      posters: PosterStore(Directory(p.join((await getApplicationSupportDirectory()).path, 'posters'))),
    );
  }
}
