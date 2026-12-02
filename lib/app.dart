import 'package:flutter/material.dart';
import 'core/config/app_config.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/auth_gate.dart';

class GymApp extends StatelessWidget {
  const GymApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
      title: gymName,
      debugShowCheckedModeBanner: false,
      theme: appTheme,
      home: const Gate());
}
