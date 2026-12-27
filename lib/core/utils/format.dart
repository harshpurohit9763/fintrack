import 'package:intl/intl.dart';

/// Money and date text, Indian grouping. Amounts are paise.
abstract final class Fmt {
  static final _whole = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
  static final _exact = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 2);
  static final _plain = NumberFormat.decimalPattern('en_IN');

  static String money(int paise) => _whole.format((paise / 100).round());
  static String exact(int paise) => paise % 100 == 0 ? money(paise) : _exact.format(paise / 100);

  /// 25,00,000 -> 25 L, for tight spaces.
  static String short(int paise) {
    final r = paise / 100, a = r.abs();
    if (a >= 1e7) return '₹${_trim(r / 1e7)} Cr';
    if (a >= 1e5) return '₹${_trim(r / 1e5)} L';
    if (a >= 1e3) return '₹${_trim(r / 1e3)} K';
    return money(paise);
  }

  static String _trim(double v) =>
      v.toStringAsFixed(v.abs() >= 100 ? 0 : 2).replaceFirst(RegExp(r'\.?0+$'), '');

  static String rate(double r) => '${number(r)}%';
  static String number(double r) =>
      r == r.roundToDouble() ? r.toStringAsFixed(0) : r.toString();
  static String percent(double ratio) {
    if (ratio > 0 && ratio < 0.01) return '<1%';
    if (ratio > 0.99 && ratio < 1) return '>99%';
    return '${(ratio * 100).round()}%';
  }

  /// Text for an input field, no symbol.
  static String input(int? paise) => paise == null
      ? ''
      : paise % 100 == 0
          ? _plain.format(paise ~/ 100)
          : (paise / 100).toStringAsFixed(2);

  static int? parseMoney(String s) {
    final v = double.tryParse(s.replaceAll(RegExp(r'[^0-9.]'), ''));
    return v == null || !v.isFinite || v > 1e12 ? null : (v * 100).round();
  }

  static double? parseRate(String s) => double.tryParse(s.trim());

  static String day(DateTime d) => DateFormat('d MMM yyyy').format(d);
  static String dayShort(DateTime d) => DateFormat('d MMM').format(d);
  static String month(DateTime d) => DateFormat('MMMM yyyy').format(d);
  static String monthShort(DateTime d) => DateFormat('MMM').format(d);
  static String monthYear(DateTime d) => DateFormat('MMM yyyy').format(d);
  static String iso(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

  /// The plain name of an AI model file: gemma-4-E2B-it.litertlm is Gemma.
  static String modelName(String file) {
    final n = RegExp(r'[A-Za-z]+').firstMatch(file.split(RegExp(r'[/\\]')).last)?[0] ?? '';
    return n.isEmpty ? '' : n[0].toUpperCase() + n.substring(1).toLowerCase();
  }

  static String months(int n) {
    final y = n ~/ 12, m = n % 12;
    return [if (y > 0) '$y yr', if (m > 0 || y == 0) '$m mo'].join(' ');
  }
}
