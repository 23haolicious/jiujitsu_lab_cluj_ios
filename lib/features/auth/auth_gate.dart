import 'dart:async';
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
  bool registering = false;
  bool recovering = false;
  final nameController = TextEditingController();
  final confirmationController = TextEditingController();
  bool obscurePassword = true;
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final emailFormKey = GlobalKey<FormState>();
  int generation = 0;
  StreamSubscription<AuthState>? subscription;
  @override
  void initState() {
    super.initState();
    subscription = store.db.auth.onAuthStateChange.listen((state) {
      if (state.event == AuthChangeEvent.passwordRecovery && mounted) {
        generation++;
        setState(() {
          recovering = true;
          busy = false;
          role = null;
          id = null;
          passwordController.clear();
          confirmationController.clear();
        });
      } else if (!recovering) {
        load();
      }
    },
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
    nameController.dispose();
    confirmationController.dispose();
    super.dispose();
  }

  Future<void> load() async {
    if (recovering) return;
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

  Future<void> login(OAuthProvider provider) async {
    try {
      await store.db.auth.signInWithOAuth(provider, redirectTo: redirect);
    } catch (_) {
      if (mounted) message(context, 'Autentificarea nu a reușit.');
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
      if (registering) {
        final response = await store.db.auth.signUp(
          email: emailController.text.trim(),
          password: passwordController.text,
          data: {'full_name': nameController.text.trim()},
          emailRedirectTo: redirect,
        );
        if (mounted && response.session == null) {
          message(context, 'Verifică emailul pentru confirmarea contului.');
        }
      } else {
        await store.db.auth.signInWithPassword(
          email: emailController.text.trim(),
          password: passwordController.text,
        );
      }
      if (mounted) {
        emailController.clear();
        passwordController.clear();
        setState(() {
          emailLoginVisible = false;
          registering = false;
          nameController.clear();
          confirmationController.clear();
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

  Future<void> requestReset() async {
    final email = emailController.text.trim();
    if (signingIn) return;
    if (!email.contains('@')) {
      message(context, 'Introdu adresa de email pentru recuperarea parolei.');
      return;
    }
    setState(() => signingIn = true);
    try {
      await store.db.auth.resetPasswordForEmail(email, redirectTo: redirect);
      if (mounted) {
        message(context, 'Dacă există un cont, verifică emailul pentru resetarea parolei.');
      }
    } catch (_) {
      if (mounted) message(context, 'Solicitarea nu a putut fi trimisă. Încearcă din nou.');
    } finally {
      if (mounted) setState(() => signingIn = false);
    }
  }

  Future<void> saveNewPassword() async {
    if (signingIn || !(emailFormKey.currentState?.validate() ?? false)) return;
    setState(() => signingIn = true);
    try {
      await store.db.auth.updateUser(UserAttributes(password: passwordController.text));
      if (!mounted) return;
      passwordController.clear();
      confirmationController.clear();
      await store.db.auth.signOut();
      if (!mounted) return;
      setState(() {
        recovering = false;
        registering = false;
        emailLoginVisible = true;
      });
      message(context, 'Parola a fost schimbată. Autentifică-te din nou.');
      await load();
    } catch (_) {
      if (mounted) message(context, 'Parola nu a putut fi schimbată. Încearcă din nou.');
    } finally {
      if (mounted) setState(() => signingIn = false);
    }
  }

  Widget passwordConfirmation() => TextFormField(
    controller: confirmationController,
    enabled: !signingIn,
    obscureText: recovering || obscurePassword,
    autocorrect: false,
    enableSuggestions: false,
    decoration: const InputDecoration(labelText: 'Confirmă parola'),
    validator: (value) => value != passwordController.text ? 'Parolele nu coincid.' : null,
  );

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
    if (recovering) {
      return Scaffold(
        appBar: AppBar(title: const Text('Resetare parolă')),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: emailFormKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: passwordController,
                    enabled: !signingIn,
                    obscureText: true,
                    autocorrect: false,
                    enableSuggestions: false,
                    decoration: const InputDecoration(labelText: 'Parolă nouă'),
                    validator: (value) => (value == null || value.length < 8) ? 'Minimum 8 caractere.' : null,
                  ),
                  const SizedBox(height: 12),
                  passwordConfirmation(),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: signingIn ? null : saveNewPassword,
                    child: const Text('Salvează parola'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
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
                            onPressed: signingIn ? null : () => login(OAuthProvider.google),
                            child: const Text('Continuă cu Google')),
                        if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS)
                          OutlinedButton(
                              onPressed: signingIn ? null : () => login(OAuthProvider.apple),
                              child: const Text('Continuă cu Apple')),
                        TextButton(
                          onPressed: signingIn ? null : () => setState(() {
                            emailLoginVisible = !emailLoginVisible;
                            if (!emailLoginVisible) {
                              passwordController.clear();
                              confirmationController.clear();
                              registering = false;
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
                                  if (registering) ...[
                                    TextFormField(
                                      controller: nameController,
                                      enabled: !signingIn,
                                      textCapitalization: TextCapitalization.words,
                                      decoration: const InputDecoration(labelText: 'Nume și prenume'),
                                      validator: (value) => (value == null || value.trim().isEmpty) ? 'Introdu numele.' : null,
                                    ),
                                    const SizedBox(height: 12),
                                  ],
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
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Introdu parola.';
                                      }
                                      if (registering && value.length < 8) {
                                        return 'Minimum 8 caractere.';
                                      }
                                      return null;
                                    },
                                  ),
                                  if (registering) ...[
                                    const SizedBox(height: 12),
                                    passwordConfirmation(),
                                  ],
                                  const SizedBox(height: 16),
                                  FilledButton(
                                    onPressed: signingIn ? null : loginWithEmail,
                                    child: Text(signingIn ? 'Se procesează...' : registering ? 'Creează cont' : 'Autentificare'),
                                  ),
                                  TextButton(
                                    onPressed: signingIn ? null : () => setState(() {
                                      registering = !registering;
                                      passwordController.clear();
                                      confirmationController.clear();
                                    }),
                                    child: Text(registering ? 'Ai deja cont? Autentifică-te' : 'Nu ai cont? Creează cont'),
                                  ),
                                  if (!registering)
                                    TextButton(
                                      onPressed: signingIn ? null : requestReset,
                                      child: const Text('Am uitat parola'),
                                    ),
                                ],
                              ),
                            ),
                          ),
                      ]
                    ]))));
  }
}
