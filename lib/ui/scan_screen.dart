import 'dart:io';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../data/collection_repository.dart';
import '../metadata/metadata_provider.dart';
import '../config/app_config.dart';
import '../recognition/ai_recognizer.dart';
import '../recognition/blocklist.dart';
import '../data/database.dart';
import '../data/scan_history_writer.dart';
import '../l10n/app_localizations.dart';
import '../recognition/format_detector.dart';
import '../recognition/scan_record_codec.dart';
import '../recognition/text_utils.dart';
import '../recognition/matcher.dart';
import '../recognition/models.dart';
import '../recognition/ocr_service.dart';
import '../recognition/spine_grouper.dart';
import '../recognition/spine_matcher.dart';
import '../services/app_services.dart';
import 'common.dart';
import 'manual_search_sheet.dart';
import 'settings_screen.dart';
import 'setup_screen.dart';

/// Zeigt das Foto mit farbigen Rahmen um die erkannten Hüllen.
class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key, required Uint8List this.imageBytes, this.ocr, this.ai}) : record = null;

  /// Gespeicherten Scan aus dem Verlauf öffnen (ohne neue Erkennung).
  const ScanScreen.fromHistory({super.key, required ScanRecord this.record})
      : imageBytes = null,
        ocr = null,
        ai = null;

  /// Nur für Tests: Erkennung ersetzen.
  final OcrService? ocr;
  final AiRecognizer? ai;

  final Uint8List? imageBytes;
  final ScanRecord? record;

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final _services = AppServices.instance;
  late final OcrService _ocr;

  String? _progress;
  String? _error;
  String? _aiError;
  bool _usedAi = false;
  PreparedImage? _prepared;
  List<SpineResult> _results = [];
  bool _drawMode = false;
  Offset? _dragStart;
  Rect? _dragRect;

  /// Anzeige: Fotopfad und Maße (aus der Vorbereitung oder dem Verlauf).
  String? _photoPath;
  int _imgW = 0, _imgH = 0;

  /// Eintrag im Scan-Verlauf.
  late final ScanHistoryWriter _history;

  /// ML-Kit-Ergebnis; bleibt für „Erneut mit KI versuchen“ erhalten.
  Future<OcrResult>? _lines;
  bool _accepting = false;

  Future<void> _saveHistory() async {
    final path = _photoPath;
    if (path == null || _results.isEmpty) return;
    await _history.save(
        photoPath: path, width: _imgW, height: _imgH, usedAi: _usedAi, resultsJson: encodeResults(_results));
  }

  /// Erster Fehler der Titelsuche (z. B. ungültiger TMDB-Schlüssel).
  String? get _searchError {
    for (final r in _results) {
      if (r.error != null) return r.error;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    // Hier anlegen: beim Aufräumen nach dem Verlassen gibt es `widget` nicht mehr.
    _ocr = widget.ocr ?? OcrService();
    _history = ScanHistoryWriter(_services.history, recordId: widget.record?.id);
    final rec = widget.record;
    if (rec != null) {
      _photoPath = rec.photoPath;
      _imgW = rec.width;
      _imgH = rec.height;
      _usedAi = rec.usedAi;
      _results = decodeResults(rec.resultsJson);
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _run());
  }

  @override
  void dispose() {
    _cleanUp(_prepared, _lines);
    super.dispose();
  }

  /// Aufräumen, sobald laufende Arbeiten fertig sind: Hilfsbilder löschen und
  /// das Foto, falls es nicht im Verlauf gelandet ist.
  Future<void> _cleanUp(PreparedImage? prepared, Future<OcrResult>? lines) async {
    try {
      await lines;
    } on Object {
      // Ergebnis wird nicht mehr gebraucht.
    }
    await _ocr.dispose();
    if (prepared == null) return;
    await prepared.deleteTemporary();
    if (!await _history.hasRecord) {
      final photo = File(prepared.path);
      if (await photo.exists()) await photo.delete();
    }
  }

  Future<OcrResult> _readLines(PreparedImage prepared) {
    final l10n = context.l10n;
    final running = _lines ??= _ocr.readLines(prepared, onStep: (step) {
      if (!mounted || _results.isNotEmpty || _services.settings.aiActive) return;
      setState(() => _progress = l10n.ocrPass(step == 'ocr' ? 1 : 2));
    });
    // Fehler werden dort behandelt, wo auf das Ergebnis gewartet wird.
    running.ignore();
    return running;
  }

  Future<void> _run() async {
    final l10n = context.l10n;
    setState(() {
      _error = null;
      _aiError = null;
      _progress = l10n.preparingImage;
    });
    try {
      final prepared = _prepared ?? await _ocr.prepare(widget.imageBytes!);
      if (!mounted) {
        await prepared.deleteTemporary();
        await File(prepared.path).delete();
        return;
      }
      setState(() {
        _prepared = prepared;
        _photoPath = prepared.path;
        _imgW = prepared.width;
        _imgH = prepared.height;
      });
      _readLines(prepared);
      if (await _tryAi(prepared) || !mounted) return;
      await _runOnDevice(prepared);
    } on Exception catch (e) {
      _lines = null; // beim nächsten Versuch neu lesen
      if (mounted) {
        setState(() {
          _error = '$e';
          _progress = null;
        });
      }
    }
  }

  /// KI-Erkennung. Gibt false zurück, wenn sie aus ist oder nichts geliefert
  /// hat; vorhandene Ergebnisse bleiben dann unverändert.
  Future<bool> _tryAi(PreparedImage prepared) async {
    final settings = _services.settings;
    if (!settings.aiActive || !_services.metadata.isConfigured) return false;
    final l10n = context.l10n;
    final cfg = settings.recognitionConfig;
    setState(() => _progress = l10n.aiRecognizing);
    final List<AiSpine> ai;
    try {
      ai = await (widget.ai ?? settings.aiRecognizer()).recognize(prepared.aiJpeg,
          width: prepared.width.toDouble(), height: prepared.height.toDouble());
    } on Exception catch (e) {
      if (mounted) setState(() => _aiError = '$e');
      return false;
    }
    if (!mounted) return false;
    if (ai.isEmpty) {
      setState(() => _aiError = l10n.aiNothingFound);
      return false;
    }
    final results = await _matchAi(ai, cfg);
    if (!mounted) return true;
    setState(() {
      _results = carryOver(_results, results);
      _usedAi = true;
      _progress = l10n.refiningFrames;
    });
    await _saveHistory(); // schon jetzt, damit beim Verlassen nichts fehlt
    // Rahmen auf die genaueren ML-Kit-Rahmen einrasten.
    try {
      final ocr = await _readLines(prepared);
      final spines = groupSpines(ocr.lines,
          imageWidth: ocr.width, imageHeight: ocr.height, cfg: cfg);
      final snap = snapToOcrSpines(ai, spines);
      final trimmed = trimUnsnapped(ai, spines, snap);
      for (var i = 0; i < snap.length && i < results.length; i++) {
        if (snap[i] >= 0) {
          results[i].box = spines[snap[i]].box;
          results[i].polygon = spines[snap[i]].polygon;
        } else if (trimmed[i] != null) {
          results[i].box = trimmed[i]!;
          results[i].polygon = trimmed[i]!.corners;
        }
      }
    } on Exception {
      _lines = null; // ungefähre KI-Rahmen behalten
    }
    if (mounted) setState(() => _progress = null);
    await _saveHistory();
    return true;
  }

  /// Erkennung auf dem Gerät (ohne KI oder nach einem KI-Fehler).
  Future<void> _runOnDevice(PreparedImage prepared) async {
    final l10n = context.l10n;
    final settings = _services.settings;
    final cfg = settings.recognitionConfig;
    setState(() => _progress = l10n.ocrPass(2));
    final lines = await _readLines(prepared);
    if (!mounted) return;
    setState(() => _progress = l10n.ocrPass(3));
    final ocr = await _ocr.recheck(lines);
    if (!mounted) return;
    final spines = groupSpines(ocr.lines,
        imageWidth: ocr.width, imageHeight: ocr.height, cfg: cfg);
    final List<SpineResult> results;
    if (_services.metadata.isConfigured) {
      results = await SpineMatcher(_services.metadata, cfg: cfg).matchAll(
        spines,
        language: settings.metadataLanguage,
        onProgress: (d, t) {
          if (mounted) setState(() => _progress = l10n.searchingTitles(d, t));
        },
      );
    } else {
      results = [
        for (final s in spines)
          SpineResult(
            box: s.box,
            polygon: s.polygon,
            rawText: s.rawText,
            cleanedText: s.cleanedText,
            format: s.format,
            status: s.cutOff ? MatchStatus.grey : MatchStatus.red,
            candidates: const [],
          ),
      ];
    }
    if (!mounted) return;
    setState(() {
      _results = carryOver(_results, results);
      _progress = null;
    });
    await _saveHistory();
  }

  /// Nur die KI wiederholen; das Geräte-Ergebnis bleibt, falls sie wieder
  /// nicht antwortet.
  Future<void> _retryAi() async {
    final prepared = _prepared;
    if (prepared == null) return;
    setState(() => _aiError = null);
    try {
      await _tryAi(prepared);
    } finally {
      if (mounted) setState(() => _progress = null);
    }
  }

  /// Sucht die KI-Titel bei TMDB.
  Future<List<SpineResult>> _matchAi(List<AiSpine> ai, RecognitionConfig cfg) async {
    final l10n = context.l10n;
    final spines = [
      for (final a in ai)
        Spine(
          box: a.box ?? const Box(0, 0, 0, 0),
          polygon: (a.box ?? const Box(0, 0, 0, 0)).corners,
          lines: [OcrLine(text: a.title, box: a.box ?? const Box(0, 0, 0, 0), rotation: ScanRotation.none)],
          cleanedLines: [cleanLine(a.title) ?? normalize(a.title)],
          format: a.format,
          cutOff: a.cutOff,
        ),
    ];
    final results = await SpineMatcher(_services.metadata, cfg: cfg).matchAll(
      spines,
      language: _services.settings.metadataLanguage,
      onProgress: (d, t) {
        if (mounted) setState(() => _progress = l10n.searchingTitles(d, t));
      },
    );
    for (final r in results) {
      r.fromAi = true;
    }
    return results;
  }

  Future<AddOutcome?> _accept(SpineResult r, SearchHit hit, Set<DiscFormat> formats) async {
    try {
      final details = await _services.metadata.details(hit.id, hit.type,
          language: _services.settings.metadataLanguage);
      final (outcome, _) = await _services.repository.addOrMerge(
        details,
        formats: formats,
        scanPhotoPath: _photoPath,
      );
      r.chosen = hit;
      r.accepted = true;
      r.status = MatchStatus.green;
      if (mounted) setState(() {}); // läuft auch nach dem Verlassen weiter
      await _saveHistory();
      return outcome;
    } on Exception catch (e) {
      if (mounted) showSnack(context, context.l10n.error('$e'));
      return null;
    }
  }

  Set<DiscFormat> _defaultFormats(SpineResult r) => {r.format ?? DiscFormat.bluray};

  Future<void> _acceptAllGreen() async {
    if (_accepting) return;
    setState(() => _accepting = true);
    var created = 0, merged = 0, unchanged = 0;
    final greens = _results
        .where((r) => r.status == MatchStatus.green && !r.accepted && r.best != null)
        .toList();
    for (final r in greens) {
      final o = await _accept(r, r.best!, _defaultFormats(r));
      switch (o) {
        case AddOutcome.created:
          created++;
        case AddOutcome.merged:
          merged++;
        case AddOutcome.unchanged:
          unchanged++;
        case null:
          break;
      }
    }
    if (!mounted) return;
    setState(() => _accepting = false);
    showSnack(context, context.l10n.addedCount(created, merged, unchanged));
  }

  Future<void> _openSpine(SpineResult r) async {
    final hit = await showModalBottomSheet<(SearchHit, Set<DiscFormat>)>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _SpineSheet(result: r, initialFormats: _defaultFormats(r)),
    );
    if (hit != null && mounted) {
      final o = await _accept(r, hit.$1, hit.$2);
      if (o != null && mounted) {
        showSnack(context, context.l10n.addedCount(
            o == AddOutcome.created ? 1 : 0,
            o == AddOutcome.merged ? 1 : 0,
            o == AddOutcome.unchanged ? 1 : 0));
      }
    }
  }

  Future<void> _finishDraw(double scale) async {
    final rect = _dragRect;
    setState(() {
      _drawMode = false;
      _dragRect = null;
      _dragStart = null;
    });
    final hit = await showManualSearch(context);
    if (hit == null || !mounted) return;
    if (rect == null || rect.width < 8 || rect.height < 8) {
      // Nur angetippt: ohne Rahmen direkt suchen und übernehmen.
      final r = SpineResult(
        box: const Box(0, 0, 0, 0),
        rawText: '',
        cleanedText: '',
        format: null,
        status: MatchStatus.green,
        candidates: [ScoredHit(hit, 1)],
        manual: true,
      );
      await _openSpine(r);
      return;
    }
    final box = Box(rect.left / scale, rect.top / scale, rect.right / scale, rect.bottom / scale);
    final r = SpineResult(
      box: box,
      rawText: '',
      cleanedText: '',
      format: null,
      status: MatchStatus.green,
      candidates: [ScoredHit(hit, 1)],
      manual: true,
    );
    setState(() => _results.add(r));
    await _openSpine(r);
  }

  /// Woher das Ergebnis stammt – und warum die KI nicht dabei war.
  String _modeLabel(AppLocalizations l10n) {
    if (_usedAi) return l10n.modeAi;
    final s = _services.settings;
    if (widget.record != null || s.aiActive) return l10n.modeOnDevice;
    return '${l10n.modeOnDevice} (${s.aiEnabled ? l10n.aiKeyMissing : l10n.aiOff})';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final counts = {for (final s in MatchStatus.values) s: _results.where((r) => r.status == s).length};
    final greenOpen = _results
        .where((r) => r.status == MatchStatus.green && !r.accepted)
        .length;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.scanShelf),
        actions: [
          IconButton(
            tooltip: l10n.addMissingSpine,
            icon: Icon(_drawMode ? Icons.close : Icons.crop_free),
            onPressed: _photoPath == null ? null : () => setState(() => _drawMode = !_drawMode),
          ),
        ],
      ),
      body: Column(
        children: [
          if (!_services.metadata.isConfigured)
            MaterialBanner(
              content: Text(l10n.noTmdbKey),
              actions: [
                TextButton(
                  onPressed: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const SetupScreen())),
                  child: Text(l10n.setupOpen),
                ),
              ],
            ),
          if (_aiError != null)
            MaterialBanner(
              content: Text(l10n.aiFailed(_aiError!)),
              actions: [
                TextButton(
                  onPressed: _progress != null ? null : _retryAi,
                  child: Text(l10n.aiRetry),
                ),
                TextButton(
                  onPressed: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const SettingsScreen())),
                  child: Text(l10n.openSettings),
                ),
              ],
            ),
          if (_progress == null && _searchError != null)
            MaterialBanner(
              content: Text(l10n.searchFailed(_searchError!)),
              actions: [
                TextButton(
                  onPressed: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const SettingsScreen())),
                  child: Text(l10n.openSettings),
                ),
              ],
            ),
          if (_progress != null) ...[
            const LinearProgressIndicator(),
            Padding(padding: const EdgeInsets.all(8), child: Text(_progress!)),
          ],
          if (_error != null)
            ListTile(
              leading: const Icon(Icons.error_outline),
              title: Text(l10n.error(_error!)),
              trailing: TextButton(onPressed: _run, child: Text(l10n.retry)),
            ),
          if (_photoPath != null && _progress == null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Text(
                _drawMode
                    ? l10n.drawSpineHint
                    : _results.isEmpty
                        ? l10n.noSpinesFound
                        : '${_modeLabel(l10n)} · ${l10n.scanSummary(counts[MatchStatus.green]!, counts[MatchStatus.yellow]!, counts[MatchStatus.red]!, counts[MatchStatus.grey]!)}\n${l10n.zoomHint}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          Expanded(child: _buildImage()),
        ],
      ),
      bottomNavigationBar: _photoPath == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        icon: const Icon(Icons.done_all),
                        label: Text(l10n.acceptAllGreen(greenOpen)),
                        onPressed: greenOpen == 0 || _accepting ? null : _acceptAllGreen,
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildImage() {
    final path = _photoPath;
    if (path == null) {
      final bytes = widget.imageBytes;
      return bytes == null
          ? const SizedBox.shrink()
          : Center(child: Image.memory(bytes, fit: BoxFit.contain, cacheWidth: 1200));
    }
    return LayoutBuilder(builder: (context, constraints) {
      final iw = _imgW.toDouble(), ih = _imgH.toDouble();
      final scale = (constraints.maxWidth / iw) < (constraints.maxHeight / ih)
          ? constraints.maxWidth / iw
          : constraints.maxHeight / ih;
      final w = iw * scale, h = ih * scale;
      Widget content = SizedBox(
        width: w,
        height: h,
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.file(File(path), fit: BoxFit.fill, cacheWidth: 3000),
            ),
            Positioned.fill(
              child: CustomPaint(
                painter: _BoxPainter(_results, scale, _dragRect),
              ),
            ),
          ],
        ),
      );
      if (_drawMode) {
        content = GestureDetector(
          onPanStart: (d) => setState(() {
            _dragStart = d.localPosition;
            _dragRect = Rect.fromPoints(d.localPosition, d.localPosition);
          }),
          onPanUpdate: (d) => setState(() {
            _dragRect = Rect.fromPoints(_dragStart!, d.localPosition);
          }),
          onPanEnd: (_) => _finishDraw(scale),
          child: content,
        );
      } else {
        content = GestureDetector(
          onTapUp: (d) {
            final p = d.localPosition / scale;
            for (final r in _results.reversed) {
              if (pointInPolygon(Pt(p.dx, p.dy), r.polygon)) {
                _openSpine(r);
                return;
              }
            }
          },
          child: content,
        );
      }
      return InteractiveViewer(
        maxScale: 10,
        panEnabled: !_drawMode,
        scaleEnabled: !_drawMode,
        child: Center(child: content),
      );
    });
  }
}

