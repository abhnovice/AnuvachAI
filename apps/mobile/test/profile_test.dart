import 'dart:convert';

import 'package:anuvach_mobile/l10n/app_localizations.dart';
import 'package:anuvach_mobile/main.dart';
import 'package:anuvach_mobile/profile.dart';
import 'package:anuvach_mobile/reporting.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('profiles and drafts are separate for each account', () async {
    SharedPreferences.setMockInitialValues({
      'draft': jsonEncode({
        'fields': {'description': 'Saved before sign-out existed'},
        'key': 'old-key',
        'pending': null,
      }),
    });
    final prefs = await SharedPreferences.getInstance();
    await WorkProfile(prefs, 'a').save({'name': 'Asha', 'department': ' Finance '});
    expect(WorkProfile(prefs, 'a').details, {'department': 'Finance'});
    expect(WorkProfile(prefs, 'b').details, isEmpty);
    expect(
      Draft(prefs, Api(), account: 'a').fields['description'],
      'Saved before sign-out existed',
    );
    expect(Draft(prefs, Api(), account: 'b').fields['description'], '');
    expect(Draft(prefs, Api(), account: 'a').key, 'old-key');
  });

  test('assistant and report receive work details but never the name', () async {
    final sent = <Json>[];
    final prefs = await SharedPreferences.getInstance();
    final profile = WorkProfile(prefs, 'a');
    await profile.save({'name': 'Asha', 'jobRole': 'Accountant'});
    final draft = Draft(
      prefs,
      Api(
        client: MockClient((request) async {
          sent.add(jsonDecode(request.body) as Json);
          return http.Response('{"reply":"When?","unknowns":[]}', 200);
        }),
      ),
      workDetails: () => profile.details,
      profileContext: () => profile.context,
    )..update('description', 'A caller asked for a code');
    await draft.askAgent('en');
    await draft.askAgent('en');
    expect(sent.last['context'], [
      {'speaker': 'employee', 'text': '[App profile] Job role: Accountant'},
      {'speaker': 'employee', 'text': 'A caller asked for a code'},
      {'speaker': 'agent', 'text': 'When?'},
    ]);
    expect(draft.review()['workDetails'], {'jobRole': 'Accountant'});
    expect(jsonEncode([sent, draft.reviewed]), isNot(contains('Asha')));
  });

  test('context stays within the server limit of 12 turns', () {
    final turns = <Json>[
      for (var i = 0; i < 20; i++) {'speaker': 'employee', 'text': '$i'},
    ];
    final context = reportingContext(
      turns,
      profile: [
        {'speaker': 'employee', 'text': 'profile'},
      ],
    );
    expect(context, hasLength(12));
    expect(context.first['text'], 'profile');
    expect(context.last['text'], '19');
  });

  testWidgets('profile icon saves details and opens my reports', (tester) async {
    tester.view.physicalSize = const Size(360, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'consent': true});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Home(
          prefs: prefs,
          api: Api(client: MockClient((_) async => http.Response('[]', 200))),
          language: 'en',
          mode: ThemeMode.light,
          onLanguage: (_) {},
          onTheme: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Sign out'), findsNothing);
    await tester.enterText(
      find.byKey(const ValueKey('profile-department')),
      'Finance',
    );
    await tester.tap(find.text('Save profile'));
    await tester.pumpAndSettle();
    expect(find.text('Profile saved.'), findsOneWidget);
    expect(WorkProfile(prefs, 'local-demo').details, {'department': 'Finance'});
    await tester.tap(find.text('My reports'));
    await tester.pumpAndSettle();
    expect(find.text('Profile'), findsNothing);
    expect(tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value, isTrue);
  });
}
