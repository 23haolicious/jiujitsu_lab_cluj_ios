import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/services/supabase_service.dart';
import '../../core/utils/data_utils.dart';
import '../../shared/widgets/common_widgets.dart';

class CoachHome extends StatelessWidget {
  final VoidCallback scan;
  const CoachHome({super.key, required this.scan});
  @override
  Widget build(BuildContext c) => Load(
      future: store.call('history', {'p_date': day(DateTime.now())}),
      builder: (v) => ListView(padding: const EdgeInsets.all(16), children: [
            panel('Prezențe confirmate de tine astăzi',
                '${listOf(v).where((a) => a['cancelled'] != true).length}'),
            const Text('Ultimele prezențe'),
            for (final a in listOf(v).take(5))
              ListTile(
                  title: Text(a['name']),
                  subtitle: Text(a['cancelled'] == true
                      ? 'Anulată'
                      : DateFormat('HH:mm')
                          .format(DateTime.parse(a['scanned_at']).toLocal())))
          ]));
}