class _BoxPainter extends CustomPainter {
  _BoxPainter(this.results, this.scale, this.dragRect);
  final List<SpineResult> results;
  final double scale;
  final Rect? dragRect;

  @override
  void paint(Canvas canvas, Size size) {
    for (final r in results) {
      if (r.polygon.length < 3) continue;
      final path = Path()
        ..addPolygon([for (final p in r.polygon) Offset(p.x * scale, p.y * scale)], true);
      final color = statusColor(r.status);
      if (r.accepted) {
        canvas.drawPath(path, Paint()..color = color.withValues(alpha: 0.35));
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = r.accepted ? 3 : 2,
      );
    }
    if (dragRect != null) {
      canvas.drawRect(
        dragRect!,
        Paint()
          ..color = Colors.blueAccent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  @override
  bool shouldRepaint(_BoxPainter old) => true;
}

/// Details zu einer Hülle: erkannter Text, Format, Vorschläge.
class _SpineSheet extends StatefulWidget {
  const _SpineSheet({required this.result, required this.initialFormats});
  final SpineResult result;
  final Set<DiscFormat> initialFormats;

  @override
  State<_SpineSheet> createState() => _SpineSheetState();
}

class _SpineSheetState extends State<_SpineSheet> {
  late final Set<DiscFormat> _formats = {...widget.initialFormats};

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = widget.result;
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(Icons.square, color: statusColor(r.status)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                r.accepted ? l10n.accepted : (r.best?.label ?? l10n.noMatchHint),
                style: theme.textTheme.titleMedium,
              ),
            ),
          ]),
          if (r.status == MatchStatus.grey) ...[
            const SizedBox(height: 8),
            Text(l10n.cutOffHint, style: TextStyle(color: theme.colorScheme.error)),
          ],
          if (r.duplicate && !r.accepted) ...[
            const SizedBox(height: 8),
            Text(l10n.duplicateHint, style: TextStyle(color: theme.colorScheme.error)),
          ],
          if (!r.manual) ...[
            const SizedBox(height: 12),
            Text(l10n.recognizedText, style: theme.textTheme.labelLarge),
            Text(r.rawText.isEmpty ? l10n.noTextRecognized : r.rawText),
          ],
          if (r.error != null) ...[
            const SizedBox(height: 8),
            Text(l10n.searchFailed(r.error!), style: TextStyle(color: theme.colorScheme.error)),
          ],
          const SizedBox(height: 12),
          Text(l10n.formats, style: theme.textTheme.labelLarge),
          Wrap(
            spacing: 8,
            children: [
              for (final f in DiscFormat.values)
                FilterChip(
                  label: Text(formatLabel(context, f)),
                  selected: _formats.contains(f),
                  onSelected: (v) => setState(() {
                    if (v) {
                      _formats.add(f);
                    } else if (_formats.length > 1) {
                      _formats.remove(f);
                    }
                  }),
                ),
            ],
          ),
          if (r.candidates.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(l10n.suggestions, style: theme.textTheme.labelLarge),
            for (final c in r.candidates)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Poster(url: c.hit.posterUrl, width: 40, height: 60),
                title: Text(c.hit.label),
                subtitle: Text(
                    '${c.hit.type == MediaType.tv ? l10n.tvShow : l10n.movie} · ${(c.score * 100).round()} %'),
                trailing: const Icon(Icons.add_circle_outline),
                onTap: () => Navigator.pop(context, (c.hit, _formats)),
              ),
          ],
          const SizedBox(height: 8),
          OutlinedButton.icon(
            icon: const Icon(Icons.search),
            label: Text(l10n.manualSearch),
            onPressed: () async {
              final hit = await showManualSearch(context, initial: r.cleanedText);
              if (hit != null && context.mounted) {
                Navigator.pop(context, (hit, _formats));
              }
            },
          ),
        ],
      ),
    );
  }
}
