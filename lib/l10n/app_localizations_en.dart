// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get collection => 'Collection';

  @override
  String get scanShelf => 'Scan shelf';

  @override
  String get takePhoto => 'Take photo';

  @override
  String get pickFromGallery => 'Choose from gallery';

  @override
  String get settings => 'Settings';

  @override
  String get about => 'About';

  @override
  String get search => 'Search';

  @override
  String get searchCollection => 'Search collection';

  @override
  String get emptyCollection =>
      'No movies yet. Take a photo of your shelf or add titles manually.';

  @override
  String get noResults => 'No matches for these filters.';

  @override
  String get filter => 'Filter';

  @override
  String get sort => 'Sort';

  @override
  String get sortTitle => 'Title';

  @override
  String get sortYear => 'Year';

  @override
  String get sortAdded => 'Date added';

  @override
  String get sortRating => 'My rating';

  @override
  String get descending => 'Descending';

  @override
  String get all => 'All';

  @override
  String get format => 'Format';

  @override
  String get genre => 'Genre';

  @override
  String get watched => 'Watched';

  @override
  String get notWatched => 'Not watched';

  @override
  String get movie => 'Movie';

  @override
  String get tvShow => 'TV show';

  @override
  String get type => 'Type';

  @override
  String get resetFilters => 'Reset filters';

  @override
  String get gridView => 'Grid view';

  @override
  String get listView => 'List view';

  @override
  String countSummary(int total, int dvd, int bluray, int uhd) {
    return '$total titles · DVD $dvd · Blu-ray $bluray · UHD $uhd';
  }

  @override
  String get formatDvd => 'DVD';

  @override
  String get formatBluray => 'Blu-ray';

  @override
  String get formatUhd => '4K UHD';

  @override
  String get recognizing => 'Recognizing text …';

  @override
  String get preparingImage => 'Preparing photo …';

  @override
  String ocrPass(int n) {
    return 'Text recognition $n of 3 …';
  }

  @override
  String searchingTitles(int done, int total) {
    return 'Searching titles $done of $total …';
  }

  @override
  String scanSummary(int green, int yellow, int red, int grey) {
    return '$green sure · $yellow unsure · $red not found · $grey cut off';
  }

  @override
  String acceptAllGreen(int n) {
    return 'Add all green ($n)';
  }

  @override
  String get addMissingSpine => 'Add missing case';

  @override
  String get drawSpineHint => 'Drag a frame around the case.';

  @override
  String get manualSearch => 'Search manually';

  @override
  String get manualSearchHint => 'Enter title';

  @override
  String get recognizedText => 'Recognized text';

  @override
  String get noTextRecognized => 'No text recognized';

  @override
  String get suggestions => 'Suggestions';

  @override
  String get accept => 'Add';

  @override
  String get accepted => 'Added';

  @override
  String get cutOffHint =>
      'This case is cut off at the edge of the photo. Please take a new photo.';

  @override
  String get noMatchHint => 'No matching title found.';

  @override
  String addedCount(int created, int merged, int unchanged) {
    return '$created new, $merged format added, $unchanged already present';
  }

  @override
  String get noTmdbKey =>
      'No TMDB key set. Titles cannot be searched without a key.';

  @override
  String get openSettings => 'Open settings';

  @override
  String error(String message) {
    return 'Error: $message';
  }

  @override
  String get retry => 'Retry';

  @override
  String get noSpinesFound => 'No case with text was found in the photo.';

  @override
  String get overview => 'Overview';

  @override
  String get cast => 'Cast';

  @override
  String get director => 'Director';

  @override
  String get creator => 'Created by';

  @override
  String runtimeMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String seasons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seasons',
      one: '1 season',
    );
    return '$_temp0';
  }

  @override
  String tmdbRating(String rating) {
    return 'TMDB $rating';
  }

  @override
  String get watchTrailer => 'Watch trailer';

  @override
  String get myData => 'My details';

  @override
  String get formats => 'Formats';

  @override
  String get edition => 'Edition';

  @override
  String get steelbook => 'Steelbook';

  @override
  String get mediabook => 'Mediabook';

  @override
  String get boxset => 'Box set';

  @override
  String get myRating => 'My rating';

  @override
  String get noRating => 'None';

  @override
  String get location => 'Shelf / location';

  @override
  String get notes => 'Notes';

  @override
  String addedOn(String date) {
    return 'Added on $date';
  }

  @override
  String lastUpdated(String date) {
    return 'Data from $date';
  }

  @override
  String get refreshData => 'Refresh data';

  @override
  String get delete => 'Delete';

  @override
  String deleteConfirm(String title) {
    return 'Delete “$title” from the collection?';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'Same as device';

  @override
  String get german => 'German';

  @override
  String get english => 'English';

  @override
  String get reloadDataQuestion => 'Reload movie data in the new language?';

  @override
  String reloading(int done, int total) {
    return 'Reloading movie data: $done of $total';
  }

  @override
  String reloadDone(int n) {
    return '$n entries updated';
  }

  @override
  String greenThreshold(String value) {
    return 'Threshold for sure matches: $value';
  }

  @override
  String get tmdbKey => 'Own TMDB key';

  @override
  String get tmdbKeyHelp =>
      'API key (v3) or read access token (v4). Stored encrypted on the device.';

  @override
  String get tmdbKeyFromBuild =>
      'A key from the build is present. Your own key replaces it.';

  @override
  String get tmdbAttribution =>
      'This product uses the TMDB API but is not endorsed or certified by TMDB.';

  @override
  String get aboutText =>
      'Catalog your movie and TV collection by photographing your shelf. All data stays on your device. No accounts, no ads. See “Privacy” for the services used.';

  @override
  String get dataSources => 'Data sources';

  @override
  String get textRecognitionInfo =>
      'Text recognition: Google ML Kit, on the device.';

  @override
  String version(String v) {
    return 'Version $v';
  }

  @override
  String get staleRefreshing => 'Refreshing older movie data …';

  @override
  String get zoomHint => 'Pinch to zoom. Tap a frame.';

  @override
  String get chooseFormat => 'Choose format';

  @override
  String searchFailed(String message) {
    return 'Search failed: $message';
  }

  @override
  String get unknown => 'unknown';

  @override
  String get imprint => 'Legal notice';

  @override
  String get imprintLegalBasis =>
      'Information according to § 5 DDG (German Digital Services Act)';

  @override
  String get country => 'Germany';

  @override
  String get contact => 'Contact';

  @override
  String email(String address) {
    return 'Email: $address';
  }

  @override
  String get imprintResponsibleTitle => 'Responsible for content';

  @override
  String imprintResponsible(String name) {
    return '$name, address as above';
  }

  @override
  String get imprintDataTitle => 'Movie data';

  @override
  String get imprintData =>
      'Titles, overviews, images and other movie data come from The Movie Database (TMDB). We do not guarantee their accuracy.';

  @override
  String get imprintLinksTitle => 'Liability for links';

  @override
  String get imprintLinks =>
      'The app contains links to third-party services, such as YouTube for trailers. We have no influence on their content; the respective provider is responsible for it.';

  @override
  String get imprintDisputeTitle => 'Consumer dispute resolution';

  @override
  String get imprintDispute =>
      'We are neither willing nor obliged to participate in dispute resolution proceedings before a consumer arbitration board.';

  @override
  String get imprintTranslationNote =>
      'Translation for convenience. The German version is legally binding.';

  @override
  String get privacy => 'Privacy';

  @override
  String get privacyIntro =>
      'Your collection, photos and settings are stored only on this device. There are no accounts, no ads and no cloud. The following services are used:';

  @override
  String get privacyMlkitTitle => 'Text recognition (Google ML Kit)';

  @override
  String get privacyMlkit =>
      'Recognizing the text on your photos happens entirely on the device; photos and recognized text are not sent to Google. However, ML Kit sends usage and diagnostic data to Google: device manufacturer and model, Android version, app name and version, performance metrics (e.g. duration) and a per-installation identifier that, according to Google, is not intended to uniquely identify you or your device. Google uses this data to improve ML Kit and to detect abuse. This cannot be turned off.';

  @override
  String get privacyTmdbTitle => 'Movie data (TMDB)';

  @override
  String get privacyTmdb =>
      'To search for titles, the recognized or entered search terms are sent to The Movie Database (TMDB); posters and images are loaded from TMDB. In doing so, TMDB technically receives your IP address. TMDB\'s privacy policy applies.';

  @override
  String get privacyYoutubeTitle => 'Trailers (YouTube)';

  @override
  String get privacyYoutube =>
      '“Watch trailer” opens YouTube in the YouTube app or browser. Only then do Google/YouTube\'s privacy terms apply.';

  @override
  String get privacyKeyTitle => 'API key';

  @override
  String get privacyKey =>
      'A TMDB key you enter yourself is stored encrypted on the device and only sent to TMDB.';

  @override
  String get privacyLinks => 'More information';

  @override
  String get aiRecognizing => 'AI is recognizing the cases …';

  @override
  String get refiningFrames => 'Refining frames …';

  @override
  String aiFailed(String message) {
    return 'AI recognition failed ($message). Using ML Kit instead.';
  }

  @override
  String get aiSection => 'AI recognition';

  @override
  String get aiEnable => 'Use AI recognition';

  @override
  String get aiExplain =>
      'With your own free Google Gemini key the app recognizes cases much more reliably and faster. Without a key the app works on the device only (ML Kit).';

  @override
  String get aiGetKey => 'Get a key from Google';

  @override
  String get aiGetKeyHelp =>
      'Sign in with your Google account → “Create API key” → copy the key and paste it here.';

  @override
  String get aiKey => 'AI key';

  @override
  String get aiModel => 'Model';

  @override
  String get aiBaseUrl => 'API address';

  @override
  String get aiAdvanced => 'Advanced (other provider)';

  @override
  String get aiTest => 'Test connection';

  @override
  String get aiTestOk => 'Connection works.';

  @override
  String get aiConsentTitle => 'Send photos to Google?';

  @override
  String get aiConsentText =>
      'With AI recognition on, every shelf photo (downscaled) is sent to Google Gemini to read the titles. According to Google, photos are not used for training in the EU but are stored temporarily to detect abuse. Google\'s privacy policy applies. Note: Google requires the paid tier for EU users when an app provides the API.';

  @override
  String get aiConsentAccept => 'Agree';

  @override
  String get privacyAiTitle => 'AI recognition (optional)';

  @override
  String get privacyAi =>
      'Only if you turn on AI recognition with your own key: every shelf photo is sent, downscaled, to Google Gemini (or the configured provider). According to Google, content from EU use is not used for training but is stored temporarily to detect abuse. With OpenRouter, photos go via OpenRouter to the respective model operator, who may store them and use them for training with free models.';

  @override
  String get aiNoKey =>
      'Please paste your Gemini key into the “AI key” field first.';

  @override
  String get tmdbTestOk => 'TMDB key works.';

  @override
  String get modeAi => 'AI recognition';

  @override
  String get modeOnDevice => 'On-device recognition';

  @override
  String get aiRetry => 'Retry with AI';

  @override
  String get history => 'Scan history';

  @override
  String get historyEmpty =>
      'No scans yet. After each scan you\'ll find the photo and result here.';

  @override
  String get historyDeleteConfirm =>
      'Delete this scan and its photo? Movies already added stay in your collection.';

  @override
  String historyAccepted(int n) {
    return '$n added';
  }

  @override
  String get saveCameraPhotos => 'Save camera photos to gallery';

  @override
  String get saveCameraPhotosHelp =>
      'Photos you take in the app are also saved to the “DiscScanner” album.';

  @override
  String galleryFailed(String message) {
    return 'Could not save photo to gallery: $message';
  }

  @override
  String get dataSection => 'Back up data';

  @override
  String get dataSectionHelp =>
      'Save e.g. to Google Drive via the share menu. Photos from the scan history are not included.';

  @override
  String get exportCsv => 'Export as table (CSV)';

  @override
  String get exportCsvHelp => 'For Excel or Google Sheets';

  @override
  String get backupCreate => 'Create backup';

  @override
  String get backupCreateHelp => 'All movies with your details as a file';

  @override
  String get backupRestore => 'Restore backup';

  @override
  String get backupRestoreHelp => 'Pick a backup file and restore it';

  @override
  String get exportEmpty => 'The collection is still empty.';

  @override
  String get restoreTitle => 'Restore backup';

  @override
  String restoreQuestion(int n) {
    return 'The backup contains $n titles. Merge: existing titles stay, missing ones are added, your details from the backup are added. Replace: the collection is emptied first.';
  }

  @override
  String get restoreMerge => 'Merge';

  @override
  String get restoreReplace => 'Replace';

  @override
  String get restoreReplaceConfirm =>
      'Really replace the whole collection with the backup? Titles not in the backup will be lost.';

  @override
  String restoreDone(int created, int updated) {
    return '$created new, $updated updated';
  }

  @override
  String imprintOwner(String name) {
    return 'Owner: $name';
  }

  @override
  String get duplicateHint =>
      'This title was recognized more than once on the photo. Please check whether it is a different part.';

  @override
  String get backupNotValid => 'This file is not a DiscScanner backup.';

  @override
  String get backupNewer =>
      'This backup was made with a newer app version. Please update the app.';

  @override
  String get backupUnreadable =>
      'The backup contains no readable titles. Your collection is unchanged.';

  @override
  String backupSkipped(int n) {
    return 'Warning: $n entries in the backup are unreadable and missing.';
  }

  @override
  String get addManually => 'Add title manually';

  @override
  String get addTitles => 'Add';

  @override
  String get aiOff => 'AI is turned off';

  @override
  String get aiKeyMissing => 'AI key missing';

  @override
  String get aiNothingFound => 'no spines recognized';

  @override
  String get setupOpen => 'Guided setup';

  @override
  String get setupOpenHint => 'Connect TMDB and AI step by step';

  @override
  String setupStep(int n, int total) {
    return 'Step $n of $total';
  }

  @override
  String get setupTmdbTitle => 'Connect movie data';

  @override
  String get setupTmdbIntro =>
      'Titles, posters and descriptions come from the movie database TMDB. You need a free TMDB account and your own key. Without a key the app cannot find any titles.';

  @override
  String get setupTmdb1 =>
      'Create a free TMDB account and confirm your email. If you already have one, go to 2.';

  @override
  String get setupTmdb2 =>
      'Tap “Open key page”, sign in and request a key for personal use (Developer, non-commercial).';

  @override
  String get setupTmdb3 =>
      'Fill in the form. Use: personal. Name: DiscScanner. Description: manage my private movie collection. If a URL is required, tap “Copy URL for the form” and paste it.';

  @override
  String get setupTmdb4 =>
      'Copy the API key or the longer Read Access Token (either one works) and paste it below. TMDB may use slightly different labels.';

  @override
  String get setupTmdbSignup => 'Create account';

  @override
  String get setupTmdbKeyPage => 'Open key page';

  @override
  String get setupCopyUrl => 'Copy URL for the form';

  @override
  String get setupCopied => 'Copied.';

  @override
  String get paste => 'Paste';

  @override
  String get setupCheck => 'Check and continue';

  @override
  String get setupLater => 'Set up later';

  @override
  String get setupNext => 'Continue without changes';

  @override
  String get setupAiTitle => 'Connect AI recognition';

  @override
  String get setupAiIntro =>
      'Optional but recommended: with AI the app recognizes far more titles. You need your own key from an AI provider.';

  @override
  String get setupGemini => 'Google Gemini (recommended)';

  @override
  String get setupGeminiHint =>
      'Tested with this app, free to start with a Google account';

  @override
  String get setupOther => 'Other provider';

  @override
  String get setupOtherHint =>
      'With an OpenAI-compatible API and a model that can read images. Not tested, costs depend on the provider.';

  @override
  String get setupGemini1 =>
      'Tap the button below and sign in with your Google account.';

  @override
  String get setupGemini2 => 'Create an API key there and copy it.';

  @override
  String get setupGemini3 => 'Come back here and paste the key below.';

  @override
  String get setupCheckAi => 'Check and turn on AI';

  @override
  String get setupWithoutAi => 'Finish without changes';

  @override
  String get setupKeyRejected =>
      'The key was rejected. Please copy it completely and paste it again.';

  @override
  String get setupNoConnection =>
      'No connection. Please check your internet and try again.';

  @override
  String get setupOtherMissing =>
      'Please enter the provider\'s address (starting with https://) and model.';

  @override
  String aiConsentTitleOther(String host) {
    return 'Send photos to $host?';
  }

  @override
  String aiConsentTextOther(String host) {
    return 'When AI recognition is on, every shelf photo (reduced in size) is sent to $host to read the titles. Whether the provider stores photos, uses them for training or charges money is stated in its terms. Please check there.';
  }

  @override
  String get openRouterHint =>
      'Sign in instead of copying a key, free models (50 requests per day). Recognition not measured yet.';

  @override
  String get openRouter1 => 'Tap “Sign in with OpenRouter”. The browser opens.';

  @override
  String get openRouter2 =>
      'Sign in or create an account and allow access for the app. You do not need to buy credits.';

  @override
  String get openRouter3 => 'Return to the app. The key arrives automatically.';

  @override
  String get openRouterLogin => 'Sign in with OpenRouter';

  @override
  String get openRouterManual => 'Not working? Sign in with a code';

  @override
  String get openRouterCode => 'Code from OpenRouter';

  @override
  String get openRouterUseCode => 'Use code';

  @override
  String get openRouterWaiting => 'Waiting for sign-in in the browser …';

  @override
  String get openRouterDone =>
      'Signed in. Please close this window and return to the app.';

  @override
  String get openRouterConnected => 'Connected to OpenRouter, AI is turned on.';

  @override
  String openRouterFailed(String message) {
    return 'Sign-in failed ($message). The code works once and for 10 minutes. Please try again.';
  }

  @override
  String get openRouterNoBrowser =>
      'The browser could not be opened. Please try again.';

  @override
  String get aiConsentTextOpenRouter =>
      'When AI recognition is on, every shelf photo (reduced in size) is sent to OpenRouter and passed on to the operator of the AI model. The app uses free models. The operator can change, and operators of free models may store photos and use them for training. You can restrict this in your OpenRouter settings under “Privacy”; some free models will then be unavailable.';
}
