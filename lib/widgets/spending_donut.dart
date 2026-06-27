// Port of components/spending-donut.tsx using fl_chart.
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models.dart';
import '../format.dart';
import '../theme.dart';

const _fallback = [
  Color(0xFF0F172A),
  Color(0xFF3B82F6),
  Color(0xFFF97316),
  Color(0xFF22C55E),
  Color(0xFFEC4899),
  Color(0xFFA855F7),
  Color(0xFF14B8A6),
];

Color _parseHex(String? hex, int i) {
  if (hex != null && RegExp(r'^#([0-9a-fA-F]{6})$').hasMatch(hex)) {
    return Color(int.parse('FF${hex.substring(1)}', radix: 16));
  }
  return _fallback[i % _fallback.length];
}

class SpendingDonut extends StatelessWidget {
  final List<ByCategorySlice> slices;
  final String currency;
  const SpendingDonut({super.key, required this.slices, required this.currency});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    if (slices.isEmpty) {
      return SizedBox(
        height: 192,
        child: Center(
          child: Text('No spending data yet.',
              style: TextStyle(color: p.mutedForeground, fontSize: 14)),
        ),
      );
    }
    final data = <_Slice>[];
    for (var i = 0; i < slices.length; i++) {
      data.add(_Slice(slices[i].name, slices[i].total, _parseHex(slices[i].color, i)));
    }

    final chart = SizedBox(
      height: 192,
      width: 192,
      child: PieChart(
        PieChartData(
          sectionsSpace: 2,
          centerSpaceRadius: 55,
          sections: data
              .map((d) => PieChartSectionData(
                    value: d.value.toDouble(),
                    color: d.color,
                    radius: 25,
                    showTitle: false,
                  ))
              .toList(),
        ),
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOutCubic,
      ),
    );

    final legend = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: data
          .map((d) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                          color: d.color, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                        child: Text(d.name,
                            style: const TextStyle(fontSize: 14),
                            overflow: TextOverflow.ellipsis)),
                    Text(formatMoney(d.value, currency),
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w500)),
                  ],
                ),
              ))
          .toList(),
    );

    return LayoutBuilder(builder: (context, c) {
      if (c.maxWidth < 420) {
        return Column(children: [chart, const SizedBox(height: 16), legend]);
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [chart, const SizedBox(width: 16), Expanded(child: legend)],
      );
    });
  }
}

class _Slice {
  final String name;
  final int value;
  final Color color;
  _Slice(this.name, this.value, this.color);
}
