import 'dart:async';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/config/app_config.dart';
import '../../core/utils/data_utils.dart';
import '../../core/services/supabase_service.dart';
import '../../shared/widgets/common_widgets.dart';
import '../../navigation/app_shell.dart';

class Gate extends StatefulWidget {
  const Gate({super.key});
  @override
  State<Gate> createState() => _GateState();
}

class _GateState extends State<Gate> {
  String? role, id, error;
  bool busy = true;
  bool emailLoginVisible = false;
  bool signingIn = false;
  bool obscurePassword = true;
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final emailFormKey = GlobalKey<FormState>();
  int generation = 0;
  StreamSubscription<AuthState>? subscription;
  @override
  void initState() {
    super.initState();
    subscription = store.db.auth.onAuthStateChange.listen((_) => load(),
        onError: (Object e) {
      if (mounted) {
        setState(() {
          busy = false;
          error = 'Autentificarea a eșuat. Încearcă din nou.';
        });
      }
    });
    load();
  }

  @override
  void dispose() {
    subscription?.cancel();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> load() async {
    final g = ++generation;
    final user = store.db.auth.currentUser;
    if (!mounted) return;
    setState(() {
      role = null;
      id = null;
      error = null;
      busy = user != null;
    });
    if (user == null) return;
    passwordController.clear();
    try {
      final p = mapOf(await store.call('my_profile'));
      if (!['member', 'coach', 'owner'].contains(p['role']) ||
          p['id'] != user.id) {
        throw StateError('Profil invalid');
      }
      if (mounted && g == generation) {
        setState(() {
          role = p['role'] as String;
          id = user.id;
          busy = false;
        });
      }
    } catch (_) {
      if (mounted && g == generation) {
        setState(() {
          busy = false;
          error = 'Profilul nu poate fi încărcat. Încearcă din nou.';
        });
      }
    }
  }

  static Future<void>? _googleInitialization;

  Future<void> loginWithGoogle() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) {
      await login(OAuthProvider.google);
      return;
    }
    if (signingIn) return;
    setState(() {
      signingIn = true;
      error = null;
    });
    try {
      final google = GoogleSignIn.instance;
      await (_googleInitialization ??= google.initialize(
        clientId: '15966711080-rmelbefarcjsh6nlt6hsi7cbeu4gna1u.apps.googleusercontent.com',
        serverClientId: '15966711080-ktvatkj4r6evc54fe5915eisuq5k97av.apps.googleusercontent.com',
      ));
      final account = await google.authenticate();
      const scopes = ['email', 'profile'];
      final authorization =
          await account.authorizationClient.authorizationForScopes(scopes) ??
          await account.authorizationClient.authorizeScopes(scopes);
      final token = account.authentication.idToken;
      if (token == null) throw StateError('Google ID token missing');
      await store.db.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: token,
        accessToken: authorization.accessToken,
      );
    } on GoogleSignInException catch (e) {
      debugPrint('Google Sign-In SDK error: ${e.code}');
      if (e.code != GoogleSignInExceptionCode.canceled &&
          mounted && store.db.auth.currentSession == null) {
        message(context, 'Autentificarea cu Google nu a reușit.');
      }
    } on AuthException catch (e) {
      debugPrint('Google Supabase Auth error: ${e.statusCode} ${e.code} ${e.message}');
      if (mounted && store.db.auth.currentSession == null) {
        message(context, 'Autentificarea cu Google nu a reușit.');
      }
    } catch (e) {
      debugPrint('Google Sign-In unexpected error: ${e.runtimeType}');
      if (mounted && store.db.auth.currentSession == null) {
        message(context, 'Autentificarea cu Google nu a reușit.');
      }
    } finally {
      if (mounted) setState(() => signingIn = false);
    }
  }

  Future<void> login(OAuthProvider provider) async {
    try {
      await store.db.auth.signInWithOAuth(provider, redirectTo: redirect);
    } catch (_) {
      if (mounted && store.db.auth.currentSession == null) {
        message(context, 'Autentificarea nu a reușit.');
      }
    }
  }

  Future<void> loginWithApple() async {
    if (signingIn) return;
    setState(() => signingIn = true);
    try {
      final rawNonce = store.db.auth.generateRawNonce();
      final hashedNonce = sha256.convert(utf8.encode(rawNonce)).toString();
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: hashedNonce,
      );
      final token = credential.identityToken;
      if (token == null) throw StateError('Apple ID token missing');
      await store.db.auth.signInWithIdToken(
        provider: OAuthProvider.apple,
        idToken: token,
        nonce: rawNonce,
      );
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code != AuthorizationErrorCode.canceled && mounted) {
        message(context, 'Autentificarea cu Apple nu a reușit.');
      }
    } catch (_) {
      if (mounted) message(context, 'Autentificarea cu Apple nu a reușit.');
    } finally {
      if (mounted) setState(() => signingIn = false);
    }
  }

  Future<void> loginWithEmail() async {
    if (signingIn || !(emailFormKey.currentState?.validate() ?? false)) {
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      signingIn = true;
      error = null;
    });
    try {
      await store.db.auth.signInWithPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
      );
      if (mounted) {
        emailController.clear();
        passwordController.clear();
        setState(() {
          emailLoginVisible = false;
          obscurePassword = true;
        });
      }
    } catch (_) {
      if (mounted) {
        message(context, 'Autentificarea nu a reușit. Verifică datele și încearcă din nou.');
      }
    } finally {
      if (mounted) setState(() => signingIn = false);
    }
  }

  Future<void> logout() async {
    try {
      await store.db.auth.signOut();
      await load();
    } catch (_) {
      if (mounted) message(context, 'Deconectarea nu a reușit.');
    }
  }

  @override
  Widget build(BuildContext c) {
    if (role != null && id != null) {
      return Shell(role: role!, id: id!, logout: logout);
    }
    return Scaffold(
        body: Center(
            child: SingleChildScrollView(
                padding: const EdgeInsets.all(32),
                child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Image.asset(
                        'lib/assets/images/logo.png',
                        width: 180,
                        height: 180,
                        fit: BoxFit.contain,
                      ),
                      Text(gymName,
                          textAlign: TextAlign.center,
                          style: Theme.of(c).textTheme.headlineLarge),
                      const SizedBox(height: 24),
                      if (busy)
                        const Center(child: CircularProgressIndicator())
                      else if (store.db.auth.currentUser != null) ...[
                        Text(error ?? 'Profil indisponibil'),
                        FilledButton(
                            onPressed: load, child: const Text('Reîncearcă')),
                        OutlinedButton(
                            onPressed: logout, child: const Text('Deconectare'))
                      ] else ...[
                        if (error != null) Text(error!),
                        FilledButton(
                            onPressed: signingIn ? null : loginWithGoogle,
                            child: const Text('Continuă cu Google')),
                        if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS)
                          OutlinedButton(
                              onPressed: signingIn ? null : loginWithApple,
                              child: const Text('Continuă cu Apple')),
                        TextButton(
                          onPressed: signingIn ? null : () => setState(() {
                            emailLoginVisible = !emailLoginVisible;
                            if (!emailLoginVisible) {
                              passwordController.clear();
                            }
                          }),
                          child: Text(emailLoginVisible ? 'Ascunde autentificarea cu email' : 'Continuă cu email'),
                        ),
                        if (emailLoginVisible)
                          Form(
                            key: emailFormKey,
                            child: AutofillGroup(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  TextFormField(
                                    controller: emailController,
                                    enabled: !signingIn,
                                    keyboardType: TextInputType.emailAddress,
                                    textInputAction: TextInputAction.next,
                                    autofillHints: const [AutofillHints.email],
                                    autocorrect: false,
                                    decoration: const InputDecoration(labelText: 'Email'),
                                    validator: (value) => (value == null || !value.trim().contains('@')) ? 'Introdu o adresă de email validă.' : null,
                                  ),
                                  const SizedBox(height: 12),
                                  TextFormField(
                                    controller: passwordController,
                                    enabled: !signingIn,
                                    obscureText: obscurePassword,
                                    autocorrect: false,
                                    enableSuggestions: false,
                                    autofillHints: const [AutofillHints.password],
                                    textInputAction: TextInputAction.done,
                                    onFieldSubmitted: (_) => loginWithEmail(),
                                    decoration: InputDecoration(
                                      labelText: 'Parolă',
                                      suffixIcon: IconButton(
                                        tooltip: obscurePassword ? 'Arată parola' : 'Ascunde parola',
                                        onPressed: () => setState(() => obscurePassword = !obscurePassword),
                                        icon: Icon(obscurePassword ? Icons.visibility : Icons.visibility_off),
                                      ),
                                    ),
                                    validator: (value) => (value == null || value.isEmpty) ? 'Introdu parola.' : null,
                                  ),
                                  const SizedBox(height: 16),
                                  FilledButton(
                                    onPressed: signingIn ? null : loginWithEmail,
                                    child: Text(signingIn ? 'Se autentifică...' : 'Autentificare'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ]
                    ]))));
  }
}
