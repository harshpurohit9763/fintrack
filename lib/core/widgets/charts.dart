import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/format.dart';
import 'display.dart';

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

/// One balance over the years, or two to compare: grey as things stand and
/// coloured with a change. The legend carries the first and last figures, so
/// nothing depends on telling the colours apart.
class CompareChart extends StatelessWidget {
  const CompareChart(this.labels, this.series, {super.key});
  final List<String> labels;
  final List<(String, List<int>)> series;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    if (labels.length < 2) return const SizedBox.shrink();
    final last = labels.length - 1;
    final colors = series.length == 1 ? [c.primary] : [c.oldEmi, c.primary];
    final top = series.expand((s) => s.$2).fold(1, math.max).toDouble();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(
        height: AppDimens.lineChart,
        child: LineChart(LineChartData(
          minY: 0,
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
                interval: 1,
                reservedSize: AppDimens.xl,
                getTitlesWidget: (v, meta) {
                  final i = v.toInt(), step = math.max(1, (last / 3).ceil());
                  if (v != i || (i % step != 0 && i != last) || (i != last && last - i < step * 0.7)) {
                    return const SizedBox.shrink();
                  }
                  return SideTitleWidget(
                      meta: meta,
                      fitInside: SideTitleFitInsideData.fromTitleMeta(meta),
                      child: Text(labels[i], style: context.t.caption));
                },
              ),
            ),
          ),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) => c.surface,
              fitInsideHorizontally: true,
              fitInsideVertically: true,
              getTooltipItems: (spots) => [
                for (final (n, s) in spots.indexed)
                  LineTooltipItem(
                      '${n == 0 ? '${labels[s.x.toInt()]}\n' : ''}${series[s.barIndex].$1} ',
                      context.t.caption,
                      children: [
                        TextSpan(text: Fmt.short(s.y.toInt()), style: context.t.strong)
                      ])
              ],
            ),
          ),
          lineBarsData: [
            for (final (n, s) in series.indexed)
              LineChartBarData(
                spots: [for (final (i, v) in s.$2.indexed) FlSpot(i.toDouble(), v.toDouble())],
                color: colors[n],
                barWidth: 2,
                dashArray: n == 0 && series.length > 1 ? [6, 4] : null,
                isStrokeCapRound: true,
                dotData: const FlDotData(show: false),
              ),
          ],
        )),
      ),
      if (series.length > 1)
        Wrap(spacing: AppDimens.md, runSpacing: AppDimens.xxs, children: [
          for (final (n, s) in series.indexed)
            Row(mainAxisSize: MainAxisSize.min, children: [
              Dot(colors[n]),
              const SizedBox(width: AppDimens.xs),
              Flexible(child: Text(s.$1, style: context.t.caption)),
            ]),
        ]),
    ]);
  }
}

/// Amounts side by side, largest full width, each with its name and figure.
class AmountBars extends StatelessWidget {
  const AmountBars(this.rows, {super.key});
  final List<(String, int)> rows;

  @override
  Widget build(BuildContext context) {
    final top = rows.fold(1, (m, r) => math.max(m, r.$2));
    return Column(children: [
      for (final (i, r) in rows.indexed)
        Padding(
          padding: EdgeInsets.only(top: i == 0 ? 0 : AppDimens.sm),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Expanded(child: Text(r.$1, style: context.t.caption)),
              const SizedBox(width: AppDimens.xs),
              Text(Fmt.money(r.$2), style: context.t.amount),
            ]),
            const SizedBox(height: AppDimens.xxs),
            AppProgress(r.$2 / top),
          ]),
        ),
    ]);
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
