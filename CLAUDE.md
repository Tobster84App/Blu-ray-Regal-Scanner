# Blu-ray-Regal-Scanner – Projektüberblick

Stand: 20.11.2026. Kurz halten, bei wichtigen Änderungen aktualisieren.

## Ziel
Flutter-App (Android zuerst, iOS später): Regalfoto mit Hüllenrücken → Titel erkennen → farbige Rahmen auf dem Foto → bestätigte Titel in lokale Filmdatenbank (Liste + Detailseite mit TMDB-Daten). Kostenlos, keine Werbung, kein eigenes Tracking, keine Konten, Daten nur auf dem Gerät. Version 1 nicht-kommerziell.

## Nutzer
Tobias Kern – programmiert nicht selbst, Windows-PC + Android-Handy, kein Mac. Erklärungen auf Deutsch, Schritt für Schritt. Rückfragen nummeriert (F1, F2 …). Bei Architekturentscheidungen erst fragen.

## Festgelegt
- Package-/Bundle-ID `de.planmycinema.discscanner` (Domain plan-my-cinema.de gehört Tobias) – nicht mehr ändern.
- App-Name nur in `lib/config/app_config.dart` (`APP_NAME`); Android liest ihn per Gradle-Regex, iOS-Anzeigename steht noch zusätzlich in `ios/Runner/Info.plist` (Phase 3 lösen).
- Flutter 3.50.1 stable. **Material kommt aus `package:material_ui`** (nicht mehr `flutter/material.dart`), Lokalisierungs-Delegates aus `GlobalMaterialLocalizations.delegates` von material_ui.
- Auslieferung: Artefakt `apk` = Testversion MIT TMDB-Schlüssel (nur angemeldet); bei jedem Push zusätzlich öffentliches GitHub-Release OHNE Schlüssel, fester Link `releases/latest/download/<APP_NAME>.apk`, 5 neueste Releases bleiben.
- Signatur: eigener Release-Schlüssel (Alias `discscanner`, PKCS12, erzeugt 12.12.2026). Sicherung NUR in Tobias' Drive „Scanner/DiscScanner-Signaturschluessel (PRIVAT).txt“ (Base64 + Passwort); Tobias legt daraus die 4 Secrets `ANDROID_KEYSTORE_BASE64/…_PASSWORD/ANDROID_KEY_ALIAS/ANDROID_KEY_PASSWORD` an (Claude darf Actions-Secrets nicht setzen). versionCode = GitHub-Laufnummer (`--build-number`).
- Arbeitszweig `dev`; Tobias übernimmt nach `main`. Workflow `.github/workflows/android.yml` läuft auf main und dev.
- TMDB-Schlüssel: Secret `TMDB_API_KEY` (dart-define) ODER in der App (flutter_secure_storage) – In-App hat Vorrang. Repo ist öffentlich.
- Datenbank drift (SQLite), generierte Dateien (`*.g.dart`, `lib/l10n/app_localizations*.dart`) sind eingecheckt.
- Cloud-Umgebung „Tobias Apps (Scanner + Throne)“: TMDB (Schlüssel per Proxy für api.themoviedb.org hinterlegt), developers.google.com, storage.googleapis.com erlaubt; Setup-Skript installiert Flutter. dl.google.com gesperrt → APK-Build und Emulator nur in GitHub Actions. Live-Test der Treffersuche: `TMDB_API_KEY=eyJproxy dart run tool/live_match.dart` (Proxy ersetzt den Platzhalter).

- Release-APK ohne R8/Minify (`isMinifyEnabled = false`): mit R8 stürzte ML Kit ab (NPE, 21.11.2026). Nicht wieder einschalten ohne Test auf Gerät.
- ML Kit sendet Nutzungs-/Diagnosedaten an Google (Gerät, App-Version, Installations-ID; keine Fotos/Texte), nicht abschaltbar. Entscheidung 22.11.2026: offenlegen → `lib/ui/privacy_screen.dart`. Nicht mit „kein Tracking“ werben.
- Impressum in der App (`lib/ui/imprint_screen.dart`, Angaben in `lib/config/legal_info.dart`): KernDigit-Logo (Konzept 4, aus Drive „KernDigit/Logos“, freigestellt als `assets/kerndigit_logo*.png`) **nur im Impressum**. Anbieter seit 23.12.2026 wie auf rate-my-throne.com: „KernDigit / Inhaber: Tobias Kern“ (Gewerbe seit 24.11.2026, F36); Name und Logo sonst nirgends in der App.

