import 'package:flutter/material.dart';
import '../../core/services/supabase_service.dart';
import '../../core/utils/data_utils.dart';
import '../../shared/widgets/common_widgets.dart';
import 'member_details.dart';

class MemberSearch extends StatefulWidget {
  final bool owner;
  const MemberSearch({super.key, required this.owner});
  @override
  State<MemberSearch> createState() => _MemberSearchState();
}

class _MemberSearchState extends State<MemberSearch> {
  String q = '';
  @override
  Widget build(BuildContext c) => Column(children: [
        Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
                decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Nume sau prenume'),
                onChanged: (v) => setState(() => q = v.trim()))),
        Expanded(
            child: q.length < 3 && !widget.owner
                ? const Center(child: Text('Introdu minimum 3 caractere'))
                : Load(
                    future: store.call(
                        q.length < 3 ? 'all_members' : 'search_members',
                        q.length < 3 ? {} : {'p_query': q}),
                    builder: (v) => ListView(children: [
                          for (final m in listOf(v))
                            ListTile(
                                title: Text(m['name']),
                                subtitle: Text(
                                    '${m['remaining'] ?? 0}/${m['total'] ?? 0} antrenamente'),
                                onTap: () => Navigator.push(
                                        c,
                                        MaterialPageRoute(
                                            builder: (_) =>
                                                MemberDetail(id: m['id'])))
                                    .then((_) => setState(() {})))
                        ])))
      ]);
}
