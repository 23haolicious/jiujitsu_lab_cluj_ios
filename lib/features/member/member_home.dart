import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../core/services/supabase_service.dart';
import '../../core/utils/data_utils.dart';
import '../../shared/widgets/common_widgets.dart';

class MemberHome extends StatelessWidget {
  final String id;

  const MemberHome({
    super.key,
    required this.id,
  });

  static const red = Color(0xFFFF2525);

  static const monthNames = [
    'Ian',
    'Feb',
    'Mar',
    'Apr',
    'Mai',
    'Iun',
    'Iul',
    'Aug',
    'Sep',
    'Oct',
    'Noi',
    'Dec',
  ];

  String monthLabel(String value) {
    final date = DateTime.tryParse('$value-01');

    if (date == null) return '';

    return monthNames[date.month - 1];
  }

  Widget progressCard(
    BuildContext context,
    List<dynamic> months,
  ) {
    if (months.length < 2) {
      return const SizedBox.shrink();
    }

    final current = (months.last['total'] as num).toInt();

    final previous = (months[months.length - 2]['total'] as num).toInt();

    final difference = current - previous;

    final double? percentage =
        previous == 0 ? null : difference / previous * 100;

    final color = difference > 0
        ? Colors.greenAccent
        : difference < 0
            ? red
            : Colors.grey;

    final trendIcon = difference > 0
        ? Icons.trending_up
        : difference < 0
            ? Icons.trending_down
            : Icons.trending_flat;

    final sign = difference > 0 ? '+' : '';

    final unit = difference.abs() == 1 ? 'antrenament' : 'antrenamente';

    final maxValue = months.fold<double>(
      0,
      (max, m) {
        final value = (m['total'] as num).toDouble();
        return value > max ? value : max;
      },
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Evoluție lunară',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(
                  trendIcon,
                  color: color,
                  size: 30,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    percentage == null
                        ? '$sign$difference $unit'
                        : '$sign${percentage.toStringAsFixed(0)}%',
                    style: TextStyle(
                      color: color,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              percentage == null
                  ? 'Față de luna trecută'
                  : '$sign$difference $unit față de luna trecută',
              style: TextStyle(
                color: color,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 180,
              child: BarChart(
                BarChartData(
                  minY: 0,
                  maxY: maxValue == 0 ? 5 : maxValue + 3,
                  alignment: BarChartAlignment.spaceAround,
                  borderData: FlBorderData(show: false),
                  gridData: const FlGridData(show: false),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: false,
                      ),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: false,
                      ),
                    ),
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: false,
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        getTitlesWidget: (value, meta) {
                          final i = value.toInt();

                          if (i < 0 || i >= months.length) {
                            return const SizedBox.shrink();
                          }

                          return Padding(
                            padding: const EdgeInsets.only(
                              top: 8,
                            ),
                            child: Text(
                              monthLabel(
                                months[i]['month'].toString(),
                              ),
                              style: const TextStyle(
                                fontSize: 12,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  barTouchData: BarTouchData(
                    enabled: false,
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipColor: (_) => Colors.transparent,
                      tooltipPadding: EdgeInsets.zero,
                      tooltipMargin: 4,
                      getTooltipItem: (
                        group,
                        groupIndex,
                        rod,
                        rodIndex,
                      ) {
                        return BarTooltipItem(
                          rod.toY.toInt().toString(),
                          const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        );
                      },
                    ),
                  ),
                  barGroups: [
                    for (int i = 0; i < months.length; i++)
                      BarChartGroupData(
                        x: i,
                        showingTooltipIndicators: [0],
                        barRods: [
                          BarChartRodData(
                            toY: (months[i]['total'] as num).toDouble(),
                            width: 25,
                            color: i == months.length - 1
                                ? red
                                : const Color(0xFF454545),
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(5),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
            const Divider(),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Luna trecută'),
              trailing: Text(
                '$previous ${previous == 1 ? 'antrenament' : 'antrenamente'}',
              ),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Luna aceasta'),
              trailing: Text(
                '$current ${current == 1 ? 'antrenament' : 'antrenamente'}',
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext c) => Load(
        future: Future.wait([
          store.call('member_detail', {
            'p_member': id,
          }),
          store.call('my_stats'),
          store.call('my_qr'),
          store.call('my_monthly_progress'),
        ]),
        builder: (v) {
          final m = mapOf(v[0]);
          final s = mapOf(v[1]);
          final months = listOf(v[3]);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                m['name'] ?? 'Sportiv',
                style: Theme.of(c).textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              const Text(
                'ABONAMENT',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: memberPanel(
                      'Ședințe incluse',
                      '${m['total'] ?? 0}',
                    ),
                  ),
                  Expanded(
                    child: memberPanel(
                      'Ședințe disponibile',
                      '${m['remaining'] ?? 0}',
                      highlighted: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                'PREZENȚE',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: memberPanel(
                      'Luna aceasta',
                      '${s['month'] ?? 0}',
                    ),
                  ),
                  Expanded(
                    child: memberPanel(
                      'Anul acesta',
                      '${s['year'] ?? 0}',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ListTile(
                title: const Text('Reînnoit la'),
                trailing: Text(
                  fmt(m['renewed']),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              ListTile(
                title: const Text('Expiră la'),
                trailing: Text(
                  fmt(m['expires']),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (m['expires'] != null)
                Text(
                  'Zile rămase: '
                  '${DateTime.parse(m['expires']).difference(DateTime.parse(day(DateTime.now()))).inDays.clamp(0, 366)}',
                ),
              const SizedBox(height: 16),
              Center(
                child: Container(
                  color: Colors.white,
                  padding: const EdgeInsets.all(8),
                  child: QrImageView(
                    data: v[2].toString(),
                    size: 220,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Center(
                child: Text(
                  'Prezintă codul antrenorului',
                ),
              ),
              const SizedBox(height: 16),
              progressCard(c, months),
            ],
          );
        },
      );
}