## Erkennung (lib/recognition)
ML Kit Latin: DREI Durchläufe (Original, ±90° gedreht – finden zusätzliche Zeilen, `readLines`), dann `recheck`: Zeilen mit Sicherheit < 0,5 (max. 40) einzeln ausschneiden und umgekehrt nachlesen. `recheck` ist der langsamste Teil (Emulator 23 → 141 s) und läuft nur ohne KI – Titel von unten nach oben liest ML Kit sonst „auf dem Kopf“ (`ocr_service.dart`) → Sperrliste auch fuzzy („UTRAHD“, „Blusay“, Bestellnummern) → Duplikate raus (gleiche Achse + Überlappung), senkrechte Zeilen nach x auf Bildmitte entlang ihrer Neigung gruppieren – Eckpunkte von ML Kit, Hüllen stehen oft schräg (`spine_grouper.dart`, Faktor `spineGapFactor` 0,55 × Summe der Schrifthöhen; Regressionstest mit echten Rohdaten `test/real_ocr_test.dart`), Rahmen als schräges Viereck → Sperrliste (`blocklist.dart`; Studios nur, wenn ganze Zeile Studio) → Format (`format_detector.dart`) → TMDB `/search/multi` mit Varianten (`query_builder.dart`; TMDB verlangt alle Wörter → bei < gelb Ersatzsuchen: Wörter weglassen, lange Wörter auf 5 Zeichen kürzen) → Bewertung `titleCoverage * (0.75 + 0.25 * spineCoverage)` gegen den ganzen Hüllentext (`matcher.dart`). Grün ≥ 0,85 und Abstand ≥ 0,05 zum Zweitbesten (bei Gleichstand grün nur, wenn ≥ 3× so populär wie alle gleich guten; Filme ×1 vor Serien ×0,97, umgekehrt bei Serien-Hinweis wie „Staffel“/„Disc Set“); Grün zusätzlich nur, wenn der Titel ≥ 45 % der Buchstaben auf der Hülle erklärt und TMDB-Beliebtheit ≥ 1,5 (gegen Zufallstreffer; Kehrseite: „John Wick“ + „Keanu Reeves“ wird gelb). Andere Lesungen derselben Zeile aus den 3 Durchläufen bleiben als `alternatives` erhalten und werden zeilenweise gesucht und bewertet. gelb ≥ 0,5; grau = am Rand angeschnitten.
Offline-Schleife ohne Emulator: `TMDB_API_KEY=eyJproxy dart run tool/replay.dart test/fixtures/ocr_lines_run15.json` (echte Rohdaten + echtes TMDB). Stand 23.12.: 36 grün, 51 gelb, 39 rot, 20 grau über 8 Fotos.
Messung: `integration_test/ocr_eval_test.dart` im Emulator (CI-Job ocr-eval, Profile-Modus) über alle `test/fixtures/*.jpg` (8 Regalfotos von Tobias, 04+05 stark verwackelt; Download zur Laufzeit von raw.githubusercontent), Erwartung bisher nur für shelf_01 in `test/fixtures/shelf_01_expected.dart`; Bericht + Rohzeilen (`ocr_lines.json`) als Artefakt – Rohzeilen zum Nachjustieren in Unit-Tests verwenden.

## Gemini-Messung (23.11.2026)
`tool/gemini_eval.dart` (OpenAI-kompatible Schnittstelle `/v1beta/openai/chat/completions`, Schlüssel per Proxy als Bearer – der native Endpunkt verlangt `x-goog-api-key`, das kann das Credential-Formular nicht). `gemini-3.5-flash-lite`: 133/155 richtig (86 %, jeder Soll-Titel zählt einmal; John Wick: Kapitel 2 liest Gemini nur als „John Wick“; Soll-Listen in `test/fixtures/expected.json` sind Claudes Entwurf und teils falsch → real höher), ~4 s und ~1.250/700 Tokens pro Foto, 10 falsch grün. ML Kit im Vergleich: ~31 richtige Grüne. Boxen (`box_2d`, 0–1000) kommen, sind aber ungenau (teils halbe Hülle versetzt, manchmal verschachtelt `[[…]]`). Bedingungen: EU erlaubt, im EWR keine Trainingsnutzung auch im Gratis-Tarif; Weitergabe an andere EU-Nutzer nur mit Paid Services.

## KI-Modus (eingebaut 23.11.2026)
`lib/recognition/ai_recognizer.dart`: OpenAI-kompatible Schnittstelle, Adresse/Modell/Schlüssel in den Einstellungen (Standard Gemini `gemini-3.5-flash-lite`, Schlüssel jeder Nutzer selbst, Link aistudio.google.com/apikey; einmalige Einwilligung beim Einschalten). Antwortformat per `json_schema` erzwungen + Notfall-Parser. Ablauf im Scan: Foto vorbereiten → KI und ML Kit parallel → KI-Titel sofort bei TMDB suchen und mit ungefähren KI-Rahmen zeigen → nach ML Kit Rahmen per `snapToOcrSpines` einrasten – seit 23.12. nach Text UND Lage mit fester Reihenfolge (`snapToOcrSpines`; nur nach Lage saßen auf den 8 Testfotos 49 von 96 Rahmen auf der falschen Hülle), übrige KI-Rahmen an den Nachbarn gekürzt (`trimUnsnapped`); Dauertest `test/snap_test.dart` mit echten KI-Rahmen `test/fixtures/ai_boxes.json`. Gerätetest 10.12.2026 shelf_01: KI 18 sicher/1 unsicher/0 rot vs. Gerät 10/6/4. KI-Fehler → Hinweis mit „Erneut mit KI versuchen“ + ML-Kit-Ergebnis; bei 503/429/500 zwei Wiederholungen (2 s, 5 s), dann Ersatzmodell `gemini-3.6-flash` (nur Standard-Anbieter; unvermessen). Gemini meldet zeitweise 503 „high demand“ (10.12.2026 gesehen). Treffersuche: Teilnummer auf der Hülle muss im Titel stehen (sonst ×0,8); Haupttitel vor „ – “/„: “ zählt mit ×0,9.

