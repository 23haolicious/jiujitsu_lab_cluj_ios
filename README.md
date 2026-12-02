# MMA Gym – Android

Cod orientat spre producție, fără date locale fictive sau acces fără autentificare. Nu este încă validat pentru publicare.

## Instalare
1. Instalează Flutter, Android SDK și extensiile Flutter/Dart în VS Code. Rulează `flutter doctor`.
2. Windows: `powershell -ExecutionPolicy Bypass -File .\setup.ps1`. Scriptul generează scaffoldul Android și rulează analiza.
3. Creează un proiect Supabase separat pentru sală. Execută `supabase/schema.sql` o singură dată într-un proiect nou.
4. Activează Google și Apple în Authentication > Providers și configurează credențialele OAuth. Adaugă `com.mmagym.app://login-callback` în Redirect URLs și callback-ul HTTPS indicat de Supabase la furnizori. Apple necesită credențiale developer.
5. Copiază `config.example.json` în `config.json`, completează URL-ul HTTPS și cheia publică anon/publishable, nu cheia service_role. Configurația este exclusă din Git.
6. Pornește emulatorul. Rulează `flutter run --dart-define-from-file=config.json` sau F5 în VS Code.
7. După autentificarea reală a personalului, atribuie rolul în SQL Editor pe baza UUID-ului verificat: `update public.profiles set role='owner' where id='UUID';` sau `coach`. Nu promova conturi cu istoric de sportiv. Rolurile sunt controlate de server.

## Reguli
- O prezență validă per sportiv pe zi; abonamentul expiră după o lună calendaristică, ziua expirării exclusă, fus Europe/Bucharest.
- Reînnoirea necesită aprobarea ownerului; noul abonament înlocuiește precedentul fără report. Abonamentul vechi poate fi folosit dacă este încă valid.
- QR permanent opac; poate fi copiat prin captură de ecran.
- Căutare antrenor cu minimum 3 caractere și maximum 10 rezultate; fără listă completă. Nu împiedică integral enumerarea prin căutări repetate.
- Anularea restituie ședința în abonamentul original. Logurile operațiunilor aplicației sunt scrise în backend; atribuirea manuală a rolurilor prin SQL nu este auditată de aplicație.

## Înainte de lansare
Flutter SDK nu este disponibil în mediul de generare. Nu s-a compilat sau testat pe emulator și nici schema SQL nu a fost executată pe Supabase. Verifică `flutter analyze`, build release, autentificare OAuth, camera și permisiunile RPC cu toate cele trei roluri. Configurează ID-ul unic al aplicației, redirectul aferent (inclusiv manifest), semnarea release și brandingul per sală.

Mai lipsesc: invitații antrenor, notificări push, ștergere cont și profil editabil, statusul cererilor pentru antrenor, filtre audit, paginare owner, limitarea frecvenței căutărilor, politici de confidențialitate și retenție, teste automate și configurarea iOS. Datele se actualizează la schimbarea tabului sau refresh manual. Nu publica înainte de remedierea și validarea acestor puncte.

Documentație: https://docs.flutter.dev/get-started/install ; https://supabase.com/docs/guides/auth/social-login/auth-google ; https://supabase.com/docs/guides/auth/social-login/auth-apple
