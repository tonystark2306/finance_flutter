// Port of screens/statistics.tsx
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/ui.dart';
import '../widgets/loader.dart';
import '../widgets/page_header.dart';
import '../widgets/spending_donut.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});
  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  int _tab = 0; // 0 = category, 1 = trend

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final v = app.dataVersion;
    final currency = app.me?.baseCurrency ?? 'VND';
    final p = context.palette;

    return RefreshIndicator(
      onRefresh: app.pullRefresh,
      child: ListView(
      children: [
        const PageHeader(
            title: 'Statistics',
            subtitle: 'Understand your money over time'),

        // Tabs
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: p.muted,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              _tabBtn('By category', 0),
              _tabBtn('Trend', 1),
            ],
          ),
        ),
        const SizedBox(height: 16),

        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          transitionBuilder: (child, anim) => FadeTransition(
            opacity: anim,
            child: SizeTransition(
                sizeFactor: anim, axisAlignment: -1, child: child),
          ),
          child: _tab == 0
              ? AppCard(
                  key: const ValueKey('cat'),
                  padding: const EdgeInsets.all(20),
                  child: Loader<ByCategoryResult>(
                    loadKey: 'stat-bycat-$v',
                    load: () => app.api.statsByCategory('expense'),
                    loading: const Skeleton(height: 224),
                    builder: (context, r) =>
                        SpendingDonut(slices: r.slices, currency: currency),
                  ),
                )
              : AppCard(
                  key: const ValueKey('trend'),
                  padding: const EdgeInsets.all(20),
                  child: Loader<TrendResult>(
                    loadKey: 'stat-trend-$v',
                    load: () => app.api.statsTrend('month', 6),
                    loading: const Skeleton(height: 256),
                    builder: (context, r) =>
                        _TrendChart(points: r.points, currency: currency),
                  ),
                ),
        ),
      ],
    ),
    );
  }

  Widget _tabBtn(String label, int index) {
    final p = context.palette;
    final active = _tab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() => _tab = index);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: active ? p.card : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
          ),
          alignment: Alignment.center,
          child: Text(label,
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: active ? p.foreground : p.mutedForeground)),
        ),
      ),
    );
  }
}

class _TrendChart extends StatelessWidget {
  final List<TrendPoint> points;
  final String currency;
  const _TrendChart({required this.points, required this.currency});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    if (points.isEmpty) {
      return SizedBox(
        height: 256,
        child: Center(
            child: Text('No data yet.',
                style: TextStyle(color: p.mutedForeground))),
      );
    }
    double maxY = 0;
    for (final pt in points) {
      maxY = [maxY, pt.income.toDouble(), pt.expense.toDouble()]
          .reduce((a, b) => a > b ? a : b);
    }
    if (maxY == 0) maxY = 1;

    return Column(
      children: [
        SizedBox(
          height: 256,
          child: BarChart(
            BarChartData(
              maxY: maxY * 1.15,
              barGroups: [
                for (var i = 0; i < points.length; i++)
                  BarChartGroupData(x: i, barsSpace: 2, barRods: [
                    BarChartRodData(
                        toY: points[i].income.toDouble(),
                        color: const Color(0xFF22C55E),
                        width: 10,
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(4))),
                    BarChartRodData(
                        toY: points[i].expense.toDouble(),
                        color: const Color(0xFFEF4444),
                        width: 10,
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(4))),
                  ]),
              ],
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (_) =>
                    FlLine(color: p.border, strokeWidth: 1, dashArray: [3, 3]),
              ),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                topTitles:
                    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles:
                    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 40,
                    getTitlesWidget: (value, _) => Text(
                      value >= 1000000
                          ? '${(value / 1000000).toStringAsFixed(0)}M'
                          : '${(value / 1000).toStringAsFixed(0)}k',
                      style:
                          TextStyle(fontSize: 11, color: p.mutedForeground),
                    ),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, _) {
                      final i = value.toInt();
                      if (i < 0 || i >= points.length) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(points[i].label,
                            style: TextStyle(
                                fontSize: 12, color: p.mutedForeground)),
                      );
                    },
                  ),
                ),
              ),
            ),
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOutCubic,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _legend(const Color(0xFF22C55E), 'Income'),
            const SizedBox(width: 16),
            _legend(const Color(0xFFEF4444), 'Expense'),
          ],
        ),
      ],
    );
  }

  Widget _legend(Color color, String label) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 12, height: 12, color: color),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      );
}
