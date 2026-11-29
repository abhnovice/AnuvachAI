import 'voice_socket_fixture.dart';
import 'dart:convert';

import 'package:anuvach_mobile/l10n/app_localizations.dart';
import 'package:anuvach_mobile/new_tabs.dart';
import 'package:anuvach_mobile/reporting.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'Check sends a reporting turn and stages only an employee statement',
    (tester) async {
      final messages = <Json>[];
      final used = <String>[];
      final connection = VoiceSocketFixture();
      final api = Api(voiceConnector: (uri, _) async {
        expect(uri.queryParameters['language'], 'en');
        return connection;
      });
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: CheckTab(
              language: 'en',
              messages: messages,
              api: api,
              sessionId: 'c5a6866b-69ed-4d14-baf3-32d43093dfa0',
              reviewVoiceTicket: (_, _) async {},
              reviewStatement: (statement) async {
                used.add(statement);
              },
            ),
          ),
        ),
      );
      expect(connection.sent, isEmpty);
      await tester.enterText(find.byType(TextField), 'Suspicious call');
      await tester.pump();
      await tester.tap(find.byTooltip('Send'));
      await tester.pump();
      expect(jsonDecode(connection.sent.single as String), {'text': 'Suspicious call'});
      connection.emit({
        'type': 'transcript',
        'role': 'agent',
        'text': 'When did the call happen?',
        'partial': false,
      });
      connection.emit({'type': 'state', 'state': 'listening'});
      await tester.pumpAndSettle();
      expect(find.text('When did the call happen?'), findsOneWidget);
      expect(messages.map((turn) => turn['speaker']), ['employee', 'agent']);
      expect(used, isEmpty);
      await tester.tap(find.text('Use in report'));
      await tester.pumpAndSettle();
      expect(used, ['Suspicious call']);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('text reporting turns open a generated ticket in review', (
    tester,
  ) async {
    const channel = MethodChannel('ai.anuvach/local_features');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (_) async => null);
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    final drafts = <Json>[];
    final languages = <String>[];
    final connection = VoiceSocketFixture();
    final api = Api(voiceConnector: (uri, _) async {
      expect(uri.queryParameters['language'], 'hi');
      return connection;
    });
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: CheckTab(
            language: 'hi',
            messages: [],
            api: api,
            sessionId: 'c5a6866b-69ed-4d14-baf3-32d43093dfa0',
            reviewVoiceTicket: (draft, language) async {
              drafts.add(draft);
              languages.add(language);
            },
            reviewStatement: (_) async {},
          ),
        ),
      ),
    );
    await tester.enterText(
      find.byType(TextField),
      'Prepare a ticket for this call',
    );
    await tester.pump();
    await tester.tap(find.byTooltip('Send'));
    await tester.pump();
    connection.emit({
      'type': 'ticket_draft',
      'draft': {
        'description': 'A caller asked for an access code.',
        'app_name': 'ExampleApp',
        'evidence_notes': '',
        'incident_type': 'support_call',
        'unknowns': ['When it happened'],
      },
    });
    connection.emit({'type': 'state', 'state': 'listening'});
    await tester.pumpAndSettle();
    await tester.tap(find.text('Review ticket draft'));
    await tester.pumpAndSettle();
    expect(drafts.single['app_name'], 'ExampleApp');
    expect(languages, ['hi']);
  });

  testWidgets('Check microphone starts on demand and stops when leaving', (
    tester,
  ) async {
    const channel = MethodChannel('ai.anuvach/local_features');
    final calls = <String>[];
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      return call.method == 'startVoice' ? true : null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    final connection = VoiceSocketFixture();
    final used = <String>[];
    final api = Api(voiceConnector: (_, _) async => connection);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: CheckTab(
            language: 'en',
            messages: [],
            api: api,
            sessionId: 'c5a6866b-69ed-4d14-baf3-32d43093dfa0',
            reviewVoiceTicket: (_, _) async {},
            reviewStatement: (text) async {
              used.add(text);
            },
          ),
        ),
      ),
    );
    expect(calls, isEmpty);
    await tester.tap(find.byTooltip('Start voice with the Anuvach logo'));
    await tester.pump();
    expect(calls, contains('startVoice'));
    connection.emit({
      'type': 'transcript',
      'role': 'employee',
      'text': 'Unfinished speech',
      'partial': true,
    });
    await tester.pumpAndSettle();
    expect(find.text('Unfinished speech'), findsOneWidget);
    expect(find.text('Use in report'), findsNothing);
    connection.emit({
      'type': 'transcript',
      'role': 'employee',
      'text': 'A caller asked for a pin.',
      'partial': false,
    });
    await tester.pumpAndSettle();
    await tester.tap(find.text('Correct transcript'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      'A caller asked for a code.',
    );
    await tester.tap(find.text('Apply correction'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Use in report'));
    await tester.pumpAndSettle();
    expect(used, ['A caller asked for a code.']);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 100));
    expect(calls, containsAllInOrder(['startVoice', 'stopMic', 'clearVoice']));
  });
  testWidgets('Welcome plays once without starting the microphone', (
    tester,
  ) async {
    const channel = MethodChannel('ai.anuvach/local_features');
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final calls = <String>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    final connection = VoiceSocketFixture();
    final messages = <Json>[];
    var connections = 0;
    final api = Api(voiceConnector: (_, _) async {
      connections++;
      return connection;
    });

    Widget app(String language, ThemeMode themeMode) => MaterialApp(
      themeMode: themeMode,
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: CheckTab(
          language: language,
          messages: messages,
          api: api,
          sessionId: 'welcome',
          autoStartVoice: true,
          reviewVoiceTicket: (_, _) async {},
          reviewStatement: (_) async {},
        ),
      ),
    );
    await tester.pumpWidget(app('en', ThemeMode.light));
    await tester.pump();
    expect(connection.sent, ['greet']);
    expect(calls, isEmpty);
    connection.emit({'type': 'state', 'state': 'listening'});
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpWidget(app('en', ThemeMode.dark));
    await tester.pumpWidget(app('hi', ThemeMode.dark));
    await tester.pumpAndSettle();
    expect(connections, 1);
    expect(calls, isNot(contains('startVoice')));
  });
}
