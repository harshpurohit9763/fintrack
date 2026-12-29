import 'package:intl/intl.dart';

import '../constants/app_strings.dart';

/// How a currency is written. [lakh] groups digits as 12,34,567.
typedef CurrencyStyle = ({String sign, bool lakh});

/// Money and date text. Amounts are paise, or the hundredth of any other unit.
abstract final class Fmt {
  static const rupee = 'INR';
  static const currencies = <String, CurrencyStyle>{
    rupee: (sign: '₹', lakh: true),
    'USD': (sign: '\$', lakh: false),
    'EUR': (sign: '€', lakh: false),
    'GBP': (sign: '£', lakh: false),
    'AED': (sign: 'AED ', lakh: false),
    'SAR': (sign: 'SAR ', lakh: false),
    'QAR': (sign: 'QAR ', lakh: false),
    'EGP': (sign: 'EGP ', lakh: false),
    'MAD': (sign: 'MAD ', lakh: false),
    'AUD': (sign: 'A\$', lakh: false),
    'CAD': (sign: 'C\$', lakh: false),
    'NZD': (sign: 'NZ\$', lakh: false),
    'SGD': (sign: 'S\$', lakh: false),
    'MYR': (sign: 'RM ', lakh: false),
    'IDR': (sign: 'Rp ', lakh: false),
    'PHP': (sign: '₱', lakh: false),
    'BDT': (sign: 'Tk ', lakh: true),
    'NPR': (sign: 'NRs ', lakh: true),
    'PKR': (sign: 'Rs ', lakh: true),
    'LKR': (sign: 'LKR ', lakh: false),
    'BRL': (sign: 'R\$ ', lakh: false),
    'MXN': (sign: 'MX\$', lakh: false),
    'COP': (sign: 'COL\$', lakh: false),
    'ZAR': (sign: 'R ', lakh: false),
    'NGN': (sign: '₦', lakh: false),
    'KES': (sign: 'KSh ', lakh: false),
    'CHF': (sign: 'CHF ', lakh: false),
  };

  static String _currency = rupee;
  static String get currency => _currency;
  static set currency(String c) => _currency = currencies.containsKey(c) ? c : rupee;
  static bool get isRupee => _currency == rupee;
  static CurrencyStyle get _style => currencies[_currency]!;
  static String get sign => _style.sign.trim();

  // English digits and separators everywhere, as that is what is typed too.
  static final _lakh = NumberFormat('#,##,##0', 'en_US'), _thousand = NumberFormat('#,##0', 'en_US');
  static NumberFormat get _plain => _style.lakh ? _lakh : _thousand;

  /// Finds amounts this class has written.
  static RegExp get amount => RegExp('${RegExp.escape(sign)}\\s?[\\d,]*\\d(?:\\.\\d+)?');

  static String _put(bool minus, String s) => '${minus ? '-' : ''}${_style.sign}$s';

  static String money(int paise) {
    final r = (paise.abs() / 100).round();
    return _put(paise < 0 && r > 0, _plain.format(r));
  }

  static String exact(int paise) {
    final a = paise.abs();
    return a % 100 == 0
        ? money(paise)
        : _put(paise < 0, '${_plain.format(a ~/ 100)}.${(a % 100).toString().padLeft(2, '0')}');
  }

  /// 25,00,000 -> 25 L, for tight spaces.
  static String short(int paise) {
    final a = paise.abs() / 100;
    final units = _style.lakh
        ? const [(1e7, 'Cr'), (1e5, 'L'), (1e3, 'K')]
        : const [(1e9, 'B'), (1e6, 'M'), (1e3, 'K')];
    for (final (size, name) in units) {
      if (a >= size) return _put(paise < 0, '${_trim(a / size)} $name');
    }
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
  static String iso(DateTime d) => DateFormat('yyyy-MM-dd', 'en_US').format(d);

  /// The plain name of an AI model file: gemma-4-E2B-it.litertlm is Gemma.
  static String modelName(String file) {
    final n = RegExp(r'[A-Za-z]+').firstMatch(file.split(RegExp(r'[/\\]')).last)?[0] ?? '';
    return n.isEmpty ? '' : n[0].toUpperCase() + n.substring(1).toLowerCase();
  }

  static String months(int n) {
    final y = n ~/ 12, m = n % 12;
    return [
      if (y > 0) '$y ${AppStrings.yearUnit}',
      if (m > 0 || y == 0) '$m ${AppStrings.monthUnit}'
    ].join(' ');
  }
}
