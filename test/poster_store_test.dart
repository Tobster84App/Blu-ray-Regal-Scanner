import 'dart:io';

import 'package:discscanner/data/poster_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  late Directory dir;
  var calls = 0;
  var online = true;
  late PosterStore store;
  const a = 'https://image.tmdb.org/t/p/w500/a.jpg', b = 'https://image.tmdb.org/t/p/w500/b.jpg';

  setUp(() {
    dir = Directory.systemTemp.createTempSync('poster');
    calls = 0;
    online = true;
    store = PosterStore(Directory('${dir.path}/p'), client: MockClient((r) async {
      calls++;
      if (!online) throw const SocketException('offline');
      return r.url.path.endsWith('b.jpg') ? http.Response('', 404) : http.Response.bytes([1, 2, 3], 200);
    }));
  });
  tearDown(() => dir.deleteSync(recursive: true));

  test('Einmal laden, danach auch offline vorhanden', () async {
    final both = await Future.wait([store.get(a), store.get(a)]);
    expect(both.map((f) => f!.readAsBytesSync().length), [3, 3]);
    online = false;
    expect(await store.get(a), isNotNull);
    expect(calls, 1);
  });

  test('Nach 6 Monaten neu laden; offline bleibt das alte Bild', () async {
    final f = (await store.get(a))!;
    f.setLastModifiedSync(DateTime.now().subtract(const Duration(days: 200)));
    online = false;
    expect(await store.get(a), isNotNull);
    online = true;
    await store.get(a);
    expect(calls, 3);
    expect(DateTime.now().difference(f.lastModifiedSync()).inDays, 0);
  });

  test('Fehlendes Bild speichert nichts, Abgleich löscht verwaiste Bilder', () async {
    expect(await store.get(b), isNull);
    await store.get(a);
    await store.sync([]);
    expect(store.dir.listSync(), isEmpty);
  });
}
