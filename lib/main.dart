import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/config/app_config.dart';
import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (url.isEmpty || anon.isEmpty || Uri.tryParse(url)?.scheme != 'https') {
    runApp(const MaterialApp(
        home: Scaffold(
            body: Center(
                child: Text(
                    'Configurarea serverului lipsește sau este invalidă. Contactează administratorul.')))));
    return;
  }
  try {
    await Supabase.initialize(url: url, publishableKey: anon);
  } catch (_) {
    runApp(const MaterialApp(
        home: Scaffold(
            body: Center(
                child: Text(
                    'Serverul nu poate fi inițializat. Contactează administratorul.')))));
    return;
  }
  runApp(const GymApp());
}
