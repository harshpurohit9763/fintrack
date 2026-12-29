import 'package:flutter/widgets.dart';

/// The only place for sizes. Change a value here and the whole app follows.
abstract final class AppDimens {
  // Spacing
  static const xxs = 4.0, xs = 8.0, sm = 12.0, md = 16.0, lg = 20.0, xl = 28.0, xxl = 40.0;

  static const page = EdgeInsets.symmetric(horizontal: lg);
  static const card = EdgeInsets.all(lg);
  static const cardTight = EdgeInsets.symmetric(horizontal: md, vertical: sm);
  static const field = EdgeInsets.symmetric(horizontal: md, vertical: sm);
  static const chip = EdgeInsets.symmetric(horizontal: sm, vertical: xs);
  static const badge = EdgeInsets.symmetric(horizontal: xs, vertical: 3);
  static const sheetHead = EdgeInsets.fromLTRB(lg, sm, lg, md);
  static const sheetBody = EdgeInsets.fromLTRB(lg, 0, lg, lg);

  // Radii
  static const rCard = 22.0, rField = 14.0, rChip = 12.0, rSheet = 30.0, rBar = 6.0, rNav = 28.0;

  // Heights
  static const button = 52.0, fieldMin = 52.0, nav = 66.0, iconBox = 42.0, touch = 48.0;
  static const chart = 190.0, donut = 168.0, donutStroke = 20.0, flowBar = 16.0, progress = 10.0;
  static const emptyIcon = 72.0, grabber = 40.0, grabberHeight = 4.0, accentEdge = 4.0;
  static const switchWidth = 52.0, switchHeight = 30.0, legendDot = 10.0;
  static const thumb = 84.0;
  static const bullet = 6.0, lineChart = 150.0;
  static const segmented = 46.0, chatBubbleMax = 0.84, sheetMax = 0.9, trailingMax = 0.36;

  /// Room under a list for the floating nav bar.
  static const navClearance = 130.0;

  // Icons
  static const iconSm = 18.0, iconMd = 22.0, iconLg = 28.0;

  // Text sizes
  static const tDisplay = 40.0,
      tTitle = 26.0,
      tHeading = 19.0,
      tAmount = 18.0,
      tBody = 15.0,
      tLabel = 13.0,
      tCaption = 12.0;

  // Depth
  static const blur = 22.0, shadowBlur = 16.0, shadowOffset = 6.0, controlDepth = 0.55, hairline = 1.0;
  static const insetBlur = 6.0, insetOffset = 3.0;

  // Motion
  static const fast = Duration(milliseconds: 160);
  static const medium = Duration(milliseconds: 320);
  static const curve = Curves.easeOutCubic;
  static const morph = Duration(milliseconds: 700), morphCurve = Curves.easeInOutCubic;
  static const typing = Duration(milliseconds: 38);
}
