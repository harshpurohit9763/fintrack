import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/constants/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/format.dart';
import '../domain/sample.dart';

/// One line that turns from a loan into a ring, a shield, a bubble and a tick.
/// All shapes have the same number of points, so any one can become any other.
abstract final class WelcomeShapes {
  static const size = Size(360, 310);
  static const _points = 97;

  static double _x(num month) => 28 + 304 * month / Sample.months;
  static double _y(double left) => 36 + 232 * (1 - left / Sample.principal);

  static List<Offset> loan(SampleLoan l) => [
        for (var k = 0; k < _points; k++)
          Offset(_x(l.months * k / (_points - 1)), _y(l.at(l.months * k / (_points - 1))))
      ];
  static double endOf(SampleLoan l) => _x(l.months);

  /// Part of a circle that starts at the top.
  static List<Offset> arc(double from, double to, [double r = 112]) => [
        for (var k = 0; k < _points; k++)
          Offset(180, 156) +
              Offset.fromDirection(
                  (from + (to - from) * k / (_points - 1)) * 2 * math.pi - math.pi / 2, r)
      ];

  static List<Offset> _trace(Path p) {
    final m = p.computeMetrics().first;
    return [
      for (var k = 0; k < _points; k++)
        m.getTangentForOffset(m.length * k / (_points - 1))!.position
    ];
  }

  static final shield = _trace(Path()
    ..moveTo(180, 34)
    ..cubicTo(210, 56, 244, 66, 276, 68)
    ..lineTo(276, 150)
    ..cubicTo(276, 214, 236, 254, 180, 280)
    ..cubicTo(124, 254, 84, 214, 84, 150)
    ..lineTo(84, 68)
    ..cubicTo(116, 66, 150, 56, 180, 34));

  static final bubble = _trace(Path()
    ..moveTo(180, 32)
    ..lineTo(292, 32)
    ..quadraticBezierTo(318, 32, 318, 58)
    ..lineTo(318, 226)
    ..quadraticBezierTo(318, 252, 292, 252)
    ..lineTo(118, 252)
    ..lineTo(82, 284)
    ..lineTo(82, 252)
    ..lineTo(68, 252)
    ..quadraticBezierTo(42, 252, 42, 226)
    ..lineTo(42, 58)
    ..quadraticBezierTo(42, 32, 68, 32)
    ..lineTo(180, 32));

  static final tick = _trace(Path()
    ..moveTo(96, 162)
    ..lineTo(156, 222)
    ..lineTo(268, 92));

  /// Where the bubble has room for text.
  static const inside = Rect.fromLTWH(62, 52, 236, 184);
}

class WelcomeArt extends CustomPainter {
  WelcomeArt(this.c, this.t,
      {required this.from,
      required this.to,
      required this.stepFrom,
      required this.step,
      required this.morph,
      required this.end});
  final AppColors c;
  final AppText t;
  final List<Offset> from, to;

  /// The screens the line is between, and how far it has come.
  final int stepFrom, step;
  final double morph;

  /// Where the shorter loan ends.
  final double end;

  static double _width(int step) => switch (step) { 2 => 16, 5 => 14, _ => 5 };

  /// Details show up once the line is nearly in place, and leave at once.
  double _shown(bool Function(int) on) => on(step)
      ? (on(stepFrom) ? 1 : ((morph - 0.55) / 0.45).clamp(0, 1))
      : on(stepFrom)
          ? (1 - morph * 4).clamp(0, 1)
          : 0;

  void _text(Canvas canvas, String s, TextStyle style, Offset at, double anchor) {
    final p = TextPainter(
        text: TextSpan(text: s, style: style), textDirection: TextDirection.ltr)
      ..layout(maxWidth: 200);
    p.paint(canvas, at - Offset(p.width * anchor, p.height));
    p.dispose();
  }

  Path _path(List<Offset> p) => Path()..addPolygon(p, false);

  @override
  void paint(Canvas canvas, Size s) {
    canvas.scale(s.width / WelcomeShapes.size.width, s.height / WelcomeShapes.size.height);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final loan = _shown((i) => i < 2);
    if (loan > 0) {
      stroke
        ..color = c.inkFaint.withValues(alpha: loan)
        ..strokeWidth = 2;
      final m = _path(WelcomeShapes.loan(Sample.plain)).computeMetrics().first;
      for (var d = 0.0; d < m.length; d += 11) {
        canvas.drawPath(m.extractPath(d, d + 5), stroke);
      }
      final soft = t.label.copyWith(color: c.inkSoft.withValues(alpha: loan));
      _text(canvas, AppStrings.samplePending(Fmt.short(Sample.principal)), soft,
          const Offset(28, 24), 0);
      _text(canvas, AppStrings.plannedEnd, soft, const Offset(332, 298), 1);
      _text(canvas, AppStrings.yourEnd,
          t.label.copyWith(color: c.primary.withValues(alpha: loan), fontWeight: FontWeight.w700),
          Offset(math.min(end, 212), 298), 0.5);
    }
    final ring = _shown((i) => i == 2);
    if (ring > 0) {
      double at = 0;
      stroke
        ..strokeWidth = 12
        ..strokeCap = StrokeCap.butt;
      for (final (i, p) in Sample.parts.indexed) {
        final share = p / Sample.income;
        stroke.color = c.chart[partColors[i]].withValues(alpha: ring);
        canvas.drawPath(_path(WelcomeShapes.arc(at + 0.008, at + share - 0.008)), stroke);
        at += share;
      }
      stroke.strokeCap = StrokeCap.round;
      _text(canvas, Fmt.money(Sample.left),
          t.display.copyWith(color: c.ink.withValues(alpha: ring)), const Offset(180, 172), 0.5);
      _text(canvas, AppStrings.safeThisMonth,
          t.label.copyWith(color: c.inkSoft.withValues(alpha: ring)), const Offset(180, 194), 0.5);
    }
    final lock = _shown((i) => i == 3);
    if (lock > 0) {
      stroke
        ..color = c.ink.withValues(alpha: lock)
        ..strokeWidth = 5;
      canvas
        ..drawRRect(
            RRect.fromRectAndRadius(
                const Rect.fromLTWH(148, 142, 64, 52), const Radius.circular(12)),
            stroke)
        ..drawPath(
            Path()
              ..moveTo(160, 142)
              ..lineTo(160, 126)
              ..arcToPoint(const Offset(200, 126), radius: const Radius.circular(20))
              ..lineTo(200, 142)
              ..moveTo(180, 162)
              ..lineTo(180, 174),
            stroke);
    }
    final now = [
      for (var i = 0; i < to.length; i++) Offset.lerp(from[i], to[i], morph)!
    ];
    stroke
      ..color = c.primary
      ..strokeWidth = _width(stepFrom) + (_width(step) - _width(stepFrom)) * morph;
    canvas.drawPath(_path(now), stroke);
    if (loan > 0) {
      canvas
        ..drawCircle(now.last, 10, Paint()..color = c.base.withValues(alpha: loan))
        ..drawCircle(now.last, 8, Paint()..color = c.primary.withValues(alpha: loan));
    }
  }

  static const partColors = [3, 1, 4, 2];

  @override
  bool shouldRepaint(WelcomeArt o) =>
      o.morph != morph || o.to != to || o.step != step || o.c != c || o.end != end;
}
