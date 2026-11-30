import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:anuvach_mobile/reporting.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'voice endpoint forwards auth, typed input and microphone PCM over a real socket',
    () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      final received = <dynamic>[];
      final inputComplete = Completer<void>();
      WebSocket? peer;
      final listener = server.listen((request) async {
        expect(request.uri.path, '/api/v1/reporting/voice/stream');
        expect(request.uri.queryParameters, {
          'language': 'hi',
          'ticketDraft': '1',
        });
        expect(
          request.headers.value(HttpHeaders.authorizationHeader),
          'Bearer test-token',
        );
        peer = await WebSocketTransformer.upgrade(request);
        peer!.add(jsonEncode({'type': 'state', 'state': 'ready'}));
        peer!.listen((message) {
          received.add(message);
          if (message is String) {
            peer!.add(
              jsonEncode({
                'type': 'audio',
                'mime_type': 'audio/pcm;rate=24000',
                'data': base64Encode([0, 0, 1, 0]),
              }),
            );
          }
          if (received.length == 2) inputComplete.complete();
        });
      });
      WebSocket? client;
      try {
        client = await Api(
          base: 'http://127.0.0.1:${server.port}',
          token: () async => 'test-token',
        ).openVoice('hi');
        final replies = client.take(2).toList();
        client.add(jsonEncode({'text': 'Please help me check a call'}));
        client.add(Uint8List.fromList([1, 0, 255, 255]));
        await inputComplete.future.timeout(const Duration(seconds: 5));
        final events = (await replies.timeout(
          const Duration(seconds: 5),
        )).map((event) => jsonDecode(event as String) as Json).toList();
        expect(jsonDecode(received.first as String), {
          'text': 'Please help me check a call',
        });
        expect(received.last, [1, 0, 255, 255]);
        expect(events.first['state'], 'ready');
        expect(base64Decode(events.last['data'] as String), [0, 0, 1, 0]);
      } finally {
        await client?.close();
        await peer?.close();
        await listener.cancel();
        await server.close(force: true);
      }
    },
  );
}
