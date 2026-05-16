import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:renqing_app/providers/statistics_provider.dart';
import 'package:renqing_app/constants/app_theme.dart';
import 'package:renqing_app/widgets/empty_state.dart';

enum StatView { yearly, byPerson, byOccasion }

class StatisticsScreen extends ConsumerStatefulWidget {
  const StatisticsScreen({super.key});

  @override
  ConsumerState<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends ConsumerState<StatisticsScreen> {
  StatView _view = StatView.yearly;

  @override
  Widget build(BuildContext context) {
    final statsAsync = ref.watch(statisticsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('统计')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                _ViewChip(
                  label: '按年份',
                  selected: _view == StatView.yearly,
                  onTap: () => setState(() => _view = StatView.yearly),
                ),
                const SizedBox(width: 8),
                _ViewChip(
                  label: '按人',
                  selected: _view == StatView.byPerson,
                  onTap: () => setState(() => _view = StatView.byPerson),
                ),
                const SizedBox(width: 8),
                _ViewChip(
                  label: '按事由',
                  selected: _view == StatView.byOccasion,
                  onTap: () => setState(() => _view = StatView.byOccasion),
                ),
              ],
            ),
          ),
          Expanded(
            child: statsAsync.when(
              data: (stats) => _buildView(stats),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('加载失败: $err')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildView(Map<String, dynamic> stats) {
    switch (_view) {
      case StatView.yearly:
        return _buildYearlyChart(stats['yearly'] as List<Map<String, dynamic>>);
      case StatView.byPerson:
        return _buildPersonList(stats['byPerson'] as List<Map<String, dynamic>>);
      case StatView.byOccasion:
        return _buildOccasionChart(stats['byOccasion'] as List<Map<String, dynamic>>);
    }
  }

  Widget _buildYearlyChart(List<Map<String, dynamic>> yearly) {
    if (yearly.isEmpty) {
      return const EmptyState(message: '暂无统计数据');
    }

    final maxAmount = yearly.fold<double>(0, (max, y) {
      final sent = (y['sent'] as num).toDouble();
      final received = (y['received'] as num).toDouble();
      return sent > max ? sent : (received > max ? received : max);
    });

    return Padding(
      padding: const EdgeInsets.all(16),
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: maxAmount * 1.2,
          barGroups: yearly.asMap().entries.map((entry) {
            final i = entry.key;
            final y = entry.value;
            return BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: (y['sent'] as num).toDouble(),
                  color: AppTheme.sentColor,
                  width: 14,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(4),
                  ),
                ),
                BarChartRodData(
                  toY: (y['received'] as num).toDouble(),
                  color: AppTheme.receivedColor,
                  width: 14,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(4),
                  ),
                ),
              ],
            );
          }).toList(),
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index < yearly.length) {
                    final year = yearly[index]['year'].toString();
                    return Text(year, style: const TextStyle(fontSize: 12));
                  }
                  return const Text('');
                },
              ),
            ),
            leftTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: true, reservedSize: 40),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
          ),
          gridData: const FlGridData(show: true, drawVerticalLine: false),
          borderData: FlBorderData(show: false),
        ),
      ),
    );
  }

  Widget _buildPersonList(List<Map<String, dynamic>> byPerson) {
    if (byPerson.isEmpty) {
      return const EmptyState(message: '暂无统计数据');
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: byPerson.length,
      itemBuilder: (context, index) {
        final p = byPerson[index];
        final net = (p['net'] as num).toDouble();

        return Card(
          child: ListTile(
            title: Text(p['name'] as String),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '送出 ¥${(p['sent'] as num).toStringAsFixed(0)}',
                  style: TextStyle(fontSize: 12, color: AppTheme.sentColor),
                ),
                Text(
                  '收到 ¥${(p['received'] as num).toStringAsFixed(0)}',
                  style: TextStyle(fontSize: 12, color: AppTheme.receivedColor),
                ),
                Text(
                  '净额: ¥${net > 0 ? '+' : ''}${net.toStringAsFixed(0)}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: net > 0 ? AppTheme.sentColor : (net < 0 ? Colors.orange : Colors.grey),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildOccasionChart(List<Map<String, dynamic>> byOccasion) {
    if (byOccasion.isEmpty) {
      return const EmptyState(message: '暂无统计数据');
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: PieChart(
        PieChartData(
          sections: byOccasion.map((o) {
            final total = (o['total'] as num).toDouble();
            return PieChartSectionData(
              value: total,
              title: '${o['occasion']}\n¥${total.toStringAsFixed(0)}',
              titleStyle: const TextStyle(fontSize: 11),
              radius: 100,
            );
          }).toList(),
          sectionsSpace: 2,
          centerSpaceRadius: 40,
        ),
      ),
    );
  }
}

class _ViewChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ViewChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      visualDensity: VisualDensity.compact,
    );
  }
}
