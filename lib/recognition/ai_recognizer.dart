import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import 'format_detector.dart';
import 'matcher.dart';
import 'models.dart';

/// Eine von der KI erkannte Hülle.
class AiSpine {
  const AiSpine({required this.title, this.format, this.cutOff = false, this.box});

  final String title;
  final DiscFormat? format;
  final bool cutOff;

  /// Rahmen in Bildpixeln (ungefähr), falls die KI einen geliefert hat.
  final Box? box;
}

class AiException implements Exception {
  AiException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;
  @override
  String toString() => message;
}

/// KI-Erkennung über eine OpenAI-kompatible Schnittstelle.
///
/// Voreingestellt ist Google Gemini (`.../v1beta/openai`). Andere Dienste mit
/// demselben Anfrageformat lassen sich über [baseUrl] und [model] anschließen.
class AiRecognizer {
  AiRecognizer({
    required this.baseUrl,
    required this.model,
    required this.apiKey,
    http.Client? client,
  }) : _client = client ?? http.Client();

  static const defaultBaseUrl = 'https://generativelanguage.googleapis.com/v1beta/openai';
  static const defaultModel = 'gemini-3.5-flash-lite';
  static const keyUrl = 'https://aistudio.google.com/apikey';

  static bool isGemini(String baseUrl) =>
      Uri.tryParse(baseUrl.trim())?.host == Uri.parse(defaultBaseUrl).host;

  /// OpenRouter: kostenloses Modell, das Bilder liest (Modellliste 25.12.2026).
  /// Kostenlose Modelle wechseln – dann springt die Gratis-Auswahl ein.
  static const openRouterBaseUrl = 'https://openrouter.ai/api/v1';
  static const openRouterModel = 'google/gemma-4-31b-it:free';
  static const openRouterFallback = 'openrouter/free';

  static bool isOpenRouter(String baseUrl) => Uri.tryParse(baseUrl.trim())?.host == 'openrouter.ai';

  /// Ersatzmodell, wenn das eingestellte Modell überlastet ist (nur beim
  /// Standard-Anbieter Gemini; laut Preisliste 12/2026 im Gratis-Tarif).
  static const fallbackModel = 'gemini-3.6-flash';

  /// Wartezeiten zwischen Versuchen bei Überlastung (503/429/500).
  static const retryDelays = [Duration(seconds: 2), Duration(seconds: 5)];

  final String baseUrl;
  final String model;
  final String apiKey;
  final http.Client _client;

  static const prompt = '''
On the photo there are cases of movies or TV shows (Blu-ray, 4K UHD, DVD) on a shelf.
Read every visible case spine from left to right.
For each case give the title exactly as printed on the spine, including additions such as
"Kapitel 3", "Uprising", numbers, "Vol. 2" or subtitles. Actor names, studios, logos and
article numbers are not part of the title.
Return only JSON:
{"spines": [{"title": "...", "format": "UHD|BD|DVD|unknown", "cut_off": true/false, "box_2d": [ymin, xmin, ymax, xmax]}]}
cut_off = true if the case is cut off at the left or right edge of the photo.
box_2d encloses the whole spine, coordinates normalized to 0-1000.
If you cannot read a title, use "title": null.''';

  Uri get _endpoint {
    final b = baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;
    return Uri.parse('$b/chat/completions');
  }

  /// Prüft Schlüssel und Modell mit einer kurzen Textanfrage.
  Future<void> testConnection() async {
    await _post({
      'model': model,
      'max_tokens': 5,
      'messages': [
        {'role': 'user', 'content': 'Reply with OK.'},
      ],
    });
  }

