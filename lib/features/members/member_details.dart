import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/services/supabase_service.dart';
import '../../core/utils/data_utils.dart';
import '../../shared/widgets/common_widgets.dart';
import '../attendance/history_screen.dart';

class MemberDetail extends StatefulWidget {
  final String id;

  const MemberDetail({
    super.key,
    required this.id,
  });

  @override
  State<MemberDetail> createState() => _MemberDetailState();
}

class _MemberDetailState extends State<MemberDetail> {
  final total = TextEditingController(text: '12');
  DateTime date = DateTime.now();
  bool busy = false;

  @override
  void dispose() {
    total.dispose();
    super.dispose();
  }

  // Cerere de reinnoire abonament
  Future<void> submit() async {
    if (busy) return;

    final n = int.tryParse(total.text);

    if (n == null || n <= 0) {
      message(context, 'Număr invalid');
      return;
    }

    setState(() => busy = true);

    try {
      await store.call('request_subscription', {
        'p_member': widget.id,
        'p_total': n,
        'p_renewed': day(date),
      });

      if (mounted) {
        message(context, 'Cerere trimisă spre aprobare');
      }
    } on PostgrestException catch (e) {
      if (mounted) {
        message(
          context,
          e.code == 'P0001' ? e.message : 'Cererea nu a putut fi trimisă.',
        );
      }
    } catch (_) {
      if (mounted) {
        message(context, 'A apărut o eroare.');
      }
    } finally {
      if (mounted) {
        setState(() => busy = false);
      }
    }
  }

  // Inregistrare prezenta manuala
  Future<void> manualCheckIn(String name) async {
    if (busy) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Confirmi prezența?'),
        content: Text(
          '$name\n\n'
          'Va fi consumat un antrenament din abonament.',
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
      final m = mapOf(
        await store.call(
          'manual_check_in',
          {'p_member': widget.id},
        ),
      );

      if (!mounted) return;

      message(
        context,
        'Prezență confirmată. '
        '${m['remaining']} antrenamente rămase.',
      );
    } on PostgrestException catch (e) {
      if (!mounted) return;

      message(
        context,
        e.code == '23505'
            ? 'Prezența a fost deja înregistrată astăzi.'
            : e.code == 'P0001'
                ? e.message
                : 'Prezența nu a putut fi înregistrată.',
      );
    } catch (_) {
      if (mounted) {
        message(context, 'A apărut o eroare.');
      }
    } finally {
      if (mounted) {
        setState(() => busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext c) => Scaffold(
        appBar: AppBar(
          title: const Text('Sportiv'),
        ),
        body: Load(
          future: store.call(
            'member_detail',
            {'p_member': widget.id},
          ),
          builder: (v) {
            final m = mapOf(v);

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  m['name'],
                  style: Theme.of(c).textTheme.headlineSmall,
                ),
                counters(m),
                Text('Expiră: ${fmt(m['expires'])}'),
                const Divider(),
                const Text('Cerere abonament • plată cash'),
                const SizedBox(height: 12),
                TextField(
                  controller: total,
                  enabled: !busy,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Număr de antrenamente',
                  ),
                ),
                ListTile(
                  title: const Text('Data reînnoirii'),
                  trailing: Text(df.format(date)),
                  onTap: busy
                      ? null
                      : () async {
                          final d = await showDatePicker(
                            context: c,
                            firstDate: DateTime(2020),
                            lastDate: DateTime.now(),
                            initialDate: date,
                          );

                          if (d != null && mounted) {
                            setState(() => date = d);
                          }
                        },
                ),
                Text(
                  'Expirare: ${df.format(monthLater(date))}',
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: busy ? null : submit,
                  child: const Text('Trimite spre aprobare'),
                ),
                const SizedBox(height: 12),
                const Divider(),
                OutlinedButton.icon(
                  onPressed: busy
                      ? null
                      : () => Navigator.push(
                            c,
                            MaterialPageRoute(
                              builder: (_) => Scaffold(
                                appBar: AppBar(
                                  title: const Text(
                                    'Istoric sportiv',
                                  ),
                                ),
                                body: History(
                                  member: widget.id,
                                ),
                              ),
                            ),
                          ),
                  icon: const Icon(Icons.calendar_month),
                  label: const Text('Istoric prezențe'),
                ),
                OutlinedButton.icon(
                  onPressed: busy
                      ? null
                      : () => manualCheckIn(
                            m['name'].toString(),
                          ),
                  icon: const Icon(Icons.how_to_reg),
                  label: const Text('Prezență manuală'),
                ),
                if (busy)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  ),
              ],
            );
          },
        ),
      );
}
