import 'dart:io';

import 'package:anuvach_mobile/main.dart';
import 'package:anuvach_mobile/new_tabs.dart';
import 'package:anuvach_mobile/reporting.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('language and voice are chosen once before the app opens', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'consent': true});
    final prefs = await SharedPreferences.getInstance();
    Api api() => Api(
      client: MockClient((_) async => http.Response('[]', 200)),
      voiceConnector: (_, _) async => throw const SocketException('offline'),
    );
    await tester.pumpWidget(AnuvachApp(prefs: prefs, api: api()));
    await tester.pumpAndSettle();
    expect(find.text('Choose your language'), findsOneWidget);
    expect(find.byType(Home), findsNothing);

    await tester.tap(find.text('हिन्दी'));
    await tester.pumpAndSettle();
    expect(find.text('अपनी भाषा चुनें'), findsOneWidget);
    await tester.tap(find.text('पुरुष'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FilledButton));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(Home), findsOneWidget);
    expect(prefs.getString('ui_language'), 'hi');
    expect(prefs.getString('assistant_voice'), 'male');
    await tester.pumpWidget(const SizedBox.shrink());

    final reopened = api();
    await tester.pumpWidget(AnuvachApp(prefs: prefs, api: reopened));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(LanguageGate), findsOneWidget);
    expect(find.byType(Home), findsOneWidget);
    expect(reopened.voice.value, 'male');
    await tester.pumpWidget(const SizedBox.shrink());
  });

  test('voice choice is sent when a voice session opens', () async {
    late Uri opened;
    final api = Api(
      voiceConnector: (uri, _) async {
        opened = uri;
        throw const SocketException('stop');
      },
    );
    api.voice.value = 'male';
    await expectLater(api.openVoice('ta'), throwsA(isA<SocketException>()));
    expect(opened.queryParameters['voice'], 'male');
  });
}
