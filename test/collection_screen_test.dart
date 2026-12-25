import 'dart:convert';
import 'dart:io';

import 'package:discscanner/data/collection_repository.dart';
import 'package:discscanner/data/database.dart';
import 'package:discscanner/data/poster_store.dart';
import 'package:discscanner/data/scan_history_repository.dart';
import 'package:discscanner/l10n/app_localizations.dart';
import 'package:discscanner/metadata/metadata_provider.dart';
import 'package:discscanner/recognition/format_detector.dart';
import 'package:discscanner/services/app_services.dart';
import 'package:discscanner/services/settings.dart';
import 'package:discscanner/ui/about_screen.dart';
import 'package:discscanner/ui/collection_screen.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeTmdb implements MetadataProvider {
  @override
  String get name => 'tmdb';
  @override
  bool get isConfigured => true;
  @override
  Future<List<SearchHit>> search(String query, {required String language}) async =>
      const [SearchHit(id: '7', type: MediaType.movie, title: 'Inception', year: 2010)];
  @override
  Future<MediaDetails> details(String id, MediaType type, {required String language}) async => MediaDetails(
      provider: 'tmdb', id: id, type: type, language: language, title: 'Inception',
      posterUrl: 'https://image.tmdb.org/t/p/w500/x.png');
}

final _png = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==');

void main() {
  Widget app(Widget home) => MaterialApp(
        locale: const Locale('de'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
        home: home,
      );

  testWidgets('Von Hand hinzufügen, Poster vom Gerät in Raster und Liste', (t) async {
    await t.runAsync(() async {
      final dir = Directory.systemTemp.createTempSync('coll');
      SharedPreferences.setMockInitialValues({'language': 'de', 'setupDone': true});
      FlutterSecureStorage.setMockInitialValues({});
      final db = AppDatabase(NativeDatabase.memory());
      var downloads = 0;
      AppServices.instance = AppServices(
        settings: await Settings.load(),
        repository: CollectionRepository(db),
        metadata: FakeTmdb(),
        history: ScanHistoryRepository(db),
        posters: PosterStore(dir, client: MockClient((_) async {
          downloads++;
          return http.Response.bytes(_png, 200);
        })),
      );
      Future<void> until(bool Function() done) async {
        for (var i = 0; i < 200 && !done(); i++) {
          await Future<void>.delayed(const Duration(milliseconds: 10));
          await t.pump(const Duration(milliseconds: 50));
        }
        expect(done(), isTrue);
      }

      bool fromDevice() => t.widgetList<Image>(find.byType(Image)).any((w) =>
          w.image is ResizeImage && (w.image as ResizeImage).imageProvider is FileImage);

      await t.pumpWidget(app(const CollectionScreen()));
      await until(() => find.textContaining('füge Titel von Hand hinzu').evaluate().isNotEmpty);
      await t.tap(find.text('Hinzufügen'));
      await until(() => find.text('Titel von Hand hinzufügen').hitTestable().evaluate().isNotEmpty);
      await t.tap(find.text('Titel von Hand hinzufügen'));
      await until(() => find.byType(TextField).evaluate().isNotEmpty);
      await t.enterText(find.byType(TextField), 'incep');
      await until(() => find.text('Inception (2010)').hitTestable().evaluate().isNotEmpty);
      await t.tap(find.text('Inception (2010)'));
      await until(() => find.byType(AlertDialog).evaluate().isNotEmpty && find.text('4K UHD').hitTestable().evaluate().isNotEmpty);
      await t.tap(find.text('4K UHD'));
      await t.pump();
      await t.tap(find.text('Übernehmen'));
      await until(() => find.text('Inception').evaluate().isNotEmpty && fromDevice());
      final item = (await db.select(db.mediaItems).get()).single;
      expect(item.formats, {DiscFormat.bluray, DiscFormat.uhd});

      await t.tap(find.byIcon(Icons.view_list));
      await until(() => find.byType(ListTile).evaluate().isNotEmpty && fromDevice());
      expect(downloads, 1);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      await db.close();
      dir.deleteSync(recursive: true);
    });
  });

  testWidgets('Info-Seite zeigt TMDB-Logo und Pflichtsatz', (t) async {
    await t.pumpWidget(app(const AboutScreen()));
    await t.pumpAndSettle();
    expect(find.bySemanticsLabel('TMDB'), findsOneWidget);
    expect(find.textContaining('not endorsed or certified by TMDB'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
