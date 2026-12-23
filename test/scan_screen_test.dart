// Spielt die Scan-Ansicht mit nachgebauter Erkennung durch.
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:discscanner/data/collection_repository.dart';
import 'package:discscanner/data/database.dart';
import 'package:discscanner/data/scan_history_repository.dart';
import 'package:discscanner/l10n/app_localizations.dart';
import 'package:discscanner/metadata/metadata_provider.dart';
import 'package:discscanner/recognition/ai_recognizer.dart';
import 'package:discscanner/recognition/models.dart';
import 'package:discscanner/recognition/ocr_service.dart';
import 'package:discscanner/services/app_services.dart';
import 'package:discscanner/services/settings.dart';
import 'package:discscanner/ui/scan_screen.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeOcr extends OcrService {
  FakeOcr(this.dir);
  final Directory dir;
  int reads = 0, rechecks = 0;
  Completer<void>? gate; // hält readLines an
  late final photo = File('${dir.path}/foto.jpg');
  late final helper = File('${dir.path}/gedreht.jpg');

  @override
  Future<PreparedImage> prepare(Uint8List bytes) async {
    photo.writeAsBytesSync([1]);
    helper.writeAsBytesSync([1]);
    return PreparedImage(1000, 800, photo.path, {ScanRotation.cw90: helper.path}, Uint8List(0));
  }

  @override
  Future<OcrResult> readLines(PreparedImage prepared, {void Function(String step)? onStep}) async {
    reads++;
    if (!helper.existsSync()) throw const FileSystemException('Hilfsbild fehlt');
    await gate?.future;
    return OcrResult(width: 1000, height: 800, imagePath: photo.path, lines: [
      OcrLine(text: 'JOKER', box: const Box(200, 100, 230, 700), rotation: ScanRotation.ccw90, confidence: 0.9),
    ]);
  }

  @override
  Future<OcrResult> recheck(OcrResult ocr, {void Function(String step)? onStep}) async {
    rechecks++;
    return ocr;
  }

  @override
  Future<void> dispose() async {}
}

class FakeAi extends AiRecognizer {
  FakeAi() : super(baseUrl: '', model: '', apiKey: '');
  bool fail = false, empty = false;

  @override
  Future<List<AiSpine>> recognize(Uint8List jpeg,
      {required double width, required double height, Duration Function(int attempt)? delay}) async {
    if (fail) throw AiException('KI 503: überlastet', statusCode: 503);
    if (empty) return const [];
    return const [
      AiSpine(title: 'Joker', box: Box(190, 50, 240, 750)),
      AiSpine(title: 'Dune', box: Box(300, 50, 350, 750)),
    ];
  }
}

class FakeTmdb implements MetadataProvider {
  Completer<void>? gate; // hält details an
  @override
  String get name => 'tmdb';
  @override
  bool get isConfigured => true;
  @override
  Future<List<SearchHit>> search(String query, {required String language}) async => [
        for (final t in ['Joker', 'Dune'])
          if (query.toLowerCase().contains(t.toLowerCase()))
            SearchHit(id: t, type: MediaType.movie, title: t, popularity: 50),
      ];
  @override
  Future<MediaDetails> details(String id, MediaType type, {required String language}) async {
    await gate?.future;
    return MediaDetails(provider: 'tmdb', id: id, type: type, language: language, title: id);
  }
}

