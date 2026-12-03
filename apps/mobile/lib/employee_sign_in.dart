import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'design.dart';
import 'l10n/app_localizations.dart';
import 'localized_message.dart';
import 'new_tabs.dart';

class EmployeeSignIn extends StatefulWidget {
  const EmployeeSignIn({
    super.key,
    required this.auth,
    required this.language,
    required this.onLanguage,
    required this.voice,
  });
  final ValueNotifier<String?> voice;
  final String language;
  final ValueChanged<String> onLanguage;

  final FirebaseAuth auth;

  @override
  State<EmployeeSignIn> createState() => _EmployeeSignInState();
}

class _EmployeeSignInState extends State<EmployeeSignIn> {
  final email = TextEditingController();
  final password = TextEditingController();
  bool busy = false;
  bool showDemo = false;
  String? error;

  Future<void> signIn({bool google = false}) async {
    if (busy) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      if (google) {
        const iosClientId = String.fromEnvironment('GOOGLE_IOS_CLIENT_ID');
        if (Platform.isIOS && iosClientId.isEmpty) {
          throw StateError('Google sign-in is not configured for iOS.');
        }
        final account = await GoogleSignIn(
          clientId: Platform.isIOS ? iosClientId : null,
        ).signIn();
        if (account == null) return;
        final tokens = await account.authentication;
        await widget.auth.signInWithCredential(
          GoogleAuthProvider.credential(
            idToken: tokens.idToken,
            accessToken: tokens.accessToken,
          ),
        );
      } else {
        await widget.auth.signInWithEmailAndPassword(
          email: email.text.trim(),
          password: password.text,
        );
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => error = google
              ? 'Google sign-in is unavailable. Use Firebase demo sign-in or contact your administrator.'
              : 'Could not sign in. Check your demo account details.',
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = anuvachDarkTheme();
    return Theme(
      data: theme,
      child: Scaffold(
        appBar: AppBar(
          actions: [
            LanguageButton(
              language: widget.language,
              onLanguage: widget.onLanguage,
              voice: widget.voice,
            ),
          ],
        ),
        body: SafeArea(
          child: CustomScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Spacer(),
                          const Center(child: BrandMark(size: 96)),
                          const SizedBox(height: 22),
                          Text(
                            'Anuvach',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            AppLocalizations.of(context)!.uiSignInTagline,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium,
                          ),
                          const Spacer(),
                          FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: const Color(0xff18252c),
                            ),
                            onPressed: busy ? null : () => signIn(google: true),
                            icon: const Icon(Icons.account_circle_outlined),
                            label: Text(AppLocalizations.of(context)!.uiSignInGoogle),
                          ),
                          TextButton(
                            onPressed: busy
                                ? null
                                : () => setState(() {
                                    showDemo = !showDemo;
                                    error = null;
                                  }),
                            child: Text(
                              showDemo
                                  ? AppLocalizations.of(context)!.uiHideDemoSignIn
                                  : AppLocalizations.of(context)!.uiShowDemoSignIn,
                            ),
                          ),
                          if (showDemo) ...[
                            AutofillGroup(
                              child: Column(
                                children: [
                                  TextField(
                                    controller: email,
                                    keyboardType: TextInputType.emailAddress,
                                    autofillHints: const [
                                      AutofillHints.username,
                                    ],
                                    decoration: InputDecoration(
                                      labelText: AppLocalizations.of(context)!.uiEmail,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  TextField(
                                    controller: password,
                                    obscureText: true,
                                    autofillHints: const [
                                      AutofillHints.password,
                                    ],
                                    textInputAction: TextInputAction.done,
                                    onSubmitted: (_) => signIn(),
                                    decoration: InputDecoration(
                                      labelText: AppLocalizations.of(context)!.uiPassword,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            FilledButton(
                              onPressed: busy ? null : () => signIn(),
                              child: Text(AppLocalizations.of(context)!.uiSignInDemo),
                            ),
                          ],
                          if (busy) const LinearProgressIndicator(),
                          if (error case final message?)
                            Semantics(
                              liveRegion: true,
                              child: Text(
                                localizeMessage(AppLocalizations.of(context), message),
                                style: TextStyle(
                                  color: theme.colorScheme.error,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
