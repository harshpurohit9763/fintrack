import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Page background: soft colour fields that give the glass something to blur.
class AppBackground extends StatelessWidget {
  const AppBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: context.c.base,
        child: Stack(fit: StackFit.expand, children: [
          RepaintBoundary(child: CustomPaint(painter: _Glow(context.c))),
          child,
        ]),
      );
}

class _Glow extends CustomPainter {
  _Glow(this.c);
  final AppColors c;

  @override
  void paint(Canvas canvas, Size s) {
    void spot(Offset o, double r, Color color) => canvas.drawCircle(
        o,
        r,
        Paint()
          ..shader = RadialGradient(colors: [color, color.withValues(alpha: 0)])
              .createShader(Rect.fromCircle(center: o, radius: r)));
    spot(Offset(s.width * 0.95, s.height * 0.08), s.width * 0.75, c.glowA);
    spot(Offset(0, s.height * 0.55), s.width * 0.7, c.glowB);
    spot(Offset(s.width, s.height * 0.95), s.width * 0.6, c.glowA);
  }

  @override
  bool shouldRepaint(_Glow old) => old.c != c;
}

/// Frosted panel. Used for things that float: hero, nav, sheets, dialogs, toasts.
class Glass extends StatelessWidget {
  const Glass({
    super.key,
    required this.child,
    this.padding = AppDimens.card,
    this.radius = AppDimens.rCard,
    this.borderRadius,
  });
  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final BorderRadius? borderRadius;

  /// Set in the pop-up window, where the wallpaper behind cannot be blurred
  /// and would show through.
  static bool overHome = false;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final r = borderRadius ?? BorderRadius.circular(radius);
    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: r, boxShadow: [
        BoxShadow(
            color: c.shadowDark,
            blurRadius: AppDimens.shadowBlur * 1.5,
            offset: const Offset(0, AppDimens.shadowOffset)),
      ]),
      child: ClipRRect(
        borderRadius: r,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: AppDimens.blur, sigmaY: AppDimens.blur),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: overHome ? Color.alphaBlend(c.glass, c.base) : c.glass,
              borderRadius: r,
              border: Border.all(color: c.glassEdge, width: AppDimens.hairline),
            ),
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
  }
}

/// Raised neumorphic surface; presses in when tapped.
class Neu extends StatefulWidget {
  const Neu({
    super.key,
    required this.child,
    this.padding = AppDimens.card,
    this.radius = AppDimens.rCard,
    this.onTap,
    this.color,
    this.semanticLabel,
    this.depth = 1,
  });
  final Widget child;
  final EdgeInsets padding;
  final double radius, depth;
  final VoidCallback? onTap;
  final Color? color;
  final String? semanticLabel;

  @override
  State<Neu> createState() => _NeuState();
}

class _NeuState extends State<Neu> {
  bool _down = false;
  void _set(bool v) => setState(() => _down = v);

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final k = widget.depth * (_down ? 0.25 : 1);
    final box = AnimatedContainer(
      duration: AppDimens.fast,
      curve: AppDimens.curve,
      padding: widget.padding,
      decoration: BoxDecoration(
        color: widget.color ?? c.surface,
        borderRadius: BorderRadius.circular(widget.radius),
        boxShadow: [
          BoxShadow(
              color: c.shadowDark,
              blurRadius: AppDimens.shadowBlur * k,
              offset: const Offset(AppDimens.shadowOffset, AppDimens.shadowOffset) * k),
          BoxShadow(
              color: c.shadowLight,
              blurRadius: AppDimens.shadowBlur * k,
              offset: const Offset(-AppDimens.shadowOffset, -AppDimens.shadowOffset) * k),
        ],
      ),
      child: widget.child,
    );
    if (widget.onTap == null) return box;
    return Semantics(
      container: true,
      button: true,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _set(true),
        onTapUp: (_) => _set(false),
        onTapCancel: () => _set(false),
        onTap: widget.onTap,
        child: box,
      ),
    );
  }
}

/// Pressed-in surface for fields, tracks and selected segments' beds.
class Inset extends StatelessWidget {
  const Inset({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.radius = AppDimens.rField,
    this.outline,
  });
  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final Color? outline;

  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: _InsetPainter(context.c, radius, outline),
        child: Padding(padding: padding, child: child),
      );
}

class _InsetPainter extends CustomPainter {
  _InsetPainter(this.c, this.radius, this.outline);
  final AppColors c;
  final double radius;
  final Color? outline;

  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius));
    canvas.save();
    canvas.clipRRect(r);
    canvas.drawRRect(r, Paint()..color = c.base);
    void edge(Color color, double o) {
      final outer = Path()..addRect((Offset.zero & size).inflate(AppDimens.shadowBlur * 2));
      final hole = Path()..addRRect(r.shift(Offset(o, o)));
      canvas.drawPath(
          Path.combine(PathOperation.difference, outer, hole),
          Paint()
            ..color = color
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, AppDimens.insetBlur));
    }

    edge(c.shadowDark, AppDimens.insetOffset);
    edge(c.shadowLight, -AppDimens.insetOffset);
    canvas.restore();
    if (outline != null) {
      canvas.drawRRect(
          r,
          Paint()
            ..color = outline!
            ..style = PaintingStyle.stroke
            ..strokeWidth = AppDimens.hairline * 1.5);
    }
  }

  @override
  bool shouldRepaint(_InsetPainter o) => o.c != c || o.outline != outline || o.radius != radius;
}