  /// Erkennt die Hüllen auf einem (aufrecht gedrehten) JPEG. Bei Überlastung
  /// wird nach kurzer Pause erneut versucht und notfalls das Ersatzmodell
  /// genommen.
  Future<List<AiSpine>> recognize(Uint8List jpeg,
      {required double width, required double height, Duration Function(int attempt)? delay}) async {
    final models = [
      model,
      if (isGemini(baseUrl) && model != fallbackModel) fallbackModel,
      // Nur von einem kostenlosen Modell aus: nie unbemerkt Kosten erzeugen.
      if (isOpenRouter(baseUrl) && model.endsWith(':free')) openRouterFallback,
    ];
    AiException? last;
    for (final m in models) {
      for (var attempt = 0; attempt <= retryDelays.length; attempt++) {
        try {
          return await _recognizeOnce(jpeg, m, width: width, height: height);
        } on AiException catch (e) {
          last = e;
          final transient = e.statusCode == 503 || e.statusCode == 429 || e.statusCode == 500;
          // OpenRouter: Modell nicht mehr im Angebot → gleich das nächste.
          if (e.statusCode == 404 && isOpenRouter(baseUrl) && m != models.last) break;
          if (!transient) rethrow;
          if (attempt < retryDelays.length) {
            await Future<void>.delayed(delay?.call(attempt) ?? retryDelays[attempt]);
          }
        }
      }
    }
    throw last!;
  }

  Future<List<AiSpine>> _recognizeOnce(Uint8List jpeg, String model,
      {required double width, required double height}) async {
    final body = await _post({
      'model': model,
      'temperature': 0,
      // Die kostenlosen Gemma-Modelle kennen nur einfaches JSON.
      'response_format': isOpenRouter(baseUrl) ? {'type': 'json_object'} : {
        'type': 'json_schema',
        'json_schema': {
          'name': 'spines',
          'schema': {
            'type': 'object',
            'properties': {
              'spines': {
                'type': 'array',
                'items': {
                  'type': 'object',
                  'properties': {
                    'title': {'type': 'string', 'nullable': true},
                    'format': {'type': 'string', 'enum': ['UHD', 'BD', 'DVD', 'unknown']},
                    'cut_off': {'type': 'boolean'},
                    'box_2d': {'type': 'array', 'items': {'type': 'integer'}},
                  },
                  'required': ['title', 'format', 'cut_off', 'box_2d'],
                },
              },
            },
            'required': ['spines'],
          },
        },
      },
      'messages': [
        {
          'role': 'user',
          'content': [
            {'type': 'text', 'text': prompt},
            {
              'type': 'image_url',
              'image_url': {'url': 'data:image/jpeg;base64,${base64Encode(jpeg)}'},
            },
          ],
        },
      ],
    });
    final content = (((body['choices'] as List?)?.firstOrNull as Map?)?['message'] as Map?)?['content'];
    if (content is! String) throw AiException('Leere Antwort der KI');
    return parseResponse(content, width: width, height: height);
  }

  Future<Map<String, dynamic>> _post(Map<String, dynamic> payload) async {
    if (apiKey.trim().isEmpty) throw AiException('Kein KI-Schlüssel');
    final res = await _client
        .post(
          _endpoint,
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer ${apiKey.trim()}',
          },
          body: jsonEncode(payload),
        )
        .timeout(const Duration(seconds: 90));
    if (res.statusCode != 200) {
      var msg = res.body;
      try {
        final j = jsonDecode(res.body);
        final e = j is List ? j.first['error'] : j['error'];
        if (e is Map && e['message'] is String) msg = e['message'] as String;
      } on Object {
        // Rohtext behalten
      }
      if (msg.length > 300) msg = msg.substring(0, 300);
      throw AiException('KI ${res.statusCode}: $msg', statusCode: res.statusCode);
    }
    return jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
  }

  /// Öffentlich für Tests. Verträgt Code-Zäunen, Listen statt Objekt und
  /// verschachtelte Rahmen (`[[ymin, xmin, ymax, xmax]]`).
  static List<AiSpine> parseResponse(String content, {required double width, required double height}) {
    var text = content.trim();
    text = text.replaceAll(RegExp(r'^```(?:json)?\s*', multiLine: true), '').replaceAll('```', '').trim();
    Object? decoded;
    try {
      decoded = jsonDecode(text);
    } on FormatException {
      decoded = _lenientParse(text);
    }
    final list = decoded is Map ? decoded['spines'] : decoded;
    if (list is! List) return const [];
    final out = <AiSpine>[];
    for (final item in list.whereType<Map>()) {
      final title = item['title'];
      if (title is! String || title.trim().isEmpty) continue;
      Box? box;
      Object? b = item['box_2d'] ?? item['box'];
      while (b is List && b.isNotEmpty && b.first is List) {
        b = b.first;
      }
      if (b is List && b.length == 4 && b.every((v) => v is num)) {
        final v = b.cast<num>().map((n) => n.toDouble()).toList();
        box = Box(v[1] / 1000 * width, v[0] / 1000 * height, v[3] / 1000 * width, v[2] / 1000 * height);
      }
      out.add(AiSpine(
        title: title.trim(),
        format: switch ('${item['format']}'.toUpperCase()) {
          'UHD' || '4K' => DiscFormat.uhd,
          'BD' || 'BLU-RAY' || 'BLURAY' => DiscFormat.bluray,
          'DVD' => DiscFormat.dvd,
          _ => null,
        },
        cutOff: item['cut_off'] == true,
        box: box,
      ));
    }
    return out;
  }
}

