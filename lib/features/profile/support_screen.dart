import 'package:flutter/material.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  static const supportEmail = 'contact@theartofchilling.ro';
  static const phone = '0748529440';
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Contact și suport'),
      ),
      body: const Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ai nevoie de ajutor?',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16),
            Text(
              'Pentru întrebări sau probleme legate de aplicație, ne poți contacta la:',
              style: TextStyle(fontSize: 16, height: 1.5),
            ),
            SizedBox(height: 16),
            SelectableText(
              supportEmail,
              style: TextStyle(fontSize: 18),
            ),
            SizedBox(height: 16),
            Text(
              'Pentru întrebări sau probleme legate de Jiu Jitsu Lab Cluj, ne poți contacta la:',
              style: TextStyle(fontSize: 16, height: 1.5),
            ),
            SizedBox(height: 16),
            SelectableText(
              phone,
              style: TextStyle(fontSize: 18),
            ),
          ],
        ),
      ),
    );
  }
}
