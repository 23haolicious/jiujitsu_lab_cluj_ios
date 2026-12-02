import 'package:flutter/material.dart';
import '../../core/services/supabase_service.dart';
import '../../core/utils/data_utils.dart';
import '../../shared/widgets/common_widgets.dart';

class Audit extends StatefulWidget {
  const Audit({super.key});

  @override
  State<Audit> createState() => _AuditState();
}

class _AuditState extends State<Audit> {
  DateTime? selectedDate;

  late final future = store.call('audit_list');

  final actions = <String, String>{
    'check_in_qr': 'Prezență confirmată',
    'request_subscription': 'Cerere abonament',
    'approved': 'Abonament aprobat',
    'rejected': 'Abonament respins',
    'check_in_manual': 'Prezență manuală',
    'cancel_attendance': 'Prezență anulată',
  };

  String formatDate(dynamic value) {
    final date = DateTime.tryParse(
      value.toString(),
    )?.toLocal();

    if (date == null) return '—';

    String p(int n) => n.toString().padLeft(2, '0');

    return '${p(date.day)}.${p(date.month)}.${date.year}'
        ' • ${p(date.hour)}:${p(date.minute)}';
  }

  Color actionColor(String action) {
    switch (action) {
      case 'check_in_qr':
      case 'check_in_manual':
      case 'approved':
        return Colors.greenAccent;

      case 'request_subscription':
        return Colors.amber;

      case 'rejected':
      case 'cancel_attendance':
        return const Color(0xFFFF2525);

      default:
        return Colors.grey;
    }
  }

  IconData actionIcon(String action) {
    switch (action) {
      case 'check_in_qr':
        return Icons.qr_code_scanner;
      case 'check_in_manual':
        return Icons.person_add_alt;
      case 'request_subscription':
        return Icons.autorenew;
      case 'approved':
        return Icons.check_circle_outline;
      case 'rejected':
        return Icons.cancel_outlined;
      case 'cancel_attendance':
        return Icons.undo;
      default:
        return Icons.receipt_long;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Load(
      future: future,
      builder: (v) {
        final logs = listOf(v);

        final filtered = logs.where((a) {
          final date = DateTime.tryParse(
            a['created_at'].toString(),
          )?.toLocal();

          return selectedDate == null ||
              (date != null &&
                  date.year == selectedDate!.year &&
                  date.month == selectedDate!.month &&
                  date.day == selectedDate!.day);
        }).toList();

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.calendar_month),
                      label: Text(
                        selectedDate == null
                            ? 'Toate datele'
                            : '${selectedDate!.day}.'
                                '${selectedDate!.month}.'
                                '${selectedDate!.year}',
                      ),
                      onPressed: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: selectedDate ?? DateTime.now(),
                          firstDate: DateTime(2020),
                          lastDate: DateTime.now(),
                        );

                        if (date != null && mounted) {
                          setState(() => selectedDate = date);
                        }
                      },
                    ),
                  ),
                  if (selectedDate != null)
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => setState(
                        () => selectedDate = null,
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: filtered.isEmpty
                  ? const Center(
                      child: Text('Nicio activitate găsită.'),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                      ),
                      itemCount: filtered.length,
                      itemBuilder: (context, i) {
                        final a = filtered[i];
                        final action = a['action'].toString();
                        final color = actionColor(action);

                        return Card(
                          margin: const EdgeInsets.only(
                            bottom: 10,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      actionIcon(action),
                                      color: color,
                                      size: 22,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        actions[action] ?? action,
                                        style: TextStyle(
                                          color: color,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  'Operator: '
                                  '${a['actor_name'] ?? 'Necunoscut'}',
                                ),
                                if (a['member_id'] != null)
                                  Text(
                                    'Sportiv: '
                                    '${a['member_name'] ?? 'Necunoscut'}',
                                  ),
                                const SizedBox(height: 8),
                                Text(
                                  formatDate(a['created_at']),
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}
