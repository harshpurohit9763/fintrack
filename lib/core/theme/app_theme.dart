import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';
import 'app_dimens.dart';
import 'app_text.dart';

export 'app_colors.dart';
export 'app_dimens.dart';
export 'app_text.dart';

extension ThemeX on BuildContext {
  AppColors get c => Theme.of(this).extension<AppColors>()!;
  AppText get t => Theme.of(this).extension<AppText>()!;
}

abstract final class AppTheme {
  static final light = _build(AppColors.light, Brightness.light);
  static final dark = _build(AppColors.dark, Brightness.dark);

  static ThemeData _build(AppColors c, Brightness b) {
    final t = AppText.of(c);
    final scheme = ColorScheme.fromSeed(seedColor: c.primary, brightness: b).copyWith(
      primary: c.primary,
      onPrimary: c.onPrimary,
      surface: c.surface,
      onSurface: c.ink,
      onSurfaceVariant: c.inkSoft,
      error: c.overdue,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: b,
      colorScheme: scheme,
      scaffoldBackgroundColor: c.base,
      fontFamily: AppText.family,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      extensions: [c, t],
      textTheme: TextTheme(
        bodyLarge: t.body,
        bodyMedium: t.body,
        bodySmall: t.caption,
        titleSmall: t.label,
        titleMedium: t.strong,
        titleLarge: t.heading,
        labelLarge: t.strong,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: c.primary,
        selectionColor: c.primary.withValues(alpha: 0.25),
        selectionHandleColor: c.primary,
      ),
      appBarTheme: AppBarTheme(
        systemOverlayStyle:
            (b == Brightness.dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
                .copyWith(statusBarColor: Colors.transparent),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: Colors.transparent,
        dayStyle: t.strong,
        weekdayStyle: t.caption,
        yearStyle: t.strong,
        subHeaderForegroundColor: c.ink,
        dayShape: WidgetStatePropertyAll(RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimens.rChip))),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
      }),
    );
  }
}
