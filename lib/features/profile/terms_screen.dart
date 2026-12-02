import 'package:flutter/material.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  static const content = '''
TERMENI ȘI CONDIȚII

1. Scopul aplicației

Aplicația Jiu Jitsu Lab permite gestionarea abonamentelor și consultarea istoricului prezențelor.

2. Contul utilizatorului

Utilizatorii sunt responsabili pentru securitatea propriului cont.

3. Abonamente și prezențe

Abonamentele și prezențele sunt gestionate de personalul autorizat al sălii.

Aplicația nu procesează plăți online.

4. Codul QR

Codul QR este personal și nu trebuie distribuit altor persoane.

5. Disponibilitate

Aplicația poate fi temporar indisponibilă din motive tehnice sau de mentenanță.

6. Contact

Pentru întrebări sau probleme, utilizați secțiunea Contact și suport.
''';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Termeni și condiții'),
      ),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: SelectableText(
          content,
          style: TextStyle(
            fontSize: 16,
            height: 1.6,
          ),
        ),
      ),
    );
  }
}
