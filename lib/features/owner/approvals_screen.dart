import 'package:flutter/material.dart';
import '../../core/services/supabase_service.dart';
import '../../core/utils/data_utils.dart';
import '../../shared/widgets/common_widgets.dart';

class Approvals extends StatefulWidget {
  const Approvals({super.key});
  @override
  State<Approvals> createState() => _ApprovalsState();
}

class _ApprovalsState extends State<Approvals> {
  bool busy = false;
  Future<void> review(String id, bool approve) async {
    setState(() => busy = true);
    try {
      await store.call('review_request', {'p_id': id, 'p_approve': approve});
    } catch (e) {
      if (mounted) message(context, e);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext c) => Load(
      future: store.call('requests_list'),
      builder: (v) => ListView(padding: const EdgeInsets.all(12), children: [
            if (listOf(v).isEmpty) const Text('Nicio cerere'),
            for (final r in listOf(v))
              Card(
                  child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(r['name']),
                            Text(
                                '${r['total']} antrenamente • ${fmt(r['renewed'])} • ${r['status']}'),
                            if (r['status'] == 'pending')
                              Row(children: [
                                TextButton(
                                    onPressed: busy
                                        ? null
                                        : () => review(r['id'], false),
                                    child: const Text('Respinge')),
                                FilledButton(
                                    onPressed: busy
                                        ? null
                                        : () => review(r['id'], true),
                                    child: const Text('Aprobă'))
                              ])
                          ])))
          ]));
}
