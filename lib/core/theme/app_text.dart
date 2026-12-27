import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_dimens.dart';

/// The only place for fonts and text styles.
@immutable
class AppText extends ThemeExtension<AppText> {
  const AppText._(this._c);
  factory AppText.of(AppColors c) => AppText._(c);

  static const family = 'Roboto';
  static const figures = 'RobotoCondensed';
  static const pdfRegular = 'assets/fonts/roboto-regular.ttf';
  static const pdfBold = 'assets/fonts/roboto-bold.ttf';

  final AppColors _c;

  TextStyle _s(String f, double size, FontWeight w, Color color, double height) => TextStyle(
        fontFamily: f,
        fontSize: size,
        fontWeight: w,
        color: color,
        height: height,
        decoration: TextDecoration.none,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  TextStyle get display => _s(figures, AppDimens.tDisplay, FontWeight.w700, _c.ink, 1.1);
  TextStyle get title => _s(family, AppDimens.tTitle, FontWeight.w700, _c.ink, 1.2);
  TextStyle get heading => _s(family, AppDimens.tHeading, FontWeight.w700, _c.ink, 1.3);
  TextStyle get amount => _s(figures, AppDimens.tAmount, FontWeight.w700, _c.ink, 1.25);
  TextStyle get body => _s(family, AppDimens.tBody, FontWeight.w400, _c.ink, 1.45);
  TextStyle get strong => _s(family, AppDimens.tBody, FontWeight.w500, _c.ink, 1.4);
  TextStyle get label => _s(family, AppDimens.tLabel, FontWeight.w500, _c.inkSoft, 1.35);
  TextStyle get caption => _s(family, AppDimens.tCaption, FontWeight.w400, _c.inkSoft, 1.35);
  TextStyle get button => _s(family, AppDimens.tBody, FontWeight.w700, _c.onPrimary, 1.2);

  @override
  AppText copyWith() => this;
  @override
  AppText lerp(AppText? other, double t) => t < 0.5 || other == null ? this : other;
}
