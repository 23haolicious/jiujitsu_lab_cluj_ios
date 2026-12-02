import 'package:flutter/material.dart';
import '../core/config/app_config.dart';
import '../features/member/member_home.dart';
import '../features/coach/coach_home.dart';
import '../features/owner/owner_dashboard.dart';
import '../features/members/member_search.dart';
import '../features/coach/qr_scanner.dart';
import '../features/attendance/history_screen.dart';
import '../features/owner/approvals_screen.dart';
import '../features/profile/profile_screen.dart';

class Shell extends StatefulWidget {
  final String role, id;
  final Future<void> Function() logout;

  const Shell({
    super.key,
    required this.role,
    required this.id,
    required this.logout,
  });

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int tab = 0;
  int rev = 0;

  void refresh() => setState(() => rev++);

  @override
  Widget build(BuildContext c) {
    final r = widget.role;

    final pages = r == 'member'
        ? ['Acasă', 'Istoric', 'Profil']
        : r == 'coach'
            ? ['Acasă', 'Caută', 'Scanare', 'Istoric', 'Profil']
            : ['Acasă', 'Sportivi', 'Scanare', 'Aprobări', 'Profil'];

    final icons = r == 'member'
        ? [
            Icons.home,
            Icons.history,
            Icons.person,
          ]
        : r == 'coach'
            ? [
                Icons.home,
                Icons.search,
                Icons.qr_code_scanner,
                Icons.calendar_month,
                Icons.person,
              ]
            : [
                Icons.home,
                Icons.people,
                Icons.qr_code_scanner,
                Icons.check_circle_outline,
                Icons.person,
              ];

    Widget body;
    final name = pages[tab];

    switch (name) {
      case 'Acasă':
        body = r == 'member'
            ? MemberHome(id: widget.id)
            : r == 'owner'
                ? OwnerHome(
                    scan: () => setState(() => tab = 2),
                    openApprovals: () => setState(() => tab = 3),
                  )
                : CoachHome(
                    scan: () => setState(() => tab = 2),
                  );
        break;

      case 'Caută':
      case 'Sportivi':
        body = MemberSearch(owner: r == 'owner');
        break;

      case 'Scanare':
        body = Scanner(onDone: refresh);
        break;

      case 'Istoric':
        body = History(
          member: r == 'member' ? widget.id : null,
        );
        break;

      case 'Aprobări':
        body = const Approvals();
        break;

      default:
        body = Profile(
          role: r,
          logout: widget.logout,
        );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('$gymName · $name'),
        actions: [
          IconButton(
            onPressed: refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: KeyedSubtree(
        key: ValueKey('$tab-$rev'),
        child: body,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) {
          setState(() => tab = i);
        },
        destinations: [
          for (int i = 0; i < pages.length; i++)
            NavigationDestination(
              icon: Icon(icons[i]),
              label: pages[i],
            ),
        ],
      ),
    );
  }
}
