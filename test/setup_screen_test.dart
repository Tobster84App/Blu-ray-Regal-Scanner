import 'package:discscanner/data/collection_repository.dart';
import 'package:discscanner/data/database.dart';
import 'package:discscanner/data/scan_history_repository.dart';
import 'package:discscanner/l10n/app_localizations.dart';
import 'package:discscanner/metadata/metadata_provider.dart';
import 'package:discscanner/metadata/tmdb_provider.dart';
import 'package:discscanner/recognition/ai_recognizer.dart';
import 'package:discscanner/services/app_services.dart';
import 'package:discscanner/services/openrouter_login.dart';
import 'package:discscanner/services/settings.dart';
import 'package:discscanner/ui/collection_screen.dart';
import 'package:discscanner/ui/setup_screen.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late Settings st;
  late AppDatabase db;

  Future<void> init(Map<String, Object> prefs, Map<String, String> keys) async {
    SharedPreferences.setMockInitialValues({'language': 'de', ...prefs});
    FlutterSecureStorage.setMockInitialValues(keys);
    st = await Settings.load();
    db = AppDatabase(NativeDatabase.memory());
    AppServices.instance = AppServices(settings: st, repository: CollectionRepository(db),
        metadata: TmdbProvider(apiKey: () => st.tmdbApiKey), history: ScanHistoryRepository(db));
  }

  Widget app(Widget home, {double scale = 1}) => MaterialApp(
        locale: const Locale('de'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
        builder: (c, child) => MediaQuery(
            data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)), child: child!),
        home: home,
      );

  Future<void> tap(WidgetTester t, String text) async {
    await t.scrollUntilVisible(find.text(text), 100, scrollable: find.byType(Scrollable).first);
    await t.tap(find.text(text));
    await t.pumpAndSettle();
  }

  Finder field(String label) => find.widgetWithText(TextField, label);

  testWidgets('TMDB prüfen, dann Gemini mit Einwilligung', (t) async {
    t.view.physicalSize = const Size(1080, 2200);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await init({}, {});
    final ai = <String>[];
    await t.pumpWidget(app(SetupScreen(
      testTmdb: (k) async => k == 'gut' ? null : throw MetadataException('x', statusCode: 401),
      testAi: (u, m, k) async => ai.add('$u $m $k'),
    ), scale: 1.5));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(field('Eigener TMDB-Schlüssel'), 100, scrollable: find.byType(Scrollable).first);
    await t.enterText(field('Eigener TMDB-Schlüssel'), 'falsch');
    await t.pump();
    await tap(t, 'Prüfen und weiter');
    expect(find.textContaining('abgelehnt'), findsOneWidget);
    expect(st.tmdbKeyOverride, isEmpty);
    await t.enterText(field('Eigener TMDB-Schlüssel'), 'gut');
    await t.pump();
    await tap(t, 'Prüfen und weiter');
    expect(st.tmdbKeyOverride, 'gut');
    expect(find.text('Schritt 2 von 2'), findsOneWidget);

    await t.scrollUntilVisible(field('KI-Schlüssel'), 100, scrollable: find.byType(Scrollable).first);
    await t.enterText(field('KI-Schlüssel'), 'g');
    await t.pump();
    await tap(t, 'Prüfen und KI einschalten');
    expect(find.text('Fotos an Google senden?'), findsOneWidget);
    await t.tap(find.text('Abbrechen'));
    await t.pumpAndSettle();
    expect(ai, isEmpty);
    expect(st.aiActive, isFalse);
    await tap(t, 'Prüfen und KI einschalten');
    await t.tap(find.text('Einverstanden'));
    await t.pumpAndSettle();
    expect(ai.single, contains('gemini'));
    expect(st.aiActive, isTrue);
    expect(t.takeException(), isNull);
    await db.close();
  });

  testWidgets('Anderer Anbieter: Schlüssel geleert, Empfänger wird genannt', (t) async {
    t.view.physicalSize = const Size(1200, 4000);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await init({}, {'aiApiKey': 'google'});
    String? used;
    await t.pumpWidget(app(SetupScreen(testAi: (u, m, k) async => used = '$u|$m|$k')));
    await t.pumpAndSettle();
    await tap(t, 'Später einrichten');
    await tap(t, 'Anderer Anbieter');
    await t.scrollUntilVisible(field('KI-Schlüssel'), 100, scrollable: find.byType(Scrollable).first);
    expect(t.widget<TextField>(field('KI-Schlüssel')).controller!.text, isEmpty);
    await t.enterText(field('KI-Schlüssel'), 'k');
    await t.pump();
    await tap(t, 'Prüfen und KI einschalten');
    expect(find.textContaining('beginnt mit https'), findsOneWidget);
    await t.enterText(field('Adresse der Schnittstelle'), 'https://ki.example/v1');
    await t.enterText(field('Modell'), 'm');
    await tap(t, 'Prüfen und KI einschalten');
    expect(find.text('Fotos an ki.example senden?'), findsOneWidget);
    await t.tap(find.text('Einverstanden'));
    await t.pumpAndSettle();
    expect(used, 'https://ki.example/v1|m|k');
    expect(st.aiBaseUrl, 'https://ki.example/v1');
    await db.close();
  });

  testWidgets('OpenRouter: Einwilligung, Anmeldung mit Code, KI ist an', (t) async {
    t.view.physicalSize = const Size(1200, 4000);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await init({}, {});
    final opened = <Uri>[];
    var status = 400;
    await t.pumpWidget(app(SetupScreen(
      login: OpenRouterLogin(appName: 'x', client: MockClient((_) async => http.Response('{"key":"sk-or-1"}', status))),
      openUrl: (u) async => opened.add(u),
    )));
    await t.pumpAndSettle();
    await tap(t, 'Später einrichten');
    await tap(t, 'OpenRouter');
    Future<void> withCode() async {
      await tap(t, 'Klappt nicht? Mit Code anmelden');
      expect(find.textContaining('zum Training verwenden'), findsOneWidget);
      await t.tap(find.text('Einverstanden'));
      await t.pumpAndSettle();
      await t.enterText(field('Code von OpenRouter'), 'abc');
      await t.pump();
      await tap(t, 'Code verwenden');
    }

    await withCode();
    expect(find.textContaining('nicht geklappt'), findsOneWidget);
    expect(st.aiActive, isFalse);
    status = 200;
    await withCode();
    expect(opened.length, 2);
    expect((st.aiActive, st.aiKey, st.aiModel), (true, 'sk-or-1', AiRecognizer.openRouterModel));
    expect(st.aiBaseUrl, AiRecognizer.openRouterBaseUrl);
    expect(t.takeException(), isNull);
    await db.close();
  });

  testWidgets('Erster Start zeigt die Einrichtung genau einmal', (t) async {
    await init({}, {});
    await t.pumpWidget(app(const CollectionScreen()));
    await t.pumpAndSettle();
    expect(find.text('Filmdaten verbinden'), findsOneWidget);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.text('Filmdaten verbinden'), findsNothing);
    expect(st.needsSetup, isFalse);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1));
    await db.close();
  });

  test('Wer beide Schlüssel hat, wird nicht gefragt', () async {
    await init({}, {'tmdbApiKey': 'a', 'aiApiKey': 'b'});
    expect(st.needsSetup, isFalse);
    await db.close();
  });
}
