import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:memeland/main.dart';
import 'package:memeland/state/gif_feed.dart';
import 'package:memeland/widgets/gif_tile.dart';
import 'package:provider/provider.dart';

Map<String, dynamic> gifJson(String id) => {
  'id': id,
  'title': 'GIF $id',
  'images': {
    'fixed_width': {
      'url': 'https://example.com/$id.gif',
      'width': '200',
      'height': '100',
    },
  },
};

http.Response respond(http.Request request, List<String> ids) {
  final data = request.url.path.endsWith('randomid')
      ? {'random_id': 'usuario'}
      : ids.map(gifJson).toList();
  return http.Response.bytes(utf8.encode(jsonEncode({'data': data})), 200);
}

Future<GifFeed> pumpApp(WidgetTester tester, MockClient client) async {
  final feed = GifFeed(client: client);
  await tester.pumpWidget(
    ChangeNotifierProvider(
      create: (_) => feed..start(),
      child: const MemeLandApp(),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  return feed;
}

void main() {
  test('carrega páginas seguintes sem repetir GIFs', () async {
    final offsets = <int>[];
    final feed = GifFeed(
      client: MockClient((request) async {
        if (request.url.path.endsWith('randomid')) return respond(request, []);
        offsets.add(int.parse(request.url.queryParameters['offset']!));
        return respond(request, offsets.length == 1 ? ['a', 'b'] : ['b', 'c']);
      }),
    );
    await feed.start();
    await feed.loadMore();
    expect(feed.gifs.map((gif) => gif.id), ['a', 'b', 'c']);
    expect(offsets[1] - offsets[0], GifFeed.pageSize);
  });

  test('ignora a resposta de uma busca antiga', () async {
    final feed = GifFeed(
      client: MockClient((request) async {
        final query = request.url.queryParameters['q'];
        if (query == 'lenta') {
          await Future<void>.delayed(const Duration(milliseconds: 40));
        }
        return respond(request, ['$query']);
      }),
    );
    await Future.wait([feed.search('lenta'), feed.search('rápida')]);
    expect(feed.gifs.single.id, 'rápida');
    expect(feed.loading, isFalse);
  });

  testWidgets('busca com poucos resultados', (tester) async {
    await pumpApp(
      tester,
      MockClient(
        (request) async => respond(
          request,
          request.url.queryParameters['q'] == 'gato' ? ['g'] : ['a', 'b'],
        ),
      ),
    );
    expect(find.byType(GifTile), findsNWidgets(2));

    await tester.enterText(find.byType(TextField), 'gato');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(GifTile), findsOneWidget);
  });

  testWidgets('avisa quando a busca não encontra nada', (tester) async {
    final feed = await pumpApp(
      tester,
      MockClient((request) async => respond(request, [])),
    );
    await feed.search('xyz');
    await tester.pump();
    expect(find.text('Nada encontrado para "xyz".'), findsOneWidget);
  });

  testWidgets('permite tentar de novo depois de um erro', (tester) async {
    var online = false;
    await pumpApp(
      tester,
      MockClient((request) async {
        if (!online) throw http.ClientException('offline');
        return respond(request, ['a']);
      }),
    );
    online = true;
    await tester.tap(find.text('Tentar de novo'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(GifTile), findsOneWidget);
  });

  testWidgets('completa a tela quando a primeira página não basta', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    var page = 0;
    final feed = await pumpApp(
      tester,
      MockClient((request) async {
        if (request.url.path.endsWith('randomid')) return respond(request, []);
        page++;
        return respond(request, [for (var i = 0; i < 24; i++) '$page-$i']);
      }),
    );
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(feed.gifs.length, greaterThan(24));
    expect(page, lessThan(8));
  });
}
