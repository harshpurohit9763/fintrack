import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/format.dart';

class ChartPoint {
  const ChartPoint(this.label, this.value, {this.marked = false});
  final String label;
  final int value;
  final bool marked;
}

LineTouchTooltipData _tip(BuildContext context, List<ChartPoint> pts) => LineTouchTooltipData(
      getTooltipColor: (_) => context.c.surface,
      fitInsideHorizontally: true,
      fitInsideVertically: true,
      getTooltipItems: (spots) => [
        for (final s in spots)
          LineTooltipItem('${pts[s.x.toInt()].label}\n', context.t.caption,
              children: [TextSpan(text: Fmt.money(s.y.toInt()), style: context.t.strong)])
      ],
    );

/// Balance over the years; dots mark where the ROI changed.
class BalanceChart extends StatelessWidget {
  const BalanceChart(this.points, {super.key});
  final List<ChartPoint> points;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    if (points.length < 2) return const SizedBox.shrink();
    final last = points.length - 1;
    final top = points.map((p) => p.value).reduce(math.max).toDouble();
    return SizedBox(
      height: AppDimens.chart,
      child: LineChart(LineChartData(
        minY: 0,
        maxY: top == 0 ? 1 : top * 1.05,
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(),
          rightTitles: const AxisTitles(),
          leftTitles: const AxisTitles(),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 1,
              reservedSize: AppDimens.xl,
              getTitlesWidget: (v, meta) {
                final i = v.toInt();
                final step = math.max(1, (last / 4).ceil());
                if (v != i || (i % step != 0 && i != last) || (i != last && last - i < step * 0.6)) {
                  return const SizedBox.shrink();
                }
                return SideTitleWidget(
                    meta: meta,
                    fitInside: SideTitleFitInsideData.fromTitleMeta(meta),
                    child: Text(points[i].label, style: context.t.caption));
              },
            ),
          ),
        ),
        lineTouchData: LineTouchData(touchTooltipData: _tip(context, points)),
        lineBarsData: [
          LineChartBarData(
            spots: [for (final (i, p) in points.indexed) FlSpot(i.toDouble(), p.value.toDouble())],
            color: c.primary,
            barWidth: 2.5,
            isStrokeCapRound: true,
            dotData: FlDotData(
              checkToShowDot: (s, _) => points[s.x.toInt()].marked,
              getDotPainter: (_, _, _, _) =>
                  FlDotCirclePainter(radius: 5, color: c.newEmi, strokeWidth: 2, strokeColor: c.surface),
            ),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [c.primary.withValues(alpha: 0.22), c.primary.withValues(alpha: 0)],
              ),
            ),
          ),
        ],
      )),
    );
  }
}

/// Money in and money out, month by month.
class InOutChart extends StatelessWidget {
  const InOutChart(this.months, {super.key});
  final List<(String, int, int)> months;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final top = months.fold<int>(1, (m, e) => math.max(m, math.max(e.$2, e.$3))).toDouble();
    BarChartRodData rod(int v, Color color) => BarChartRodData(
        toY: v.toDouble(),
        color: color,
        width: AppDimens.sm,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)));
    return SizedBox(
      height: AppDimens.chart,
      child: BarChart(BarChartData(
        maxY: top * 1.05,
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(),
          rightTitles: const AxisTitles(),
          leftTitles: const AxisTitles(),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: AppDimens.xl,
              getTitlesWidget: (v, meta) => SideTitleWidget(
                  meta: meta, child: Text(months[v.toInt()].$1, style: context.t.caption)),
            ),
          ),
        ),
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (_) => c.surface,
            fitInsideHorizontally: true,
            fitInsideVertically: true,
            getTooltipItem: (_, _, r, _) =>
                BarTooltipItem(Fmt.money(r.toY.toInt()), context.t.strong),
          ),
        ),
        barGroups: [
          for (final (i, m) in months.indexed)
            BarChartGroupData(
                x: i, barsSpace: 3, barRods: [rod(m.$2, c.income), rod(m.$3, c.spend)]),
        ],
      )),
    );
  }
}

class Donut extends StatelessWidget {
  const Donut({super.key, required this.values, required this.colors, required this.center});
  final List<int> values;
  final List<Color> colors;
  final Widget center;

  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: AppDimens.donut,
        child: Stack(alignment: Alignment.center, children: [
          PieChart(PieChartData(
            sectionsSpace: 2,
            startDegreeOffset: -90,
            centerSpaceRadius: AppDimens.donut / 2 - AppDimens.donutStroke,
            sections: [
              for (final (i, v) in values.indexed)
                PieChartSectionData(
                    value: v.toDouble(),
                    color: colors[i],
                    radius: AppDimens.donutStroke,
                    showTitle: false),
            ],
          )),
          SizedBox(width: AppDimens.donut - AppDimens.donutStroke * 3, child: center),
        ]),
      );
}