/// Notfall-Parser für fehlerhaftes JSON (z. B. fehlende Klammern): liest die
/// Felder je Eintrag ab „"title":“ bis zum nächsten „"title":“.
List<Map<String, Object?>> _lenientParse(String text) {
  final out = <Map<String, Object?>>[];
  final starts = RegExp(r'"title"\s*:').allMatches(text).map((m) => m.start).toList();
  for (var i = 0; i < starts.length; i++) {
    final seg = text.substring(starts[i], i + 1 < starts.length ? starts[i + 1] : text.length);
    final title = RegExp(r'"title"\s*:\s*"((?:[^"\\]|\\.)*)"').firstMatch(seg)?.group(1);
    if (title == null) continue;
    final format = RegExp(r'"format"\s*:\s*"([^"]*)"').firstMatch(seg)?.group(1);
    final cut = RegExp(r'"cut_off"\s*:\s*(true|false)').firstMatch(seg)?.group(1) == 'true';
    final boxMatch = RegExp(r'"box_2d"\s*:\s*\[+\s*([\d.]+)\s*,\s*([\d.]+)\s*,\s*([\d.]+)\s*,\s*([\d.]+)').firstMatch(seg);
    out.add({
      'title': title.replaceAll(r'\"', '"'),
      'format': format,
      'cut_off': cut,
      if (boxMatch != null) 'box_2d': [for (var g = 1; g <= 4; g++) num.parse(boxMatch.group(g)!)],
    });
  }
  return out;
}

/// Wie gut passt der gelesene Hüllentext zum KI-Titel (0..1)? Auch andersherum
/// geprüft, weil ML Kit oft nur einen Teil liest („Die zwei Türme“).
double textFit(String title, Spine spine) {
  var best = 0.0;
  for (final t in [spine.cleanedText, ...spine.altTexts]) {
    final forward = scoreTitle(title, t);
    final backward = t.length >= 8 ? 0.9 * scoreTitle(t, title) : 0.0;
    final v = forward > backward ? forward : backward;
    if (v > best) best = v;
  }
  return best;
}

