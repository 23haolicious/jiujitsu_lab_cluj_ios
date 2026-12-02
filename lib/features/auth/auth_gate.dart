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
                            onPressed: () => login(OAuthProvider.google),
                            child: const Text('Continuă cu Google')),
                        if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS)
                          OutlinedButton(
                              onPressed: () => login(OAuthProvider.apple),
                              child: const Text('Continuă cu Apple'))
                      ]
                    ]))));
  }
}
