import 'dart:math';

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
  final _personSearchController = TextEditingController();
  String _personSearch = '';

  @override
  void initState() {
    super.initState();
    _personSearchController.addListener(() {
      setState(() => _personSearch = _personSearchController.text);
    });
  }

  @override
  void dispose() {
    _personSearchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final statsAsync = ref.watch(statisticsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('统计')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spaceMd,
              vertical: AppTheme.spaceSm,
            ),
            child: Row(
              children: [
                _ViewPill(
                  label: '按年份',
                  selected: _view == StatView.yearly,
                  onTap: () => setState(() => _view = StatView.yearly),
                ),
                const SizedBox(width: AppTheme.spaceSm),
                _ViewPill(
                  label: '按人',
                  selected: _view == StatView.byPerson,
                  onTap: () => setState(() => _view = StatView.byPerson),
                ),
                const SizedBox(width: AppTheme.spaceSm),
                _ViewPill(
                  label: '按事由',
                  selected: _view == StatView.byOccasion,
                  onTap: () => setState(() => _view = StatView.byOccasion),
                ),
              ],
            ),
          ),
          if (_view == StatView.byPerson)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spaceMd,
                vertical: 4,
              ),
              child: TextField(
                controller: _personSearchController,
                decoration: const InputDecoration(
                  hintText: '搜索姓名...',
                  prefixIcon: Icon(Icons.search, size: 20),
                  isDense: true,
                ),
              ),
            ),
          Expanded(
            child: statsAsync.when(
              data: (stats) => _buildView(stats),
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppTheme.spaceXl),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline,
                          size: 40, color: AppTheme.textTertiary),
                      const SizedBox(height: AppTheme.spaceMd),
                      const Text('加载失败',
                          style: TextStyle(color: AppTheme.textSecondary)),
                      const SizedBox(height: AppTheme.spaceSm),
                      TextButton(
                        onPressed: () =>
                            ref.invalidate(statisticsProvider),
                        child: const Text('重试'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildView(Map<String, dynamic> stats) {
    switch (_view) {
      case StatView.yearly:
        return _buildYearlyView(stats['yearly'] as List<Map<String, dynamic>>);
      case StatView.byPerson:
        return _buildPersonList(stats['byPerson'] as List<Map<String, dynamic>>);
      case StatView.byOccasion:
        return _buildOccasionView(
          stats['occasionSent'] as Map<String, double>,
          stats['occasionReceived'] as Map<String, double>,
        );
    }
  }

  // ── Yearly split into 随礼 / 敬收 ──────────────────────────

  Widget _buildYearlyView(List<Map<String, dynamic>> yearly) {
    if (yearly.isEmpty) {
      return const EmptyState(message: '暂无统计数据');
    }

    return ListView(
      padding: const EdgeInsets.all(AppTheme.spaceMd),
      children: [
        _buildSingleBarChart(
          yearly: yearly,
          title: '随礼',
          valueKey: 'sent',
          color: AppTheme.sentColor,
        ),
        const SizedBox(height: AppTheme.spaceXl),
        _buildSingleBarChart(
          yearly: yearly,
          title: '敬收',
          valueKey: 'received',
          color: AppTheme.receivedColor,
        ),
      ],
    );
  }

  Widget _buildSingleBarChart({
    required List<Map<String, dynamic>> yearly,
    required String title,
    required String valueKey,
    required Color color,
  }) {
    final maxAmount = yearly.fold<double>(
        0, (curMax, y) => max(curMax, (y[valueKey] as num).toDouble()));
    if (maxAmount == 0) {
      return Column(
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w600)),
          const SizedBox(height: AppTheme.spaceMd),
          const Text('暂无数据',
              style: TextStyle(
                  fontSize: 13, color: AppTheme.textTertiary)),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(
                fontSize: 14, fontWeight: FontWeight.w600)),
        const SizedBox(height: AppTheme.spaceSm),
        SizedBox(
          height: 200,
          child: BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              maxY: maxAmount * 1.3,
              barGroups: yearly.asMap().entries.map((entry) {
                final i = entry.key;
                final y = entry.value;
                return BarChartGroupData(
                  x: i,
                  barRods: [
                    BarChartRodData(
                      toY: (y[valueKey] as num).toDouble(),
                      color: color,
                      width: 24,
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
                        return Padding(
                          padding:
                              const EdgeInsets.only(top: AppTheme.spaceSm),
                          child: Text(yearly[index]['year'].toString(),
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textSecondary)),
                        );
                      }
                      return const Text('');
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 44,
                    getTitlesWidget: (value, meta) => Text(
                      value >= 1000
                          ? '${(value / 1000).toStringAsFixed(0)}k'
                          : value.toStringAsFixed(0),
                      style: const TextStyle(
                          fontSize: 11, color: AppTheme.textTertiary),
                    ),
                  ),
                ),
                topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false)),
              ),
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: maxAmount > 0
                    ? (maxAmount * 1.3) / 4
                    : 1,
                getDrawingHorizontalLine: (_) => FlLine(
                  color: AppTheme.divider,
                  strokeWidth: 0.5,
                ),
              ),
              borderData: FlBorderData(show: false),
            ),
          ),
        ),
      ],
    );
  }

  // ── By Person ───────────────────────────────────────────────

  Widget _buildPersonList(List<Map<String, dynamic>> byPerson) {
    final filtered = _personSearch.isEmpty
        ? byPerson
        : byPerson
            .where((p) => (p['name'] as String).contains(_personSearch))
            .toList();

    if (filtered.isEmpty) {
      return const EmptyState(message: '暂无统计数据');
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceMd),
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        final p = filtered[index];
        final net = (p['net'] as num).toDouble();

        return Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spaceMd,
              vertical: 14,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    p['name'] as String,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '随礼 ¥${(p['sent'] as num).toStringAsFixed(0)}  敬收 ¥${(p['received'] as num).toStringAsFixed(0)}',
                      style: const TextStyle(
                          fontSize: 12, color: AppTheme.textSecondary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '净额: ¥${net > 0 ? '+' : ''}${net.toStringAsFixed(0)}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: net < 0
                            ? AppTheme.sentColor
                            : (net > 0
                                ? const Color(0xFFFF9500)
                                : AppTheme.textSecondary),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ── Occasion split into 随礼 / 敬收 ─────────────────────────

  Widget _buildOccasionView(
    Map<String, double> occasionSent,
    Map<String, double> occasionReceived,
  ) {
    final allSent = occasionSent.isEmpty;
    final allReceived = occasionReceived.isEmpty;

    if (allSent && allReceived) {
      return const EmptyState(message: '暂无统计数据');
    }

    final palette = [
      AppTheme.sentColor,
      const Color(0xFFFF9500),
      const Color(0xFFFFCC00),
      const Color(0xFF34C759),
      const Color(0xFF007AFF),
      const Color(0xFFAF52DE),
      const Color(0xFFFF2D55),
      AppTheme.receivedColor,
    ];

    return ListView(
      padding: const EdgeInsets.all(AppTheme.spaceMd),
      children: [
        _buildSinglePieChart(
          data: occasionSent,
          title: '随礼',
          palette: palette,
        ),
        const SizedBox(height: AppTheme.spaceXl),
        _buildSinglePieChart(
          data: occasionReceived,
          title: '敬收',
          palette: palette,
        ),
      ],
    );
  }

  Widget _buildSinglePieChart({
    required Map<String, double> data,
    required String title,
    required List<Color> palette,
  }) {
    if (data.isEmpty) {
      return Column(
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w600)),
          const SizedBox(height: AppTheme.spaceMd),
          const Text('暂无数据',
              style: TextStyle(
                  fontSize: 13, color: AppTheme.textTertiary)),
        ],
      );
    }

    final entries = data.entries.toList();
    final total = entries.fold<double>(0, (sum, e) => sum + e.value);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(
                fontSize: 14, fontWeight: FontWeight.w600)),
        const SizedBox(height: AppTheme.spaceSm),
        SizedBox(
          height: 260,
          child: PieChart(
            PieChartData(
              sections: entries.asMap().entries.map((entry) {
                final i = entry.key;
                final e = entry.value;
                final pct = (e.value / total * 100).toStringAsFixed(0);
                return PieChartSectionData(
                  value: e.value,
                  title: '${e.key}\n¥${e.value.toStringAsFixed(0)} ($pct%)',
                  titleStyle: const TextStyle(
                    fontSize: 11,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                  radius: 80,
                  color: palette[i % palette.length],
                );
              }).toList(),
              sectionsSpace: 3,
              centerSpaceRadius: 40,
            ),
          ),
        ),
      ],
    );
  }
}

class _ViewPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ViewPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: selected
          ? theme.colorScheme.primary.withValues(alpha: 0.12)
          : theme.colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              color: selected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}