/// Ordnet KI-Hüllen den (genaueren) ML-Kit-Rahmen zu. Gibt für jede KI-Hülle
/// den passenden ML-Kit-Index zurück (oder -1).
///
/// Es zählen Lage UND Text: Die KI-Rahmen sind oft um eine halbe Hülle
/// versetzt; nur nach Lage landete z. B. „Walk the Line“ auf dem Rahmen der
/// Hülle daneben. Die Reihenfolge von links nach rechts bleibt erhalten.
List<int> snapToOcrSpines(List<AiSpine> ai, List<Spine> ocr) {
  double center(Box b) => (b.left + b.right) / 2;
  final result = List<int>.filled(ai.length, -1);
  final a = [for (var i = 0; i < ai.length; i++) if (ai[i].box != null) i]
    ..sort((x, y) => center(ai[x].box!).compareTo(center(ai[y].box!)));
  final o = [for (var j = 0; j < ocr.length; j++) j]
    ..sort((x, y) => center(ocr[x].box).compareTo(center(ocr[y].box)));

  final fit = [for (final s in ai) [for (final spine in ocr) textFit(s.title, spine)]];
  // Text passt gut – oder mäßig, aber viel besser als jeder andere Titel.
  bool matches(int i, int j) {
    if (fit[i][j] >= 0.6) return true;
    if (fit[i][j] < 0.45) return false;
    return [for (var k = 0; k < ai.length; k++) if (k != i) fit[k][j]].every((v) => fit[i][j] - v >= 0.2);
  }

  double gain(int i, int j) {
    final b = ai[i].box!, r = ocr[j].box;
    final overlap = (b.right < r.right ? b.right : r.right) - (b.left > r.left ? b.left : r.left);
    final rel = overlap / (r.width < b.width ? r.width : b.width);
    // Text passt: auch leicht versetzte Rahmen (bis eine Hüllenbreite).
    if (matches(i, j) && rel >= -1) return 2 + fit[i][j] + rel.clamp(0, 1);
    // Sonst nur nach Lage – nicht auf kleine Logo-Stücke („Ultra HD“ oben)
    // und nicht, wenn dort lesbar etwas anderes steht.
    if (r.height < b.height * 0.4 || rel < 0.5) return 0;
    final otherTitle = [for (var k = 0; k < ai.length; k++) k].any((k) => k != i && matches(k, j));
    return otherTitle ? 0 : rel;
  }

  // Beste Zuordnung bei gleicher Reihenfolge (dynamische Programmierung).
  final g = [for (final i in a) [for (final j in o) gain(i, j)]];
  final best = List.generate(a.length + 1, (_) => List<double>.filled(o.length + 1, 0));
  for (var i = a.length - 1; i >= 0; i--) {
    for (var j = o.length - 1; j >= 0; j--) {
      var v = best[i + 1][j] > best[i][j + 1] ? best[i + 1][j] : best[i][j + 1];
      if (g[i][j] > 0 && g[i][j] + best[i + 1][j + 1] > v) v = g[i][j] + best[i + 1][j + 1];
      best[i][j] = v;
    }
  }
  for (var i = 0, j = 0; i < a.length && j < o.length;) {
    if (best[i][j] == best[i + 1][j]) {
      i++;
    } else if (best[i][j] == best[i][j + 1]) {
      j++;
    } else {
      result[a[i++]] = o[j++];
    }
  }
  return result;
}

/// Kürzt KI-Rahmen ohne ML-Kit-Gegenstück dort, wo sie über die genau
/// bekannten Nachbarhüllen reichen. Gibt für jede KI-Hülle den Rahmen zurück
/// (null = eingerastet oder ohne Rahmen).
List<Box?> trimUnsnapped(List<AiSpine> ai, List<Spine> ocr, List<int> snap) {
  final out = List<Box?>.filled(ai.length, null);
  for (var i = 0; i < ai.length; i++) {
    final b = ai[i].box;
    if (b == null || snap[i] >= 0) continue;
    final mid = (b.left + b.right) / 2;
    var left = b.left, right = b.right;
    for (final j in snap.where((j) => j >= 0)) {
      final o = ocr[j].box, c = (o.left + o.right) / 2;
      if (c < mid && o.right > left) left = o.right;
      if (c >= mid && o.left < right) right = o.left;
    }
    // Bliebe zu wenig übrig (schräge Hüllen), ist der KI-Rahmen besser.
    out[i] = right - left >= b.width * 0.3 ? Box(left, b.top, right, b.bottom) : b;
  }
  return out;
}
