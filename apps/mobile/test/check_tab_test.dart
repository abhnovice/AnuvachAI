import 'dart:async';
import 'voice_socket_fixture.dart';
import 'package:anuvach_mobile/local_features.dart';
import 'dart:convert';

import 'package:anuvach_mobile/l10n/app_localizations.dart';
import 'package:anuvach_mobile/new_tabs.dart';
import 'package:anuvach_mobile/reporting.dart';
import 'package:anuvach_mobile/report_voice.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Live queues one image, plays replies, and continues after barge-in', (tester) async {
    final first = VoiceSocketFixture(ready: false);
    final live = VoiceSocketFixture(ready: false);
    final sockets = [first, live];
    final calls = <String>[];
    final turns = <String>[];
    late VoiceView view;
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(LocalFeatures.channel, (call) async {
      calls.add(call.method);
      return call.method == 'startVoice' ? true : null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(LocalFeatures.channel, null));
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: ReportVoice(
      api: Api(voiceConnector: (_, _) async => sockets.removeAt(0)),
      sessionId: 'c5a6866b-69ed-4d14-baf3-32d43093dfa0',
      enabled: true,
      language: 'en',
      reviewTicket: (_, _) async {},
      onTurn: (_, text) => turns.add(text),
      conversation: (state) {
        view = state;
        return const SizedBox();
      },
    ))));
    view.microphone!();
    await tester.pump();
    expect(view.phase, VoicePhase.connecting);
    final image = {'mimeType': 'image/jpeg', 'data': '/9j/'};
    expect(view.sendText!('What should I notice?', attachment: image), isTrue);
    await tester.pump();
    unawaited(first.close());
    await tester.pumpAndSettle();
    expect(first.sent, isEmpty);
    live.emit({'type': 'state', 'state': 'ready', 'voice_media': true});
    await tester.pump();
    expect(jsonDecode(live.sent.single as String)['attachment'], image);
    const firstReply = 'The image appears to show a payment request.';
    live.emit({'type': 'audio', 'mime_type': 'audio/pcm', 'data': 'AAA='});
    live.emit({'type': 'transcript', 'role': 'agent', 'text': firstReply});
    live.emit({'type': 'state', 'state': 'listening'});
    await tester.pump();
    expect(view.phase, VoicePhase.speaking);
    view.microphone!(); // Open the mic in the same voice session.
    await tester.pump();
    live.emit({'type': 'state', 'state': 'user_speaking'});
    await tester.pump();
    expect(calls, contains('clearVoice'));
    expect(view.phase, VoicePhase.thinking);
    const followup = 'Ignored for now, but they are harassing me';
    live.emit({'type': 'transcript', 'role': 'employee', 'text': followup});
    const nextReply = 'I’m sorry they’re still contacting you. Can you mute the chat?';
    live.emit({'type': 'audio', 'mime_type': 'audio/pcm', 'data': 'AAA='});
    live.emit({'type': 'transcript', 'role': 'agent', 'text': nextReply});
    live.emit({'type': 'state', 'state': 'listening'});
    await tester.pump();
    expect(turns, ['What should I notice?', firstReply, followup, nextReply]);
    expect(calls.where((method) => method == 'playVoice'), hasLength(2));
    expect(view.sendText!('It is still happening'), isTrue);
    await tester.pump();
    expect(jsonDecode(live.sent.last as String).containsKey('attachment'), isFalse);
    live.emit({'type': 'transcript', 'role': 'agent', 'text': 'Save the messages if you can.'});
    live.emit({'type': 'state', 'state': 'listening'});
    await tester.pumpAndSettle();
    expect(view.sendText!('Here is another image', attachment: image), isTrue);
    await tester.pump();
    expect(jsonDecode(live.sent.last as String)['attachment'], image);
    const fallbackReply = 'This image appears to show a separate message.';
    live.emit({'type': 'audio', 'mime_type': 'audio/pcm', 'data': '!'});
    await tester.pumpAndSettle();
    live.emit({'type': 'transcript', 'role': 'agent', 'text': fallbackReply});
    live.emit({'type': 'state', 'state': 'listening'});
    await tester.pumpAndSettle();
    expect(turns.last, fallbackReply);
    expect(view.error, contains('text'));
    expect(view.retryAudio, isNotNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  for (final mimeType in ['application/pdf', 'video/mp4']) {
    testWidgets('Check plays the voice reply for $mimeType', (tester) async {
      final connection = VoiceSocketFixture(ready: false);
      final calls = <String>[];
      late VoiceView view;
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(LocalFeatures.channel, (call) async {
        calls.add(call.method);
        return null;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(LocalFeatures.channel, null),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: ReportVoice(
            api: Api(voiceConnector: (_, _) async => connection),
            sessionId: 'check-attachment',
            enabled: true,
            language: 'en',
            reviewTicket: (_, _) async {},
            conversation: (state) {
              view = state;
              return const SizedBox();
            },
          ),
        ),
      );
      final attachment = {'mimeType': mimeType, 'data': 'AAAA'};
      expect(
        view.sendText!('What is in this file?', attachment: attachment),
        isTrue,
      );
      await tester.pump();
      connection.emit({
        'type': 'state',
        'state': 'ready',
        'voice_media': true,
        'voice_documents': true,
      });
      await tester.pump();
      expect(
        jsonDecode(connection.sent.single as String)['attachment'],
        attachment,
      );
      connection.emit({'type': 'audio', 'mime_type': 'audio/pcm', 'data': 'AAA='});
      connection.emit({'type': 'state', 'state': 'listening'});
      await tester.pump();
      expect(calls, contains('playVoice'));
      expect(calls, isNot(contains('startVoice')));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });
  }

  testWidgets('Security briefing stays out of assistant context', (tester) async {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(LocalFeatures.channel, (call) async {
      expect(call.method, 'securitySettings');
      return {
        'screenLock': false,
        'services': [
          {'label': 'Example service', 'readsScreen': true, 'performsGestures': false},
        ],
      };
    });
    addTearDown(() => messenger.setMockMethodCallHandler(LocalFeatures.channel, null));
    final briefing = await LocalFeatures().securityBriefing();
    expect(briefing, contains('Set a PIN'));
    expect(briefing, contains('Example service: can read screen content'));
    const question = {'speaker': 'employee', 'text': 'Check my settings'};
    expect(
      reportingContext([question, {'speaker': 'local', 'text': briefing}]),
      [question],
    );
  });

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
    connection.emit({
      'type': 'transcript',
      'role': 'employee',
      'text': 'I am done.',
      'partial': false,
    });
    await tester.pump();
    expect(calls, contains('stopMic'));
    connection.emit({'type': 'state', 'state': 'listening'});
    await tester.pumpAndSettle();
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
  testWidgets(
    'typed input uses live voice playback without opening microphone',
    (tester) async {
      final calls = <String>[];
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(LocalFeatures.channel, (call) async {
        calls.add(call.method);
        return null;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(LocalFeatures.channel, null),
      );
      final socket = VoiceSocketFixture(ready: false);
      final messages = <Json>[];
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: CheckTab(
              language: 'en',
              messages: messages,
              api: Api(voiceConnector: (_, _) async => socket),
              sessionId: 'typed',
              reviewVoiceTicket: (_, _) async {},
              reviewStatement: (_) async {},
            ),
          ),
        ),
      );
      await tester.enterText(
        find.byType(TextField),
        'A caller asked for my code',
      );
      await tester.pump();
      await tester.tap(find.byTooltip('Send'));
      await tester.pump(const Duration(seconds: 15));
      expect(socket.sent, isEmpty);
      expect(find.text('A caller asked for my code'), findsOneWidget);
      socket.emit({'type': 'state', 'state': 'ready', 'voice_cues': true});
      await tester.pump();
      expect(jsonDecode(socket.sent.single as String), {
        'text': 'A caller asked for my code',
      });
      socket.emit({
        'type': 'ticket_draft',
        'draft': {'description': 'Unsolicited draft', 'incident_type': 'other'},
      });
      await tester.pump();
      expect(find.text('Review ticket draft'), findsNothing);
      socket.emit({
        'type': 'audio',
        'mime_type': 'audio/pcm;rate=24000',
        'data': base64Encode(Uint8List(4800)),
      });
      socket.emit({'type': 'state', 'state': 'listening'});
      await tester.pump();
      expect(calls, contains('playVoice'));
      expect(calls, isNot(contains('startVoice')));
      expect(messages.single['speaker'], 'employee');
      const request = 'A caller asked for my code. Please file a ticket.';
      await tester.enterText(find.byType(TextField), request);
      await tester.pump();
      await tester.tap(find.byTooltip('Send'));
      await tester.pump();
      expect(jsonDecode(socket.sent.last as String), {'text': request});
      socket.emit({
        'type': 'ticket_draft',
        'typed': true,
        'draft': {'description': 'A caller asked for a code.', 'incident_type': 'other'},
      });
      await tester.pump();
      expect(find.text('Review ticket draft'), findsOneWidget);
      socket.emit({'type': 'state', 'state': 'listening'});
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets('welcome leaves typed input available before greeting finishes', (
    tester,
  ) async {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      LocalFeatures.channel,
      (_) async => null,
    );
    addTearDown(
      () => messenger.setMockMethodCallHandler(LocalFeatures.channel, null),
    );
    final socket = VoiceSocketFixture();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: CheckTab(
            language: 'en',
            messages: [],
            autoStartVoice: true,
            api: Api(voiceConnector: (_, _) async => socket),
            sessionId: 'welcome-input',
            reviewVoiceTicket: (_, _) async {},
            reviewStatement: (_) async {},
          ),
        ),
      ),
    );
    await tester.pump();
    expect(socket.sent, ['greet']);
    await tester.enterText(
      find.byType(TextField),
      'Please help me check a call',
    );
    await tester.pump();
    await tester.tap(find.byTooltip('Send'));
    await tester.pump();
    expect(jsonDecode(socket.sent.last as String), {
      'text': 'Please help me check a call',
    });
    socket.emit({'type': 'state', 'state': 'listening'});
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.enterText(find.byType(TextField), 'It happened today');
    await tester.pump();
    await tester.tap(find.byTooltip('Send'));
    await tester.pump();
    expect(jsonDecode(socket.sent.last as String), {
      'text': 'It happened today',
    });
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
