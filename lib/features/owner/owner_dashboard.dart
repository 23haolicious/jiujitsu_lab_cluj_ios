import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../core/services/supabase_service.dart';
import '../../shared/widgets/common_widgets.dart';
import '../attendance/history_screen.dart';
import 'audit_log_screen.dart';

class OwnerHome extends StatelessWidget {
  final VoidCallback scan;
  final VoidCallback openApprovals;

  const OwnerHome({
    super.key,
    required this.scan,
    required this.openApprovals,
  });

  static const red = Color(0xFFE53935);
  static const green = Color(0xFF4CAF50);
  static const orange = Color(0xFFFFA726);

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

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Colors.grey,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget statCard(
    String title,
    dynamic value, {
    Color color = Colors.white,
  }) {
    return Card(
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
              value?.toString() ?? '—',
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: color,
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
    );
  }

  Widget statGrid(List<Widget> cards) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 4,
      mainAxisSpacing: 4,
      childAspectRatio: 1.8,
      children: cards,
    );
  }

  Widget progressCard(
    BuildContext context,
    List<dynamic> months,
  ) {
    if (months.isEmpty) {
      return const SizedBox.shrink();
    }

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
              'Evoluția prezențelor',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            const Text(
              'Ultimele 6 luni',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 180,
              child: BarChart(
                BarChartData(
                  minY: 0,
                  maxY: maxValue == 0 ? 5 : maxValue * 1.25,
                  alignment: BarChartAlignment.spaceAround,
                  borderData: FlBorderData(show: false),
                  gridData: const FlGridData(show: false),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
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

                          final date = DateTime.tryParse(
                            "${months[i]['month']}-01",
                          );

                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              date == null ? '' : monthNames[date.month - 1],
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
                            fontSize: 12,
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
                            width: 22,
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
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext c) => Load(
        future: store.call('owner_stats'),
        builder: (v) {
          final months = v['monthly_progress'] as List<dynamic>? ?? [];

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              sectionTitle('Sportivi'),
              statGrid([
                statCard(
                  'Total sportivi',
                  v['total'],
                ),
                statCard(
                  'Sportivi activi',
                  v['active'],
                  color: green,
                ),
                statCard(
                  'Abonamente expirate',
                  v['expired'],
                  color: red,
                ),
                statCard(
                  'Expiră în 7 zile',
                  v['expiring_soon'],
                  color: orange,
                ),
                statCard(
                  'Fără ședințe disponibile',
                  v['no_sessions'],
                  color: orange,
                ),
                statCard(
                  'Reînnoiri luna aceasta',
                  v['renewals_month'],
                ),
              ]),
              sectionTitle('Activitate'),
              statGrid([
                statCard(
                  'Prezențe astăzi',
                  v['today'],
                ),
                statCard(
                  'Prezențe săptămâna aceasta',
                  v['week'],
                ),
                statCard(
                  'Prezențe luna aceasta',
                  v['month'],
                ),
                statCard(
                  'Prezențe anul acesta',
                  v['year'],
                ),
              ]),
              sectionTitle('Administrare'),
              Card(
                child: ListTile(
                  leading: const Icon(
                    Icons.pending_actions,
                    color: orange,
                  ),
                  title: const Text('Cereri în așteptare'),
                  subtitle: const Text('Vezi cererile de aprobare'),
                  onTap: openApprovals,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${v['pending'] ?? 0}',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: orange,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              progressCard(c, months),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(Icons.calendar_month),
                title: const Text('Istoric prezențe'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(c).push(
                  MaterialPageRoute<void>(
                    builder: (_) => Scaffold(
                      appBar: AppBar(
                        title: const Text('Istoric prezențe'),
                      ),
                      body: const History(),
                    ),
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.receipt_long),
                title: const Text('Audit Log'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(c).push(
                  MaterialPageRoute<void>(
                    builder: (_) => Scaffold(
                      appBar: AppBar(
                        title: const Text('Audit Log'),
                      ),
                      body: const Audit(),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      );
}
