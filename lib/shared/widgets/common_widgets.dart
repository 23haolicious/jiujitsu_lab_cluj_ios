import 'package:flutter/material.dart';
import '../../core/utils/data_utils.dart';

void message(BuildContext c, Object e) => ScaffoldMessenger.of(c).showSnackBar(
      SnackBar(content: Text(e.toString())),
    );

class Load extends StatelessWidget {
  final Future<dynamic> future;
  final Widget Function(dynamic) builder;

  const Load({
    super.key,
    required this.future,
    required this.builder,
  });

  @override
  Widget build(BuildContext c) => FutureBuilder<dynamic>(
        future: future,
        builder: (c, s) => s.hasError
            ? Center(child: Text('${s.error}'))
            : s.connectionState != ConnectionState.done
                ? const Center(child: CircularProgressIndicator())
                : builder(s.data),
      );
}

Widget panel(String title, String value) => Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
            ),
            Text(
              value,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );

Widget counters(RowData m) => Row(
      children: [
        Expanded(
          child: panel('Total Antrenamente', '${m['total'] ?? 0}'),
        ),
        Expanded(
          child: panel('Antrenamente Rămase', '${m['remaining'] ?? 0}'),
        ),
      ],
    );

Widget memberPanel(
  String title,
  String value, {
  bool highlighted = false,
}) =>
    Card(
      child: SizedBox(
        height: 100,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 10,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                value,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: highlighted ? const Color(0xFFE53935) : Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFFBDBDBD),
                ),
              ),
            ],
          ),
        ),
      ),
    );
