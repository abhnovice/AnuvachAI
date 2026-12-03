import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'design.dart';
import 'l10n/app_localizations.dart';
import 'language.dart';
import 'new_tabs.dart';
import 'reporting.dart';

/// Details the employee saves on this device, kept separately for each account.
class WorkProfile extends ChangeNotifier {
  WorkProfile(this.prefs, String account) : key = 'work_profile_v1:$account' {
    try {
      final saved = jsonDecode(prefs.getString(key) ?? '{}') as Json;
      values = {
        for (final field in ['name', ...workDetailKeys])
          if (saved[field] case final String value) field: value,
      };
    } catch (_) {
      values = {};
    }
  }

  final SharedPreferences prefs;
  final String key;
  Map<String, String> values = {};

  /// Filled-in work details. The employee's name is never included.
  Map<String, String> get details => {
    for (final field in workDetailKeys)
      if ((values[field] ?? '').isNotEmpty) field: values[field]!,
  };

  /// Work details as the first context turn for the text and voice assistants.
  List<Json> get context => details.isEmpty
      ? []
      : [
          {
            'speaker': 'employee',
            'text':
                '[App profile] ${[for (final entry in details.entries) '${_contextLabels[entry.key]}: ${entry.value}'].join('; ')}',
          },
        ];

  Future<void> save(Map<String, String> next) async {
    final cleaned = {
      for (final entry in next.entries)
        if (entry.value.trim().isNotEmpty) entry.key: entry.value.trim(),
    };
    if (!await prefs.setString(key, jsonEncode(cleaned))) {
      throw Exception('Profile could not be saved on this device.');
    }
    values = cleaned;
    notifyListeners();
  }
}

const _contextLabels = {
  'department': 'Department',
  'location': 'Location',
  'jobRole': 'Job role',
  'device': 'Usual work device',
};

class ProfilePage extends StatefulWidget {
  const ProfilePage({
    super.key,
    required this.profile,
    required this.language,
    required this.onLanguage,
    required this.voice,
    required this.onMyReports,
    this.auth,
  });
  final WorkProfile profile;
  final String language;
  final ValueChanged<String> onLanguage;
  final ValueNotifier<String?> voice;
  final VoidCallback onMyReports;
  final FirebaseAuth? auth;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final User? user = widget.auth?.currentUser;
  late String language = widget.language;
  late final fields = {
    'name': TextEditingController(
      text: widget.profile.values['name'] ?? user?.displayName ?? '',
    ),
    for (final key in workDetailKeys)
      key: TextEditingController(text: widget.profile.values[key] ?? ''),
  };
  bool busy = false;

  @override
  void dispose() {
    for (final field in fields.values) {
      field.dispose();
    }
    super.dispose();
  }

  void notify(String message) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(message)));

  Future<void> save() async {
    final strings = AppLocalizations.of(context)!;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => busy = true);
    try {
      await widget.profile.save({
        for (final entry in fields.entries) entry.key: entry.value.text,
      });
      if (mounted) notify(strings.profileSaved);
    } catch (_) {
      if (mounted) notify(strings.profileNotSaved);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> signOut() async {
    final strings = AppLocalizations.of(context)!;
    final navigator = Navigator.of(context);
    setState(() => busy = true);
    try {
      // Forget the Google account too, so the next person can choose their own.
      await GoogleSignIn().signOut().timeout(const Duration(seconds: 5));
    } catch (_) {
      // Email accounts and devices without Google sign-in have nothing to clear.
    }
    try {
      await widget.auth!.signOut();
      navigator.popUntil((route) => route.isFirst);
    } catch (_) {
      if (!mounted) return;
      setState(() => busy = false);
      notify(strings.profileSignOutFailed);
    }
  }

  Widget field(String key, String label, {int limit = 100}) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: TextField(
      key: ValueKey('profile-$key'),
      controller: fields[key],
      enabled: !busy,
      maxLength: limit,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(labelText: label, counterText: ''),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return page(context, strings.profileTitle, [
      Row(
        children: [
          const CircleAvatar(radius: 28, child: Icon(Icons.person_rounded)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ValueListenableBuilder(
                  valueListenable: fields['name']!,
                  builder: (context, value, _) => Text(
                    value.text.trim().isEmpty
                        ? strings.uiEmployee
                        : value.text.trim(),
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                if (user?.email case final email?)
                  Text(email, textDirection: TextDirection.ltr),
              ],
            ),
          ),
        ],
      ),
      OutlinedButton.icon(
        onPressed: () {
          Navigator.pop(context);
          widget.onMyReports();
        },
        icon: const Icon(Icons.article_outlined),
        label: Text(strings.profileMyReports),
      ),
      SurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            heading(strings.profileWorkDetails),
            const SizedBox(height: 6),
            Text(strings.profileNotice, style: theme.textTheme.bodySmall),
            field('name', strings.profileName),
            for (final key in workDetailKeys)
              field(key, workDetailLabel(strings, key)),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: busy ? null : save,
              child: Text(strings.profileSave),
            ),
          ],
        ),
      ),
      SurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            heading(strings.settings),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              isExpanded: true,
              itemHeight: null,
              initialValue: language,
              decoration: InputDecoration(labelText: strings.language),
              items: [
                for (final entry in languages.entries)
                  DropdownMenuItem(value: entry.key, child: Text(entry.value)),
              ],
              onChanged: (value) {
                if (value == null) return;
                setState(() => language = value);
                widget.onLanguage(value);
              },
            ),
            const SizedBox(height: 16),
            VoicePicker(voice: widget.voice),
          ],
        ),
      ),
      if (widget.auth != null)
        OutlinedButton.icon(
          onPressed: busy ? null : signOut,
          icon: const Icon(Icons.logout_rounded),
          label: Text(strings.profileSignOut),
        ),
    ]);
  }
}
