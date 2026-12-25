import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

class OpenRouterException implements Exception {
  OpenRouterException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Anmeldung bei OpenRouter im Browser (OAuth mit PKCE). Die App bekommt
/// danach automatisch einen Schlüssel; das Passwort sieht sie nie.
/// Regeln: https://openrouter.ai/docs/guides/overview/auth/oauth
///
/// Zwei Wege: Rückleitung an einen kurzlebigen Empfänger auf dem Handy
/// ([start]) oder ein Code, den der Nutzer selbst einfügt ([manualUrl]).
class OpenRouterLogin {
  OpenRouterLogin({required this.appName, http.Client? client}) : _client = client ?? http.Client();

  final String appName;
  final http.Client _client;
  final String _verifier = _random();
  final String _state = _random();
  final List<HttpServer> _servers = [];
  final _code = Completer<String>();

  static String _random() {
    final r = Random.secure();
    return base64Url.encode(List.generate(32, (_) => r.nextInt(256))).replaceAll('=', '');
  }

  Map<String, String> get _challenge => {
        'code_challenge': base64Url.encode(sha256.convert(ascii.encode(_verifier)).bytes).replaceAll('=', ''),
        'code_challenge_method': 'S256',
        'key_label': appName,
      };

  /// Seite, die den Code nur anzeigt (Ersatzweg ohne Rückleitung).
  Uri get manualUrl => Uri.https('openrouter.ai', '/auth', _challenge);

  /// Startet den Empfänger und gibt die Anmeldeseite zurück. [doneText] sieht
  /// der Nutzer im Browser nach der Anmeldung.
  Future<Uri> start({required String doneText}) async {
    final v4 = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    _servers.add(v4);
    try {
      // „localhost“ kann auch auf die IPv6-Adresse zeigen.
      _servers.add(await HttpServer.bind(InternetAddress.loopbackIPv6, v4.port));
    } on SocketException {
      // Gerät ohne IPv6: IPv4 genügt.
    }
    for (final s in _servers) {
      s.listen((req) => _handle(req, doneText));
    }
    return Uri.https('openrouter.ai', '/auth', {
      'callback_url': 'http://localhost:${v4.port}/callback',
      'state': _state,
      ..._challenge,
    });
  }

  Future<void> _handle(HttpRequest req, String doneText) async {
    final q = req.uri.queryParameters;
    final code = q['code'];
    // Nur die Antwort auf genau diese Anfrage annehmen.
    final ok = req.uri.path == '/callback' && q['state'] == _state && code != null && code.isNotEmpty;
    req.response
      ..statusCode = ok ? 200 : 404
      ..headers.contentType = ContentType.html;
    if (ok) {
      req.response.write('<!doctype html><meta name="viewport" content="width=device-width">'
          '<body style="font:20px sans-serif;padding:2em">${const HtmlEscape().convert(doneText)}</body>');
    }
    await req.response.close();
    if (ok && !_code.isCompleted) _code.complete(code);
  }

  /// Code aus der Rückleitung.
  Future<String> get code => _code.future;

  /// Tauscht den Code gegen den Schlüssel des Nutzers.
  Future<String> exchange(String code) async {
    final res = await _client
        .post(
          Uri.https('openrouter.ai', '/api/v1/auth/keys'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'code': code.trim(), 'code_verifier': _verifier, 'code_challenge_method': 'S256'}),
        )
        .timeout(const Duration(seconds: 30));
    Object? body;
    try {
      body = jsonDecode(utf8.decode(res.bodyBytes));
    } on FormatException {
      // unten behandelt
    }
    final key = body is Map ? body['key'] : null;
    if (res.statusCode != 200 || key is! String || key.isEmpty) {
      throw OpenRouterException('OpenRouter ${res.statusCode}');
    }
    return key;
  }

  Future<void> close() async {
    for (final s in _servers) {
      await s.close(force: true);
    }
    _servers.clear();
  }
}
