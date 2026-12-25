import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
  ];

  /// No description provided for @collection.
  ///
  /// In de, this message translates to:
  /// **'Sammlung'**
  String get collection;

  /// No description provided for @scanShelf.
  ///
  /// In de, this message translates to:
  /// **'Regal scannen'**
  String get scanShelf;

  /// No description provided for @takePhoto.
  ///
  /// In de, this message translates to:
  /// **'Foto aufnehmen'**
  String get takePhoto;

  /// No description provided for @pickFromGallery.
  ///
  /// In de, this message translates to:
  /// **'Aus Galerie wählen'**
  String get pickFromGallery;

  /// No description provided for @settings.
  ///
  /// In de, this message translates to:
  /// **'Einstellungen'**
  String get settings;

  /// No description provided for @about.
  ///
  /// In de, this message translates to:
  /// **'Info / Über'**
  String get about;

  /// No description provided for @search.
  ///
  /// In de, this message translates to:
  /// **'Suchen'**
  String get search;

  /// No description provided for @searchCollection.
  ///
  /// In de, this message translates to:
  /// **'In der Sammlung suchen'**
  String get searchCollection;

  /// No description provided for @emptyCollection.
  ///
  /// In de, this message translates to:
  /// **'Noch keine Filme. Fotografiere dein Regal oder füge Titel von Hand hinzu.'**
  String get emptyCollection;

  /// No description provided for @noResults.
  ///
  /// In de, this message translates to:
  /// **'Keine Treffer für diese Filter.'**
  String get noResults;

  /// No description provided for @filter.
  ///
  /// In de, this message translates to:
  /// **'Filter'**
  String get filter;

  /// No description provided for @sort.
  ///
  /// In de, this message translates to:
  /// **'Sortierung'**
  String get sort;

  /// No description provided for @sortTitle.
  ///
  /// In de, this message translates to:
  /// **'Titel'**
  String get sortTitle;

  /// No description provided for @sortYear.
  ///
  /// In de, this message translates to:
  /// **'Jahr'**
  String get sortYear;

  /// No description provided for @sortAdded.
  ///
  /// In de, this message translates to:
  /// **'Hinzugefügt'**
  String get sortAdded;

  /// No description provided for @sortRating.
  ///
  /// In de, this message translates to:
  /// **'Eigene Bewertung'**
  String get sortRating;

  /// No description provided for @descending.
  ///
  /// In de, this message translates to:
  /// **'Absteigend'**
  String get descending;

  /// No description provided for @all.
  ///
  /// In de, this message translates to:
  /// **'Alle'**
  String get all;

  /// No description provided for @format.
  ///
  /// In de, this message translates to:
  /// **'Format'**
  String get format;

  /// No description provided for @genre.
  ///
  /// In de, this message translates to:
  /// **'Genre'**
  String get genre;

  /// No description provided for @watched.
  ///
  /// In de, this message translates to:
  /// **'Gesehen'**
  String get watched;

  /// No description provided for @notWatched.
  ///
  /// In de, this message translates to:
  /// **'Nicht gesehen'**
  String get notWatched;

  /// No description provided for @movie.
  ///
  /// In de, this message translates to:
  /// **'Film'**
  String get movie;

  /// No description provided for @tvShow.
  ///
  /// In de, this message translates to:
  /// **'Serie'**
  String get tvShow;

  /// No description provided for @type.
  ///
  /// In de, this message translates to:
  /// **'Art'**
  String get type;

  /// No description provided for @resetFilters.
  ///
  /// In de, this message translates to:
  /// **'Filter zurücksetzen'**
  String get resetFilters;

  /// No description provided for @gridView.
  ///
  /// In de, this message translates to:
  /// **'Rasteransicht'**
  String get gridView;

  /// No description provided for @listView.
  ///
  /// In de, this message translates to:
  /// **'Listenansicht'**
  String get listView;

  /// No description provided for @countSummary.
  ///
  /// In de, this message translates to:
  /// **'{total} Titel · DVD {dvd} · Blu-ray {bluray} · UHD {uhd}'**
  String countSummary(int total, int dvd, int bluray, int uhd);

  /// No description provided for @formatDvd.
  ///
  /// In de, this message translates to:
  /// **'DVD'**
  String get formatDvd;

  /// No description provided for @formatBluray.
  ///
  /// In de, this message translates to:
  /// **'Blu-ray'**
  String get formatBluray;

  /// No description provided for @formatUhd.
  ///
  /// In de, this message translates to:
  /// **'4K UHD'**
  String get formatUhd;

  /// No description provided for @recognizing.
  ///
  /// In de, this message translates to:
  /// **'Erkenne Text …'**
  String get recognizing;

  /// No description provided for @preparingImage.
  ///
  /// In de, this message translates to:
  /// **'Bereite Foto vor …'**
  String get preparingImage;

  /// No description provided for @ocrPass.
  ///
  /// In de, this message translates to:
  /// **'Texterkennung {n} von 3 …'**
  String ocrPass(int n);

  /// No description provided for @searchingTitles.
  ///
  /// In de, this message translates to:
  /// **'Suche Titel {done} von {total} …'**
  String searchingTitles(int done, int total);

  /// No description provided for @scanSummary.
  ///
  /// In de, this message translates to:
  /// **'{green} sicher · {yellow} unsicher · {red} nicht gefunden · {grey} angeschnitten'**
  String scanSummary(int green, int yellow, int red, int grey);

  /// No description provided for @acceptAllGreen.
  ///
  /// In de, this message translates to:
  /// **'Alle grünen übernehmen ({n})'**
  String acceptAllGreen(int n);

  /// No description provided for @addMissingSpine.
  ///
  /// In de, this message translates to:
  /// **'Fehlende Hülle hinzufügen'**
  String get addMissingSpine;

  /// No description provided for @drawSpineHint.
  ///
  /// In de, this message translates to:
  /// **'Ziehe einen Rahmen um die Hülle.'**
  String get drawSpineHint;

  /// No description provided for @manualSearch.
  ///
  /// In de, this message translates to:
  /// **'Manuell suchen'**
  String get manualSearch;

  /// No description provided for @manualSearchHint.
  ///
  /// In de, this message translates to:
  /// **'Titel eingeben'**
  String get manualSearchHint;

  /// No description provided for @recognizedText.
  ///
  /// In de, this message translates to:
  /// **'Erkannter Text'**
  String get recognizedText;

  /// No description provided for @noTextRecognized.
  ///
  /// In de, this message translates to:
  /// **'Kein Text erkannt'**
  String get noTextRecognized;

  /// No description provided for @suggestions.
  ///
  /// In de, this message translates to:
  /// **'Vorschläge'**
  String get suggestions;

  /// No description provided for @accept.
  ///
  /// In de, this message translates to:
  /// **'Übernehmen'**
  String get accept;

  /// No description provided for @accepted.
  ///
  /// In de, this message translates to:
  /// **'Übernommen'**
  String get accepted;

  /// No description provided for @cutOffHint.
  ///
  /// In de, this message translates to:
  /// **'Diese Hülle ist am Bildrand angeschnitten. Bitte neu fotografieren.'**
  String get cutOffHint;

  /// No description provided for @noMatchHint.
  ///
  /// In de, this message translates to:
  /// **'Kein passender Titel gefunden.'**
  String get noMatchHint;

  /// No description provided for @addedCount.
  ///
  /// In de, this message translates to:
  /// **'{created} neu, {merged} Format ergänzt, {unchanged} schon vorhanden'**
  String addedCount(int created, int merged, int unchanged);

  /// No description provided for @noTmdbKey.
  ///
  /// In de, this message translates to:
  /// **'Kein TMDB-Schlüssel hinterlegt. Ohne Schlüssel können keine Titel gesucht werden.'**
  String get noTmdbKey;

  /// No description provided for @openSettings.
  ///
  /// In de, this message translates to:
  /// **'Einstellungen öffnen'**
  String get openSettings;

  /// No description provided for @error.
  ///
  /// In de, this message translates to:
  /// **'Fehler: {message}'**
  String error(String message);

  /// No description provided for @retry.
  ///
  /// In de, this message translates to:
  /// **'Erneut versuchen'**
  String get retry;

  /// No description provided for @noSpinesFound.
  ///
  /// In de, this message translates to:
  /// **'Auf dem Foto wurde keine Hülle mit Text gefunden.'**
  String get noSpinesFound;

  /// No description provided for @overview.
  ///
  /// In de, this message translates to:
  /// **'Inhalt'**
  String get overview;

  /// No description provided for @cast.
  ///
  /// In de, this message translates to:
  /// **'Besetzung'**
  String get cast;

  /// No description provided for @director.
  ///
  /// In de, this message translates to:
  /// **'Regie'**
  String get director;

  /// No description provided for @creator.
  ///
  /// In de, this message translates to:
  /// **'Idee'**
  String get creator;

  /// No description provided for @runtimeMinutes.
  ///
  /// In de, this message translates to:
  /// **'{minutes} Min.'**
  String runtimeMinutes(int minutes);

  /// No description provided for @seasons.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Staffel} other{{count} Staffeln}}'**
  String seasons(int count);

  /// No description provided for @tmdbRating.
  ///
  /// In de, this message translates to:
  /// **'TMDB {rating}'**
  String tmdbRating(String rating);

  /// No description provided for @watchTrailer.
  ///
  /// In de, this message translates to:
  /// **'Trailer ansehen'**
  String get watchTrailer;

  /// No description provided for @myData.
  ///
  /// In de, this message translates to:
  /// **'Meine Angaben'**
  String get myData;

  /// No description provided for @formats.
  ///
  /// In de, this message translates to:
  /// **'Formate'**
  String get formats;

  /// No description provided for @edition.
  ///
  /// In de, this message translates to:
  /// **'Ausgabe'**
  String get edition;

  /// No description provided for @steelbook.
  ///
  /// In de, this message translates to:
  /// **'Steelbook'**
  String get steelbook;

  /// No description provided for @mediabook.
  ///
  /// In de, this message translates to:
  /// **'Mediabook'**
  String get mediabook;

  /// No description provided for @boxset.
  ///
  /// In de, this message translates to:
  /// **'Boxset'**
  String get boxset;

  /// No description provided for @myRating.
  ///
  /// In de, this message translates to:
  /// **'Eigene Bewertung'**
  String get myRating;

  /// No description provided for @noRating.
  ///
  /// In de, this message translates to:
  /// **'Keine'**
  String get noRating;

  /// No description provided for @location.
  ///
  /// In de, this message translates to:
  /// **'Regal / Standort'**
  String get location;

  /// No description provided for @notes.
  ///
  /// In de, this message translates to:
  /// **'Notizen'**
  String get notes;

  /// No description provided for @addedOn.
  ///
  /// In de, this message translates to:
  /// **'Hinzugefügt am {date}'**
  String addedOn(String date);

  /// No description provided for @lastUpdated.
  ///
  /// In de, this message translates to:
  /// **'Daten vom {date}'**
  String lastUpdated(String date);

  /// No description provided for @refreshData.
  ///
  /// In de, this message translates to:
  /// **'Daten aktualisieren'**
  String get refreshData;

  /// No description provided for @delete.
  ///
  /// In de, this message translates to:
  /// **'Löschen'**
  String get delete;

  /// No description provided for @deleteConfirm.
  ///
  /// In de, this message translates to:
  /// **'„{title}“ aus der Sammlung löschen?'**
  String deleteConfirm(String title);

  /// No description provided for @cancel.
  ///
  /// In de, this message translates to:
  /// **'Abbrechen'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In de, this message translates to:
  /// **'Speichern'**
  String get save;

  /// No description provided for @yes.
  ///
  /// In de, this message translates to:
  /// **'Ja'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In de, this message translates to:
  /// **'Nein'**
  String get no;

  /// No description provided for @language.
  ///
  /// In de, this message translates to:
  /// **'Sprache'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In de, this message translates to:
  /// **'Wie das Gerät'**
  String get languageSystem;

  /// No description provided for @german.
  ///
  /// In de, this message translates to:
  /// **'Deutsch'**
  String get german;

  /// No description provided for @english.
  ///
  /// In de, this message translates to:
  /// **'Englisch'**
  String get english;

  /// No description provided for @reloadDataQuestion.
  ///
  /// In de, this message translates to:
  /// **'Filmdaten in der neuen Sprache neu laden?'**
  String get reloadDataQuestion;

  /// No description provided for @reloading.
  ///
  /// In de, this message translates to:
  /// **'Lade Filmdaten neu: {done} von {total}'**
  String reloading(int done, int total);

  /// No description provided for @reloadDone.
  ///
  /// In de, this message translates to:
  /// **'{n} Einträge aktualisiert'**
  String reloadDone(int n);

  /// No description provided for @greenThreshold.
  ///
  /// In de, this message translates to:
  /// **'Schwelle für sichere Treffer: {value}'**
  String greenThreshold(String value);

  /// No description provided for @tmdbKey.
  ///
  /// In de, this message translates to:
  /// **'Eigener TMDB-Schlüssel'**
  String get tmdbKey;

  /// No description provided for @tmdbKeyHelp.
  ///
  /// In de, this message translates to:
  /// **'API-Schlüssel (v3) oder Lesezugriffstoken (v4). Wird verschlüsselt auf dem Gerät gespeichert.'**
  String get tmdbKeyHelp;

  /// No description provided for @tmdbKeyFromBuild.
  ///
  /// In de, this message translates to:
  /// **'Ein Schlüssel aus dem Build ist vorhanden. Ein eigener ersetzt ihn.'**
  String get tmdbKeyFromBuild;

  /// No description provided for @tmdbAttribution.
  ///
  /// In de, this message translates to:
  /// **'This product uses the TMDB API but is not endorsed or certified by TMDB.'**
  String get tmdbAttribution;

  /// No description provided for @aboutText.
  ///
  /// In de, this message translates to:
  /// **'Erfasse deine Film- und Seriensammlung, indem du dein Regal fotografierst. Alle Daten bleiben auf deinem Gerät. Keine Konten, keine Werbung. Welche Dienste genutzt werden, steht unter „Datenschutz“.'**
  String get aboutText;

  /// No description provided for @dataSources.
  ///
  /// In de, this message translates to:
  /// **'Datenquellen'**
  String get dataSources;

  /// No description provided for @textRecognitionInfo.
  ///
  /// In de, this message translates to:
  /// **'Texterkennung: Google ML Kit, direkt auf dem Gerät.'**
  String get textRecognitionInfo;

  /// No description provided for @version.
  ///
  /// In de, this message translates to:
  /// **'Version {v}'**
  String version(String v);

  /// No description provided for @staleRefreshing.
  ///
  /// In de, this message translates to:
  /// **'Aktualisiere ältere Filmdaten …'**
  String get staleRefreshing;

  /// No description provided for @zoomHint.
  ///
  /// In de, this message translates to:
  /// **'Zum Vergrößern mit zwei Fingern ziehen. Rahmen antippen.'**
  String get zoomHint;

  /// No description provided for @chooseFormat.
  ///
  /// In de, this message translates to:
  /// **'Format wählen'**
  String get chooseFormat;

  /// No description provided for @searchFailed.
  ///
  /// In de, this message translates to:
  /// **'Suche fehlgeschlagen: {message}'**
  String searchFailed(String message);

  /// No description provided for @unknown.
  ///
  /// In de, this message translates to:
  /// **'unbekannt'**
  String get unknown;

  /// No description provided for @imprint.
  ///
  /// In de, this message translates to:
  /// **'Impressum'**
  String get imprint;

  /// No description provided for @imprintLegalBasis.
  ///
  /// In de, this message translates to:
  /// **'Angaben gemäß § 5 DDG'**
  String get imprintLegalBasis;

  /// No description provided for @country.
  ///
  /// In de, this message translates to:
  /// **'Deutschland'**
  String get country;

  /// No description provided for @contact.
  ///
  /// In de, this message translates to:
  /// **'Kontakt'**
  String get contact;

  /// No description provided for @email.
  ///
  /// In de, this message translates to:
  /// **'E-Mail: {address}'**
  String email(String address);

  /// No description provided for @imprintResponsibleTitle.
  ///
  /// In de, this message translates to:
  /// **'Verantwortlich für den Inhalt'**
  String get imprintResponsibleTitle;

  /// No description provided for @imprintResponsible.
  ///
  /// In de, this message translates to:
  /// **'{name}, Anschrift wie oben'**
  String imprintResponsible(String name);

  /// No description provided for @imprintDataTitle.
  ///
  /// In de, this message translates to:
  /// **'Filmdaten'**
  String get imprintDataTitle;

  /// No description provided for @imprintData.
  ///
  /// In de, this message translates to:
  /// **'Titel, Inhaltsangaben, Bilder und weitere Filmdaten stammen von The Movie Database (TMDB). Für deren Richtigkeit übernehmen wir keine Gewähr.'**
  String get imprintData;

  /// No description provided for @imprintLinksTitle.
  ///
  /// In de, this message translates to:
  /// **'Haftung für Links'**
  String get imprintLinksTitle;

  /// No description provided for @imprintLinks.
  ///
  /// In de, this message translates to:
  /// **'Die App enthält Links zu Angeboten Dritter, etwa YouTube für Trailer. Auf deren Inhalte haben wir keinen Einfluss; dafür ist der jeweilige Anbieter verantwortlich.'**
  String get imprintLinks;

  /// No description provided for @imprintDisputeTitle.
  ///
  /// In de, this message translates to:
  /// **'Verbraucherstreitbeilegung'**
  String get imprintDisputeTitle;

  /// No description provided for @imprintDispute.
  ///
  /// In de, this message translates to:
  /// **'Wir sind nicht bereit und nicht verpflichtet, an Streitbeilegungsverfahren vor einer Verbraucherschlichtungsstelle teilzunehmen.'**
  String get imprintDispute;

  /// No description provided for @imprintTranslationNote.
  ///
  /// In de, this message translates to:
  /// **''**
  String get imprintTranslationNote;

  /// No description provided for @privacy.
  ///
  /// In de, this message translates to:
  /// **'Datenschutz'**
  String get privacy;

  /// No description provided for @privacyIntro.
  ///
  /// In de, this message translates to:
  /// **'Deine Sammlung, Fotos und Einstellungen werden nur auf diesem Gerät gespeichert. Es gibt keine Konten, keine Werbung und keine Cloud. Folgende Dienste werden genutzt:'**
  String get privacyIntro;

  /// No description provided for @privacyMlkitTitle.
  ///
  /// In de, this message translates to:
  /// **'Texterkennung (Google ML Kit)'**
  String get privacyMlkitTitle;

  /// No description provided for @privacyMlkit.
  ///
  /// In de, this message translates to:
  /// **'Die Erkennung der Schrift auf deinen Fotos läuft vollständig auf dem Gerät; Fotos und erkannter Text werden nicht an Google gesendet. ML Kit überträgt jedoch Nutzungs- und Diagnosedaten an Google: Gerätehersteller und -modell, Android-Version, Name und Version der App, Leistungswerte (z. B. Dauer) sowie eine Kennung pro Installation, die laut Google nicht dazu gedacht ist, dich oder dein Gerät eindeutig zu identifizieren. Google nutzt diese Daten, um ML Kit zu verbessern und Missbrauch zu erkennen. Abschalten lässt sich das nicht.'**
  String get privacyMlkit;

  /// No description provided for @privacyTmdbTitle.
  ///
  /// In de, this message translates to:
  /// **'Filmdaten (TMDB)'**
  String get privacyTmdbTitle;

  /// No description provided for @privacyTmdb.
  ///
  /// In de, this message translates to:
  /// **'Zur Titelsuche werden die erkannten bzw. eingegebenen Suchbegriffe an The Movie Database (TMDB) gesendet; Poster und Bilder werden von TMDB geladen. Dabei erhält TMDB technisch bedingt deine IP-Adresse. Es gilt die Datenschutzerklärung von TMDB.'**
  String get privacyTmdb;

  /// No description provided for @privacyYoutubeTitle.
  ///
  /// In de, this message translates to:
  /// **'Trailer (YouTube)'**
  String get privacyYoutubeTitle;

  /// No description provided for @privacyYoutube.
  ///
  /// In de, this message translates to:
  /// **'„Trailer ansehen“ öffnet YouTube in der YouTube-App oder im Browser. Erst dann gelten die Datenschutzbestimmungen von Google/YouTube.'**
  String get privacyYoutube;

  /// No description provided for @privacyKeyTitle.
  ///
  /// In de, this message translates to:
  /// **'API-Schlüssel'**
  String get privacyKeyTitle;

  /// No description provided for @privacyKey.
  ///
  /// In de, this message translates to:
  /// **'Ein selbst eingetragener TMDB-Schlüssel wird verschlüsselt auf dem Gerät gespeichert und nur an TMDB gesendet.'**
  String get privacyKey;

  /// No description provided for @privacyLinks.
  ///
  /// In de, this message translates to:
  /// **'Weitere Informationen'**
  String get privacyLinks;

  /// No description provided for @aiRecognizing.
  ///
  /// In de, this message translates to:
  /// **'KI erkennt die Hüllen …'**
  String get aiRecognizing;

  /// No description provided for @refiningFrames.
  ///
  /// In de, this message translates to:
  /// **'Rahmen werden verfeinert …'**
  String get refiningFrames;

  /// No description provided for @aiFailed.
  ///
  /// In de, this message translates to:
  /// **'KI-Erkennung fehlgeschlagen ({message}). Es wird ML Kit verwendet.'**
  String aiFailed(String message);

  /// No description provided for @aiSection.
  ///
  /// In de, this message translates to:
  /// **'KI-Erkennung'**
  String get aiSection;

  /// No description provided for @aiEnable.
  ///
  /// In de, this message translates to:
  /// **'KI-Erkennung verwenden'**
  String get aiEnable;

  /// No description provided for @aiExplain.
  ///
  /// In de, this message translates to:
  /// **'Mit einem eigenen, kostenlosen Google-Gemini-Schlüssel erkennt die App Hüllen deutlich zuverlässiger und schneller. Ohne Schlüssel arbeitet die App nur auf dem Gerät (ML Kit).'**
  String get aiExplain;

  /// No description provided for @aiGetKey.
  ///
  /// In de, this message translates to:
  /// **'Schlüssel bei Google anlegen'**
  String get aiGetKey;

  /// No description provided for @aiGetKeyHelp.
  ///
  /// In de, this message translates to:
  /// **'Mit deinem Google-Konto anmelden → „API-Schlüssel erstellen“ → Schlüssel kopieren und hier einfügen.'**
  String get aiGetKeyHelp;

  /// No description provided for @aiKey.
  ///
  /// In de, this message translates to:
  /// **'KI-Schlüssel'**
  String get aiKey;

  /// No description provided for @aiModel.
  ///
  /// In de, this message translates to:
  /// **'Modell'**
  String get aiModel;

  /// No description provided for @aiBaseUrl.
  ///
  /// In de, this message translates to:
  /// **'Adresse der Schnittstelle'**
  String get aiBaseUrl;

  /// No description provided for @aiAdvanced.
  ///
  /// In de, this message translates to:
  /// **'Erweitert (anderer Anbieter)'**
  String get aiAdvanced;

  /// No description provided for @aiTest.
  ///
  /// In de, this message translates to:
  /// **'Verbindung testen'**
  String get aiTest;

  /// No description provided for @aiTestOk.
  ///
  /// In de, this message translates to:
  /// **'Verbindung klappt.'**
  String get aiTestOk;

  /// No description provided for @aiConsentTitle.
  ///
  /// In de, this message translates to:
  /// **'Fotos an Google senden?'**
  String get aiConsentTitle;

  /// No description provided for @aiConsentText.
  ///
  /// In de, this message translates to:
  /// **'Bei eingeschalteter KI-Erkennung wird jedes Regalfoto (verkleinert) an Google Gemini gesendet, um die Titel zu lesen. Laut Google werden die Fotos in der EU nicht zum Training verwendet, aber zeitweise zur Missbrauchserkennung gespeichert. Es gilt die Datenschutzerklärung von Google. Hinweis: Google sieht für Nutzer in der EU den kostenpflichtigen Tarif vor, wenn eine App die Schnittstelle bereitstellt.'**
  String get aiConsentText;

  /// No description provided for @aiConsentAccept.
  ///
  /// In de, this message translates to:
  /// **'Einverstanden'**
  String get aiConsentAccept;

  /// No description provided for @privacyAiTitle.
  ///
  /// In de, this message translates to:
  /// **'KI-Erkennung (optional)'**
  String get privacyAiTitle;

  /// No description provided for @privacyAi.
  ///
  /// In de, this message translates to:
  /// **'Nur wenn du die KI-Erkennung mit eigenem Schlüssel einschaltest: Jedes Regalfoto wird verkleinert an Google Gemini (bzw. den eingestellten Anbieter) gesendet. Laut Google werden die Inhalte bei Nutzung aus der EU nicht zum Training verwendet, aber zeitweise zur Missbrauchserkennung gespeichert. Bei OpenRouter gehen die Fotos über OpenRouter an den jeweiligen Modellbetreiber, der sie bei kostenlosen Modellen speichern und zum Training verwenden kann.'**
  String get privacyAi;

  /// No description provided for @aiNoKey.
  ///
  /// In de, this message translates to:
  /// **'Bitte zuerst deinen Gemini-Schlüssel ins Feld „KI-Schlüssel“ einfügen.'**
  String get aiNoKey;

  /// No description provided for @tmdbTestOk.
  ///
  /// In de, this message translates to:
  /// **'TMDB-Schlüssel funktioniert.'**
  String get tmdbTestOk;

  /// No description provided for @modeAi.
  ///
  /// In de, this message translates to:
  /// **'KI-Erkennung'**
  String get modeAi;

  /// No description provided for @modeOnDevice.
  ///
  /// In de, this message translates to:
  /// **'Erkennung auf dem Gerät'**
  String get modeOnDevice;

  /// No description provided for @aiRetry.
  ///
  /// In de, this message translates to:
  /// **'Erneut mit KI versuchen'**
  String get aiRetry;

  /// No description provided for @history.
  ///
  /// In de, this message translates to:
  /// **'Scan-Verlauf'**
  String get history;

  /// No description provided for @historyEmpty.
  ///
  /// In de, this message translates to:
  /// **'Noch keine Scans. Nach jedem Scan siehst du hier Foto und Ergebnis.'**
  String get historyEmpty;

  /// No description provided for @historyDeleteConfirm.
  ///
  /// In de, this message translates to:
  /// **'Diesen Scan samt Foto löschen? Bereits übernommene Filme bleiben in der Sammlung.'**
  String get historyDeleteConfirm;

  /// No description provided for @historyAccepted.
  ///
  /// In de, this message translates to:
  /// **'{n} übernommen'**
  String historyAccepted(int n);

  /// No description provided for @saveCameraPhotos.
  ///
  /// In de, this message translates to:
  /// **'Kamerafotos in der Galerie speichern'**
  String get saveCameraPhotos;

  /// No description provided for @saveCameraPhotosHelp.
  ///
  /// In de, this message translates to:
  /// **'Fotos, die du in der App aufnimmst, landen zusätzlich im Album „DiscScanner“.'**
  String get saveCameraPhotosHelp;

  /// No description provided for @galleryFailed.
  ///
  /// In de, this message translates to:
  /// **'Foto konnte nicht in der Galerie gespeichert werden: {message}'**
  String galleryFailed(String message);

  /// No description provided for @dataSection.
  ///
  /// In de, this message translates to:
  /// **'Daten sichern'**
  String get dataSection;

  /// No description provided for @dataSectionHelp.
  ///
  /// In de, this message translates to:
  /// **'Über das Teilen-Menü z. B. in Google Drive speichern. Fotos aus dem Scan-Verlauf sind nicht enthalten.'**
  String get dataSectionHelp;

  /// No description provided for @exportCsv.
  ///
  /// In de, this message translates to:
  /// **'Als Tabelle exportieren (CSV)'**
  String get exportCsv;

  /// No description provided for @exportCsvHelp.
  ///
  /// In de, this message translates to:
  /// **'Für Excel oder Google Tabellen'**
  String get exportCsvHelp;

  /// No description provided for @backupCreate.
  ///
  /// In de, this message translates to:
  /// **'Backup erstellen'**
  String get backupCreate;

  /// No description provided for @backupCreateHelp.
  ///
  /// In de, this message translates to:
  /// **'Alle Filme mit deinen Angaben als Datei'**
  String get backupCreateHelp;

  /// No description provided for @backupRestore.
  ///
  /// In de, this message translates to:
  /// **'Backup wiederherstellen'**
  String get backupRestore;

  /// No description provided for @backupRestoreHelp.
  ///
  /// In de, this message translates to:
  /// **'Backup-Datei auswählen und einspielen'**
  String get backupRestoreHelp;

  /// No description provided for @exportEmpty.
  ///
  /// In de, this message translates to:
  /// **'Die Sammlung ist noch leer.'**
  String get exportEmpty;

  /// No description provided for @restoreTitle.
  ///
  /// In de, this message translates to:
  /// **'Backup wiederherstellen'**
  String get restoreTitle;

  /// No description provided for @restoreQuestion.
  ///
  /// In de, this message translates to:
  /// **'Das Backup enthält {n} Titel. Zusammenführen: vorhandene Titel bleiben, fehlende kommen dazu, deine Angaben aus dem Backup werden ergänzt. Ersetzen: die Sammlung wird vorher geleert.'**
  String restoreQuestion(int n);

  /// No description provided for @restoreMerge.
  ///
  /// In de, this message translates to:
  /// **'Zusammenführen'**
  String get restoreMerge;

  /// No description provided for @restoreReplace.
  ///
  /// In de, this message translates to:
  /// **'Ersetzen'**
  String get restoreReplace;

  /// No description provided for @restoreReplaceConfirm.
  ///
  /// In de, this message translates to:
  /// **'Wirklich die ganze Sammlung durch das Backup ersetzen? Titel, die nicht im Backup sind, gehen verloren.'**
  String get restoreReplaceConfirm;

  /// No description provided for @restoreDone.
  ///
  /// In de, this message translates to:
  /// **'{created} neu, {updated} ergänzt'**
  String restoreDone(int created, int updated);

  /// No description provided for @imprintOwner.
  ///
  /// In de, this message translates to:
  /// **'Inhaber: {name}'**
  String imprintOwner(String name);

  /// No description provided for @duplicateHint.
  ///
  /// In de, this message translates to:
  /// **'Dieser Titel wurde auf dem Foto mehrfach erkannt. Bitte prüfen, ob es ein anderer Teil ist.'**
  String get duplicateHint;

  /// No description provided for @backupNotValid.
  ///
  /// In de, this message translates to:
  /// **'Die Datei ist kein DiscScanner-Backup.'**
  String get backupNotValid;

  /// No description provided for @backupNewer.
  ///
  /// In de, this message translates to:
  /// **'Dieses Backup stammt aus einer neueren App-Version. Bitte die App aktualisieren.'**
  String get backupNewer;

  /// No description provided for @backupUnreadable.
  ///
  /// In de, this message translates to:
  /// **'Das Backup enthält keine lesbaren Titel. Deine Sammlung bleibt unverändert.'**
  String get backupUnreadable;

  /// No description provided for @backupSkipped.
  ///
  /// In de, this message translates to:
  /// **'Achtung: {n} Einträge im Backup sind nicht lesbar und fehlen.'**
  String backupSkipped(int n);

  /// No description provided for @addManually.
  ///
  /// In de, this message translates to:
  /// **'Titel von Hand hinzufügen'**
  String get addManually;

  /// No description provided for @addTitles.
  ///
  /// In de, this message translates to:
  /// **'Hinzufügen'**
  String get addTitles;

  /// No description provided for @aiOff.
  ///
  /// In de, this message translates to:
  /// **'KI ist ausgeschaltet'**
  String get aiOff;

  /// No description provided for @aiKeyMissing.
  ///
  /// In de, this message translates to:
  /// **'KI-Schlüssel fehlt'**
  String get aiKeyMissing;

  /// No description provided for @aiNothingFound.
  ///
  /// In de, this message translates to:
  /// **'keine Hüllen erkannt'**
  String get aiNothingFound;

  /// No description provided for @setupOpen.
  ///
  /// In de, this message translates to:
  /// **'Einrichtung mit Anleitung'**
  String get setupOpen;

  /// No description provided for @setupOpenHint.
  ///
  /// In de, this message translates to:
  /// **'TMDB und KI Schritt für Schritt verbinden'**
  String get setupOpenHint;

  /// No description provided for @setupStep.
  ///
  /// In de, this message translates to:
  /// **'Schritt {n} von {total}'**
  String setupStep(int n, int total);

  /// No description provided for @setupTmdbTitle.
  ///
  /// In de, this message translates to:
  /// **'Filmdaten verbinden'**
  String get setupTmdbTitle;

  /// No description provided for @setupTmdbIntro.
  ///
  /// In de, this message translates to:
  /// **'Titel, Poster und Beschreibungen kommen von der Filmdatenbank TMDB. Dafür brauchst du ein kostenloses TMDB-Konto und einen eigenen Schlüssel. Ohne Schlüssel findet die App keine Titel.'**
  String get setupTmdbIntro;

  /// No description provided for @setupTmdb1.
  ///
  /// In de, this message translates to:
  /// **'Kostenloses Konto bei TMDB anlegen und die E-Mail bestätigen. Hast du schon eins, weiter mit 2.'**
  String get setupTmdb1;

  /// No description provided for @setupTmdb2.
  ///
  /// In de, this message translates to:
  /// **'„Schlüssel-Seite öffnen“ antippen, anmelden und einen Schlüssel für private Nutzung (Developer, nicht kommerziell) beantragen.'**
  String get setupTmdb2;

  /// No description provided for @setupTmdb3.
  ///
  /// In de, this message translates to:
  /// **'Formular ausfüllen. Nutzung: persönlich. Name: DiscScanner. Beschreibung: private Filmsammlung verwalten. Wird eine URL verlangt, „URL fürs Formular kopieren“ antippen und einfügen.'**
  String get setupTmdb3;

  /// No description provided for @setupTmdb4.
  ///
  /// In de, this message translates to:
  /// **'Den API-Schlüssel oder das längere Lesezugriffstoken kopieren (eins von beiden genügt) und unten einfügen. Die Bezeichnungen bei TMDB können leicht abweichen.'**
  String get setupTmdb4;

  /// No description provided for @setupTmdbSignup.
  ///
  /// In de, this message translates to:
  /// **'Konto anlegen'**
  String get setupTmdbSignup;

  /// No description provided for @setupTmdbKeyPage.
  ///
  /// In de, this message translates to:
  /// **'Schlüssel-Seite öffnen'**
  String get setupTmdbKeyPage;

  /// No description provided for @setupCopyUrl.
  ///
  /// In de, this message translates to:
  /// **'URL fürs Formular kopieren'**
  String get setupCopyUrl;

  /// No description provided for @setupCopied.
  ///
  /// In de, this message translates to:
  /// **'Kopiert.'**
  String get setupCopied;

  /// No description provided for @paste.
  ///
  /// In de, this message translates to:
  /// **'Einfügen'**
  String get paste;

  /// No description provided for @setupCheck.
  ///
  /// In de, this message translates to:
  /// **'Prüfen und weiter'**
  String get setupCheck;

  /// No description provided for @setupLater.
  ///
  /// In de, this message translates to:
  /// **'Später einrichten'**
  String get setupLater;

  /// No description provided for @setupNext.
  ///
  /// In de, this message translates to:
  /// **'Weiter ohne Änderung'**
  String get setupNext;

  /// No description provided for @setupAiTitle.
  ///
  /// In de, this message translates to:
  /// **'KI-Erkennung verbinden'**
  String get setupAiTitle;

  /// No description provided for @setupAiIntro.
  ///
  /// In de, this message translates to:
  /// **'Freiwillig, aber empfohlen: Mit KI erkennt die App deutlich mehr Titel. Du brauchst einen eigenen Schlüssel bei einem KI-Anbieter.'**
  String get setupAiIntro;

  /// No description provided for @setupGemini.
  ///
  /// In de, this message translates to:
  /// **'Google Gemini (empfohlen)'**
  String get setupGemini;

  /// No description provided for @setupGeminiHint.
  ///
  /// In de, this message translates to:
  /// **'Mit dieser App getestet, kostenloser Einstieg mit Google-Konto'**
  String get setupGeminiHint;

  /// No description provided for @setupOther.
  ///
  /// In de, this message translates to:
  /// **'Anderer Anbieter'**
  String get setupOther;

  /// No description provided for @setupOtherHint.
  ///
  /// In de, this message translates to:
  /// **'Mit OpenAI-kompatibler Schnittstelle und einem Modell, das Bilder lesen kann. Nicht getestet, Kosten je nach Anbieter.'**
  String get setupOtherHint;

  /// No description provided for @setupGemini1.
  ///
  /// In de, this message translates to:
  /// **'„Schlüssel bei Google anlegen“ antippen und mit deinem Google-Konto anmelden.'**
  String get setupGemini1;

  /// No description provided for @setupGemini2.
  ///
  /// In de, this message translates to:
  /// **'Dort einen API-Schlüssel erstellen und kopieren.'**
  String get setupGemini2;

  /// No description provided for @setupGemini3.
  ///
  /// In de, this message translates to:
  /// **'Hierher zurückkehren und den Schlüssel unten einfügen.'**
  String get setupGemini3;

  /// No description provided for @setupCheckAi.
  ///
  /// In de, this message translates to:
  /// **'Prüfen und KI einschalten'**
  String get setupCheckAi;

  /// No description provided for @setupWithoutAi.
  ///
  /// In de, this message translates to:
  /// **'Ohne Änderung fertigstellen'**
  String get setupWithoutAi;

  /// No description provided for @setupKeyRejected.
  ///
  /// In de, this message translates to:
  /// **'Der Schlüssel wurde abgelehnt. Bitte vollständig kopieren und erneut einfügen.'**
  String get setupKeyRejected;

  /// No description provided for @setupNoConnection.
  ///
  /// In de, this message translates to:
  /// **'Keine Verbindung. Bitte Internet prüfen und erneut versuchen.'**
  String get setupNoConnection;

  /// No description provided for @setupOtherMissing.
  ///
  /// In de, this message translates to:
  /// **'Bitte die Adresse (beginnt mit https://) und das Modell des Anbieters eintragen.'**
  String get setupOtherMissing;

  /// No description provided for @aiConsentTitleOther.
  ///
  /// In de, this message translates to:
  /// **'Fotos an {host} senden?'**
  String aiConsentTitleOther(String host);

  /// No description provided for @aiConsentTextOther.
  ///
  /// In de, this message translates to:
  /// **'Bei eingeschalteter KI-Erkennung wird jedes Regalfoto (verkleinert) an {host} gesendet, um die Titel zu lesen. Ob der Anbieter Fotos speichert, zum Training verwendet oder Geld verlangt, steht in seinen Bedingungen. Bitte dort prüfen.'**
  String aiConsentTextOther(String host);

  /// No description provided for @openRouterHint.
  ///
  /// In de, this message translates to:
  /// **'Anmelden statt Schlüssel kopieren, kostenlose Modelle (50 Anfragen am Tag). Erkennung noch nicht gemessen.'**
  String get openRouterHint;

  /// No description provided for @openRouter1.
  ///
  /// In de, this message translates to:
  /// **'„Bei OpenRouter anmelden“ antippen. Es öffnet sich der Browser.'**
  String get openRouter1;

  /// No description provided for @openRouter2.
  ///
  /// In de, this message translates to:
  /// **'Anmelden oder ein Konto anlegen und den Zugriff für die App erlauben. Guthaben kaufen ist nicht nötig.'**
  String get openRouter2;

  /// No description provided for @openRouter3.
  ///
  /// In de, this message translates to:
  /// **'Zur App zurückkehren. Der Schlüssel kommt automatisch.'**
  String get openRouter3;

  /// No description provided for @openRouterLogin.
  ///
  /// In de, this message translates to:
  /// **'Bei OpenRouter anmelden'**
  String get openRouterLogin;

  /// No description provided for @openRouterManual.
  ///
  /// In de, this message translates to:
  /// **'Klappt nicht? Mit Code anmelden'**
  String get openRouterManual;

  /// No description provided for @openRouterCode.
  ///
  /// In de, this message translates to:
  /// **'Code von OpenRouter'**
  String get openRouterCode;

  /// No description provided for @openRouterUseCode.
  ///
  /// In de, this message translates to:
  /// **'Code verwenden'**
  String get openRouterUseCode;

  /// No description provided for @openRouterWaiting.
  ///
  /// In de, this message translates to:
  /// **'Warte auf die Anmeldung im Browser …'**
  String get openRouterWaiting;

  /// No description provided for @openRouterDone.
  ///
  /// In de, this message translates to:
  /// **'Anmeldung erledigt. Bitte dieses Fenster schließen und zur App zurückkehren.'**
  String get openRouterDone;

  /// No description provided for @openRouterConnected.
  ///
  /// In de, this message translates to:
  /// **'Mit OpenRouter verbunden, KI ist eingeschaltet.'**
  String get openRouterConnected;

  /// No description provided for @openRouterFailed.
  ///
  /// In de, this message translates to:
  /// **'Die Anmeldung hat nicht geklappt ({message}). Der Code gilt nur einmal und 10 Minuten. Bitte erneut versuchen.'**
  String openRouterFailed(String message);

  /// No description provided for @openRouterNoBrowser.
  ///
  /// In de, this message translates to:
  /// **'Der Browser ließ sich nicht öffnen. Bitte erneut versuchen.'**
  String get openRouterNoBrowser;

  /// No description provided for @aiConsentTextOpenRouter.
  ///
  /// In de, this message translates to:
  /// **'Bei eingeschalteter KI-Erkennung wird jedes Regalfoto (verkleinert) an OpenRouter gesendet und von dort an den Betreiber des KI-Modells weitergegeben. Die App nutzt kostenlose Modelle. Welcher Betreiber antwortet, kann wechseln, und Betreiber kostenloser Modelle können Fotos speichern und zum Training verwenden. In deinen OpenRouter-Einstellungen unter „Privacy“ kannst du das einschränken; dann sind manche kostenlosen Modelle nicht verfügbar.'**
  String get aiConsentTextOpenRouter;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
