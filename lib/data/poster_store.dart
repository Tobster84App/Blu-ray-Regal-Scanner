import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

import '../config/app_config.dart';

/// Speichert Poster der Sammlung auf dem Gerät, damit sie auch offline da
/// sind und nicht jedes Mal neu geladen werden. TMDB erlaubt höchstens
/// 6 Monate Zwischenspeicherung – ältere Bilder werden neu geholt.
class PosterStore {
  PosterStore(this.dir, {http.Client? client}) : _client = client ?? http.Client();

  final Directory dir;
  final http.Client _client;
  final Map<String, Future<File?>> _running = {};
  bool _prefetching = false;

  File _fileFor(String url) => File(p.join(dir.path, base64Url.encode(utf8.encode(Uri.parse(url).path)).replaceAll('=', '')));

  /// Bild vom Gerät, sonst aus dem Netz. null, wenn beides nicht geht.
  Future<File?> get(String url) {
    final running = _running[url];
    if (running != null) return running;
    final job = _load(url);
    _running[url] = job;
    return job.whenComplete(() => _running.remove(url));
  }

  Future<File?> _load(String url) async {
    final file = _fileFor(url);
    final exists = await file.exists();
    if (exists && DateTime.now().difference(await file.lastModified()) < metadataMaxAge) return file;
    try {
      final res = await _client.get(Uri.parse(url)).timeout(const Duration(seconds: 20));
      if (res.statusCode != 200 || res.bodyBytes.isEmpty) return exists ? file : null;
      await dir.create(recursive: true);
      // Erst vollständig schreiben, dann umbenennen: nie halbe Bilder.
      final part = File('${file.path}.part');
      await part.writeAsBytes(res.bodyBytes, flush: true);
      return await part.rename(file.path);
    } on Exception {
      return exists ? file : null; // offline: altes Bild ist besser als keins
    }
  }

  /// Lädt fehlende Poster nacheinander im Hintergrund und löscht Bilder, die
  /// zu keinem Film mehr gehören.
  Future<void> sync(Iterable<String> urls) async {
    if (_prefetching) return;
    _prefetching = true;
    try {
      final wanted = {for (final u in urls) _fileFor(u).path};
      if (await dir.exists()) {
        await for (final f in dir.list()) {
          if (f is File && !wanted.contains(f.path) && !f.path.endsWith('.part')) await f.delete();
        }
      }
      for (final u in urls) {
        await get(u);
      }
    } on FileSystemException {
      // Nächster Versuch beim nächsten Start.
    } finally {
      _prefetching = false;
    }
  }
}
