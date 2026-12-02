import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'privacy_screen.dart';
import 'terms_screen.dart';
import 'support_screen.dart';

class Profile extends StatelessWidget {
  final String role;
  final Future<void> Function() logout;

  const Profile({
    super.key,
    required this.role,
    required this.logout,
  });

  String get roleName {
    switch (role) {
      case 'owner':
        return 'Administrator';
      case 'coach':
        return 'Antrenor';
      case 'member':
        return 'Sportiv';
      default:
        return 'Utilizator';
    }
  }

  Future<void> confirmDeleteAccount(
    BuildContext context,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Ștergere definitivă cont'),
        content: const Text(
          'Contul, abonamentele și istoricul personal '
          'vor fi șterse definitiv.\n\n'
          'Această acțiune este ireversibilă.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Anulează'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Șterge definitiv'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    try {
      await Supabase.instance.client.rpc(
        'delete_my_account',
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
      return;
    }

    await logout();
  }

  Future<void> confirmLogout(
    BuildContext context,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Deconectare'),
        content: const Text(
          'Sigur dorești să te deconectezi?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Anulează'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Deconectare'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await logout();
    }
  }

  Widget sectionTitle(
    BuildContext context,
    String text,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 20, 8, 8),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 1,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    final metadata = user?.userMetadata ?? {};

    final name = metadata['full_name'] ?? metadata['name'] ?? 'Utilizator';

    final email = user?.email ?? '';

    final avatar = metadata['avatar_url'] ?? metadata['picture'];

    final primary = Theme.of(context).colorScheme.primary;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SizedBox(height: 20),
        Center(
          child: CircleAvatar(
            radius: 48,
            backgroundColor: const Color(0xFF222222),
            foregroundImage: avatar is String && avatar.isNotEmpty
                ? NetworkImage(avatar)
                : null,
            child: const Icon(
              Icons.person,
              size: 48,
              color: Colors.white70,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: Text(
            name.toString(),
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              roleName,
              style: TextStyle(
                color: primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.person_outline),
                title: const Text('Nume'),
                subtitle: Text(name.toString()),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.email_outlined),
                title: const Text('Email'),
                subtitle: Text(email),
              ),
            ],
          ),
        ),
        sectionTitle(context, 'Informații'),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.privacy_tip_outlined),
                title: const Text(
                  'Politica de confidențialitate',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const PrivacyScreen(),
                  ),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.description_outlined),
                title: const Text('Termeni și condiții'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const TermsScreen(),
                  ),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.support_agent),
                title: const Text('Contact și suport'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const SupportScreen(),
                  ),
                ),
              ),
            ],
          ),
        ),
        sectionTitle(context, 'Administrare cont'),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: Icon(
                  Icons.logout,
                  color: primary,
                ),
                title: Text(
                  'Deconectare',
                  style: TextStyle(color: primary),
                ),
                onTap: () => confirmLogout(context),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(
                  Icons.delete_outline,
                  color: Colors.red,
                ),
                title: const Text(
                  'Ștergere cont',
                  style: TextStyle(color: Colors.red),
                ),
                onTap: () => confirmDeleteAccount(context),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        FutureBuilder<PackageInfo>(
          future: PackageInfo.fromPlatform(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const SizedBox.shrink();
            }

            return Center(
              child: Text(
                'Versiunea ${snapshot.data!.version}',
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
