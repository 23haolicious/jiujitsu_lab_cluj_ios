import 'package:flutter/material.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  static const content = '''
POLITICA DE CONFIDENȚIALITATE

1. Informații generale

Aplicația Jiu Jitsu Lab este destinată gestionării abonamentelor și prezențelor la antrenamente.

2. Date colectate

Aplicația prelucrează următoarele date:
• Nume și prenume;
• Adresă de email;
• Fotografie de profil, dacă este disponibilă;
• Informații despre abonament;
• Istoricul prezențelor la antrenamente.

3. Utilizarea datelor

Datele sunt utilizate pentru autentificare, administrarea contului, gestionarea abonamentelor și înregistrarea prezențelor.

4. Stocarea și securitatea datelor

Datele sunt stocate prin intermediul serviciului Supabase. Accesul la informații este gestionat în funcție de rolul utilizatorului.

5. Partajarea datelor

Datele necesare administrării abonamentelor și prezențelor sunt accesibile personalului autorizat al sălii. Datele sunt prelucrate și de furnizorii serviciilor tehnice necesare funcționării aplicației.

6. Drepturile utilizatorului

Utilizatorii pot solicita accesul, rectificarea, ștergerea, restricționarea sau portabilitatea datelor, precum și exercitarea celorlalte drepturi prevăzute de legislația aplicabilă.

7. Contact

Pentru întrebări privind datele personale, utilizați secțiunea Contact și suport din aplicație.
''';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Politica de confidențialitate'),
      ),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: SelectableText(
          content,
          style: TextStyle(fontSize: 16, height: 1.6),
        ),
      ),
    );
  }
}
