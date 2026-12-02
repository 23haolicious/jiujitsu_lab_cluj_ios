import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/services/supabase_service.dart';
import '../../core/utils/data_utils.dart';
import '../../shared/widgets/common_widgets.dart';

class History extends StatefulWidget {
  final String? member;

  const History({super.key, this.member});

  @override
  State<History> createState() => _HistoryState();
}

class _HistoryState extends State<History> {
  DateTime date = DateTime.now();
  bool busy = false;

  Future<void> cancelAttendance(dynamic id) async {
    if (busy) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Anulezi prezența?'),
        content: const Text(
          'Antrenamentul va fi restituit abonamentului.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Nu'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Da'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted || busy) return;

    setState(() => busy = true);

    try {
      await store.call('cancel_attendance', {
        'p_id': id,
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Prezență anulată. Antrenament restituit.',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } on PostgrestException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.code == 'P0001' ? e.message : 'Prezența nu a putut fi anulată.',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('A apărut o eroare.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext c) => Column(
        children: [
          if (widget.member == null)
            ListTile(
              title: Text(df.format(date)),
              trailing: const Icon(Icons.calendar_month),
              onTap: () async {
                final d = await showDatePicker(
                  context: c,
                  initialDate: date,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );

                if (d != null && mounted) {
                  setState(() => date = d);
                }
              },
            ),
          if (busy) const LinearProgressIndicator(),
          Expanded(
            child: Load(
              future: widget.member == null
                  ? store.call('history', {
                      'p_date': day(date),
                    })
                  : store.call('member_history', {
                      'p_member': widget.member,
                    }),
              builder: (v) => ListView(
                children: [
                  if (listOf(v).isEmpty)
                    const ListTile(
                      title: Text('Nicio prezență'),
                    ),
                  for (final a in listOf(v))
                    ListTile(
                      leading: Icon(
                        a['cancelled'] == true
                            ? Icons.cancel_outlined
                            : Icons.check_circle_outline,
                        color: a['cancelled'] == true
                            ? Colors.redAccent
                            : Colors.greenAccent,
                      ),
                      title: Text(
                        a['name'] ?? 'Antrenament',
                      ),
                      subtitle: Text(
                        '${fmt(a['scanned_at'])} • '
                        '${a['cancelled'] == true ? 'Anulată' : DateFormat('HH:mm').format(DateTime.parse(a['scanned_at']).toLocal())}',
                      ),
                      trailing: widget.member == null && a['cancelled'] != true
                          ? IconButton(
                              tooltip: 'Anulează prezența',
                              icon: const Icon(
                                Icons.undo,
                                color: Colors.redAccent,
                              ),
                              onPressed:
                                  busy ? null : () => cancelAttendance(a['id']),
                            )
                          : null,
                    ),
                ],
              ),
            ),
          ),
        ],
      );
}