## Scan-Verlauf (10.12.2026)
Jeder Scan wird gespeichert (Tabelle `ScanRecords`, DB-Schema v2 mit Migration): Foto in App-Dokumenten, Maße, KI ja/nein, Ergebnisse als JSON (`scan_record_codec.dart`). Menü „Scan-Verlauf“ (`history_screen.dart`) öffnet `ScanScreen.fromHistory` ohne neue Erkennung; Übernehmen dort aktualisiert den Eintrag. Löschen entfernt Eintrag + Foto. Zusätzlich werden NUR Kamerafotos per Paket `gal` 3.0.1 ins Galerie-Album „DiscScanner“ gespeichert (Schalter in Einstellungen, Standard an; F33a/F34).

## Robustheit (23.12.2026)
Scan-Ablauf in `scan_screen.dart` mit Widget-Tests (`test/scan_screen_test.dart`, Erkennung per `ocr`/`ai` ersetzbar): ML-Kit-Ergebnis wird für „Erneut mit KI versuchen“ wiederverwendet; Hilfsbilder erst in `_cleanUp` nach dem Verlassen löschen; Verlauf über `ScanHistoryWriter` (genau ein Eintrag); „Alle grünen“ läuft nach dem Verlassen weiter. Gleicher Titel mehrfach auf einem Foto → gelb mit Hinweis (`markDuplicates`). Android-Autosicherung aus (`allowBackup=false`), Daten nur per Backup. Backup ohne lesbare Titel wird abgelehnt.

## Poster & Hinzufügen von Hand (23.12.2026)
`lib/data/poster_store.dart`: Poster der Sammlung liegen auf dem Gerät (App-Support/`posters`, nach 180 Tagen neu, Abgleich beim Start lädt fehlende und löscht verwaiste); `Poster(keep: true)` nur für Filme der Sammlung, alles wird in Anzeigegröße dekodiert. Knopf „Hinzufügen“ → Kamera, Galerie oder „Titel von Hand hinzufügen“ (`add_manually.dart`). TMDB-Logo (offiziell, „blue_short“) als PNG auf der Info-Seite.

## Einrichtung (25.12.2026)
`lib/ui/setup_screen.dart`: zwei Schritte (TMDB, dann KI) mit Anleitung, Links und Schlüsselprüfung. Kommt beim ersten Start, wenn ein Schlüssel fehlt (`needsSetup`), sonst über Einstellungen. Gespeichert wird erst nach erfolgreicher Prüfung. KI: Gemini (gemessen), OpenRouter per Anmeldung (`services/openrouter_login.dart`: PKCE, Rückleitung auf localhost-Port, Ersatzweg mit Code; Modell `google/gemma-4-31b-it:free`, Ersatz `openrouter/free`; ungemessen, F38) oder anderer OpenAI-kompatibler Anbieter (ungetestet); die Einwilligung nennt den Empfänger (`askAiConsent`).

## Export & Backup (14.12.2026)
`lib/data/backup_service.dart` + Einstellungen „Daten sichern“: CSV (Semikolon, UTF-8-BOM, Sprache der App), JSON-Backup (`app: DiscScanner`, `format: 1`, MediaItem.toJson ohne id/scanPhotoPath, keine Fotos), Wiederherstellen per `file_picker` 13.4.0 (bewusst nicht die 1 Tag alte 13.6.3) mit Zusammenführen (Formate/Flags ODER, Bewertung/Standort/Notizen aus Backup, Filmdaten des Geräts bleiben) oder Ersetzen (mit zweiter Rückfrage). Teilen per `share_plus` 13.3.1.

## Phasen
1 MVP (fertig, auf Gerät getestet) · 2 Export/Backup (gebaut 14.12.), KI-Modus (Gemini, eigener Schlüssel – vorher Gratis-Tarif-Bedingungen prüfen und berichten), Poster offline (gebaut 23.12.), Feinschliff · 3 iOS (Codemagic).

## Offen
- APK je Prozessortyp aufteilen (heute ca. 100 MB).
- KI-Anfrage: Vergleich mit einer Anfrage ohne Rahmen am 23.12. wegen Überlastung/Limit abgebrochen, offen. App-Anfrage: 130 und 129 von 150.
