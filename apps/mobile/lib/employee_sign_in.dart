import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'design.dart';

class EmployeeSignIn extends StatefulWidget {
  const EmployeeSignIn({super.key, required this.auth});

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
                            'Get security guidance and report incidents.',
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
                            label: const Text('Sign in with Google'),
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
                                  ? 'Hide demo sign-in'
                                  : 'Firebase demo sign-in',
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
                                    decoration: const InputDecoration(
                                      labelText: 'Email',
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
                                    decoration: const InputDecoration(
                                      labelText: 'Password',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            FilledButton(
                              onPressed: busy ? null : () => signIn(),
                              child: const Text('Sign in to demo'),
                            ),
                          ],
                          if (busy) const LinearProgressIndicator(),
                          if (error case final message?)
                            Semantics(
                              liveRegion: true,
                              child: Text(
                                message,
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
