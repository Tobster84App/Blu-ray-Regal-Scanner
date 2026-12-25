import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:discscanner/recognition/ai_recognizer.dart';
import 'package:discscanner/services/openrouter_login.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  Future<int> visit(Uri u) async {
    final c = HttpClient();
    final r = await (await c.getUrl(u)).close();
    await r.drain<void>();
    c.close();
    return r.statusCode;
  }

  test('Rückleitung: nur mit richtigem state, Code wird mit Prüfwert getauscht', () async {
    late Map<String, dynamic> sent;
    final login = OpenRouterLogin(appName: 'DiscScanner', client: MockClient((r) async {
      expect('${r.url}', 'https://openrouter.ai/api/v1/auth/keys');
      sent = jsonDecode(r.body) as Map<String, dynamic>;
      return http.Response('{"key":"sk-or-1"}', 200);
    }));
    final url = await login.start(doneText: 'fertig');
    final q = url.queryParameters;
    final back = Uri.parse(q['callback_url']!);
    expect((url.host, back.host), ('openrouter.ai', 'localhost'));
    var done = false;
    login.code.then((_) => done = true);
    expect(await visit(back.replace(queryParameters: {'code': 'x', 'state': 'falsch'})), 404);
    expect(done, isFalse);
    expect(await visit(back.replace(queryParameters: {'code': 'gut', 'state': q['state']!})), 200);
    expect(await login.exchange(await login.code), 'sk-or-1');
    expect(sent['code'], 'gut');
    expect(base64Url.encode(sha256.convert(ascii.encode(sent['code_verifier'] as String)).bytes).replaceAll('=', ''),
        q['code_challenge']);
    expect(url.toString(), isNot(contains(sent['code_verifier'] as String)));
    await login.close();
    await expectLater(visit(back), throwsA(isA<SocketException>()));
  });

  test('Ungültiger Code meldet einen Fehler', () async {
    final login = OpenRouterLogin(appName: 'x',
        client: MockClient((_) async => http.Response('{"error":{"message":"Invalid code"}}', 400)));
    expect(login.manualUrl.queryParameters.containsKey('callback_url'), isFalse);
    await expectLater(login.exchange('a'), throwsA(isA<OpenRouterException>()));
  });

  test('OpenRouter: verschwundenes Gratis-Modell → Gratis-Auswahl, nie ein bezahltes', () async {
    Future<List<String>> models(String model) async {
      final seen = <String>[];
      final ai = AiRecognizer(baseUrl: AiRecognizer.openRouterBaseUrl, model: model, apiKey: 'k',
          client: MockClient((r) async {
        final b = jsonDecode(r.body) as Map;
        seen.add(b['model'] as String);
        expect((b['response_format'] as Map)['type'], 'json_object');
        return b['model'] == 'openrouter/free'
            ? http.Response(jsonEncode({'choices': [{'message': {'content': '{"spines":[{"title":"Dune"}]}'}}]}), 200)
            : http.Response('{"error":{"message":"No endpoints found"}}', 404);
      }));
      try {
        await ai.recognize(Uint8List(0), width: 1, height: 1);
      } on AiException {
        seen.add('Fehler');
      }
      return seen;
    }

    expect(await models(AiRecognizer.openRouterModel), [AiRecognizer.openRouterModel, 'openrouter/free']);
    expect(await models('bezahlt/modell'), ['bezahlt/modell', 'Fehler']);
  });
}
