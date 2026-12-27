import 'package:flutter/material.dart';

import '../../domain/enums.dart';

/// Every colour in the app, once per theme.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.base,
    required this.surface,
    required this.glass,
    required this.glassEdge,
    required this.shadowDark,
    required this.shadowLight,
    required this.glowA,
    required this.glowB,
    required this.ink,
    required this.inkSoft,
    required this.inkFaint,
    required this.primary,
    required this.onPrimary,
    required this.scrim,
    required this.paid,
    required this.pending,
    required this.overdue,
    required this.upcoming,
    required this.newEmi,
    required this.oldEmi,
    required this.income,
    required this.spend,
    required this.chart,
  });

  final Color base, surface, glass, glassEdge, shadowDark, shadowLight, glowA, glowB;
  final Color ink, inkSoft, inkFaint, primary, onPrimary, scrim;
  final Color paid, pending, overdue, upcoming, newEmi, oldEmi, income, spend;
  final List<Color> chart;

  static const light = AppColors(
    base: Color(0xFFE6ECED),
    surface: Color(0xFFEAF0F1),
    glass: Color(0xB3F6FAFA),
    glassEdge: Color(0xCCFFFFFF),
    shadowDark: Color(0x33647C82),
    shadowLight: Color(0xE6FFFFFF),
    glowA: Color(0x6687C4BE),
    glowB: Color(0x59EBC27A),
    ink: Color(0xFF0E2A30),
    inkSoft: Color(0xFF48636A),
    inkFaint: Color(0xFF6B8389),
    primary: Color(0xFF0B5A61),
    onPrimary: Color(0xFFF3FAF9),
    scrim: Color(0x660E2A30),
    paid: Color(0xFF1B7A50),
    pending: Color(0xFF9A6200),
    overdue: Color(0xFFB9342C),
    upcoming: Color(0xFF2C639F),
    newEmi: Color(0xFF7B3F94),
    oldEmi: Color(0xFF5F7379),
    income: Color(0xFF1B7A50),
    spend: Color(0xFFB65A2B),
    chart: [
      Color(0xFF0B5A61),
      Color(0xFFD39A35),
      Color(0xFFB65A2B),
      Color(0xFF2C639F),
      Color(0xFF7B3F94),
      Color(0xFF5E9B57),
      Color(0xFF8A9BA0),
    ],
  );

  static const dark = AppColors(
    base: Color(0xFF121C1F),
    surface: Color(0xFF18252A),
    glass: Color(0x99223338),
    glassEdge: Color(0x2EDCEFF0),
    shadowDark: Color(0x99060B0D),
    shadowLight: Color(0x14B9DCE0),
    glowA: Color(0x4D176E72),
    glowB: Color(0x338A5E17),
    ink: Color(0xFFE9F2F2),
    inkSoft: Color(0xFFA9BEC2),
    inkFaint: Color(0xFF879DA2),
    primary: Color(0xFF6CC8C3),
    onPrimary: Color(0xFF07282B),
    scrim: Color(0x99060B0D),
    paid: Color(0xFF63C795),
    pending: Color(0xFFEBB04D),
    overdue: Color(0xFFF2857B),
    upcoming: Color(0xFF7FB2EA),
    newEmi: Color(0xFFCB9AE0),
    oldEmi: Color(0xFF97AAAF),
    income: Color(0xFF63C795),
    spend: Color(0xFFEE9A6C),
    chart: [
      Color(0xFF6CC8C3),
      Color(0xFFEBB04D),
      Color(0xFFEE9A6C),
      Color(0xFF7FB2EA),
      Color(0xFFCB9AE0),
      Color(0xFF93CB8B),
      Color(0xFF97AAAF),
    ],
  );

  Color status(EmiStatus s) => switch (s) {
        EmiStatus.paid || EmiStatus.paidLate => paid,
        EmiStatus.overdue => overdue,
        EmiStatus.pending => pending,
        EmiStatus.upcoming => upcoming,
      };

  Color vintage(EmiVintage v) => switch (v) {
        EmiVintage.current => newEmi,
        _ => oldEmi,
      };

  Color series(int i) => chart[i % chart.length];

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(AppColors? other, double t) => t < 0.5 || other == null ? this : other;
}