void main() {
  late Directory dir;
  late AppDatabase db;
  late FakeOcr ocr;
  late FakeAi ai;
  late FakeTmdb tmdb;

  Future<void> start(WidgetTester t) async {
    dir = Directory.systemTemp.createTempSync('scan');
    ocr = FakeOcr(dir);
    ai = FakeAi();
    tmdb = FakeTmdb();
    SharedPreferences.setMockInitialValues({'aiEnabled': true, 'language': 'de'});
    FlutterSecureStorage.setMockInitialValues({'aiApiKey': 'x'});
    db = AppDatabase(NativeDatabase.memory());
    AppServices.instance = AppServices(
      settings: await Settings.load(),
      repository: CollectionRepository(db),
      metadata: tmdb,
      history: ScanHistoryRepository(db),
    );
  }

  Widget app(Widget home) => MaterialApp(
        locale: const Locale('de'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
        home: home,
      );
  Widget scan() => app(ScanScreen(imageBytes: Uint8List(0), ocr: ocr, ai: ai));

  /// Echte Zeit laufen lassen, bis [done] erfüllt ist.
  Future<void> until(WidgetTester t, FutureOr<bool> Function() done) async {
    for (var i = 0; i < 200; i++) {
      if (await done()) return;
      await Future<void>.delayed(const Duration(milliseconds: 10));
      await t.pump();
      t.takeException(); // das 1-Byte-Testfoto lässt sich nicht anzeigen
    }
    fail('Zeit abgelaufen');
  }

  Future<List<ScanRecord>> history() => db.select(db.scanRecords).get();
  bool shows(String text) => find.textContaining(text).evaluate().isNotEmpty;

  Future<void> end(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await until(t, () => !ocr.helper.existsSync());
    await db.close();
    dir.deleteSync(recursive: true);
  }

  testWidgets('KI überlastet: Geräte-Ergebnis bleibt, erneuter Versuch klappt', (t) async {
    await t.runAsync(() async {
      await start(t);
      ai.fail = true;
      await t.pumpWidget(scan());
      await until(t, () => shows('Erkennung auf dem Gerät · 1 sicher'));
      await t.tap(find.text('Erneut mit KI versuchen')); // immer noch überlastet
      await until(t, () => shows('KI-Erkennung fehlgeschlagen') && shows('Erkennung auf dem Gerät · 1 sicher'));
      ai.fail = false;
      await t.tap(find.text('Erneut mit KI versuchen'));
      await until(t, () => shows('KI-Erkennung · 2 sicher'));
      expect(shows('fehlgeschlagen'), isFalse);
      expect(ocr.reads, 1, reason: 'Geräte-Durchläufe werden wiederverwendet');
      await until(t, () async => (await history()).single.usedAi);
      await end(t);
    });
  });

  testWidgets('App sagt, warum die KI nicht dabei war', (t) async {
    await t.runAsync(() async {
      await start(t);
      ai.empty = true;
      await t.pumpWidget(scan());
      await until(t, () => shows('keine Hüllen erkannt') && shows('Erkennung auf dem Gerät · 1 sicher'));
      final s = AppServices.instance.settings;
      await s.setAiConfig(baseUrl: '', model: '', key: '');
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(scan());
      await until(t, () => shows('(KI-Schlüssel fehlt) · 1 sicher'));
      await s.setAiEnabled(false);
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(scan());
      await until(t, () => shows('(KI ist ausgeschaltet) · 1 sicher'));
      await end(t);
    });
  });

  testWidgets('Mit KI wird nicht nachgelesen', (t) async {
    await t.runAsync(() async {
      await start(t);
      await t.pumpWidget(scan());
      await until(t, () => shows('KI-Erkennung · 2 sicher'));
      expect(ocr.rechecks, 0);
      await end(t);
    });
  });

  testWidgets('Verlassen beim Verfeinern: ein Eintrag, Foto bleibt', (t) async {
    await t.runAsync(() async {
      await start(t);
      ocr.gate = Completer();
      await t.pumpWidget(scan());
      await until(t, () => shows('Rahmen werden verfeinert'));
      await t.pumpWidget(const SizedBox());
      ocr.gate!.complete();
      await until(t, () => !ocr.helper.existsSync());
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect((await history()).length, 1);
      expect(ocr.photo.existsSync(), isTrue);
      await end(t);
    });
  });

  testWidgets('Verlassen vor dem ersten Ergebnis: Foto und Hilfsbilder weg', (t) async {
    await t.runAsync(() async {
      await start(t);
      ai.fail = true;
      ocr.gate = Completer();
      await t.pumpWidget(scan());
      await until(t, () => ocr.reads == 1);
      await t.pumpWidget(const SizedBox());
      ocr.gate!.complete();
      await until(t, () => !ocr.photo.existsSync() && !ocr.helper.existsSync());
      expect(await history(), isEmpty);
      expect(t.takeException(), isNull);
      await end(t);
    });
  });

  testWidgets('Verlassen während „Alle grünen übernehmen“: alle kommen an', (t) async {
    await t.runAsync(() async {
      await start(t);
      await t.pumpWidget(scan());
      await until(t, () => shows('KI-Erkennung · 2 sicher'));
      tmdb.gate = Completer();
      await t.tap(find.textContaining('Alle grünen übernehmen'));
      await t.pump();
      await t.pumpWidget(const SizedBox());
      tmdb.gate!.complete();
      await until(t, () async => (await db.select(db.mediaItems).get()).length == 2);
      expect(t.takeException(), isNull);
      await end(t);
    });
  });
}
