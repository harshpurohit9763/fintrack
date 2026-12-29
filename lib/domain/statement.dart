import '../core/utils/dates.dart';

/// One transaction of a bank statement. Money in is positive.
class StatementLine {
  StatementLine(this.date, this.amount, this.text, {this.balance, this.sure = true});
  final DateTime date;
  final int amount;

  /// After this transaction, as the bank printed it.
  final int? balance;
  final String text;

  /// False when it does not fit the balances before and after it.
  final bool sure;

  /// The same line gives the same print in every file that holds it, however
  /// the bank wraps its text.
  String print(String account) => [
        account,
        daysBetween(DateTime.utc(1970), date),
        amount,
        balance ?? text.toLowerCase().replaceAll(RegExp('[^a-z0-9]'), ''),
      ].join('|');
}

class StatementFile {
  const StatementFile(this.lines, {required this.hasBalance, this.unread = 0});

  /// Oldest first.
  final List<StatementLine> lines;
  final bool hasBalance;

  /// Rows that look like transactions but could not be understood.
  final int unread;
  int get unsure => lines.where((l) => !l.sure).length;
  bool get checked => hasBalance && unsure == 0 && unread == 0;
}

/// A row as found in the file, before it is understood.
class RawLine {
  RawLine(this.date, this.text, {this.out, this.into, this.amount, this.balance, this.sign});
  final String date;
  String text;

  /// Money out, money in, or one amount whose direction [sign] may give.
  final int? out, into, amount;
  final int? balance;
  final int? sign;
}

abstract final class StatementLines {
  static const _months = 'jan feb mar apr may jun jul aug sep oct nov dec';
  static final _numeric = RegExp(r'^(\d{1,4})[-/. ](\d{1,2})[-/. ](\d{2,4})(?!\d)');
  static final _named = RegExp(r'^(\d{1,2})[-/. ,]*([a-z]{3})[a-z]*[-/. ,]*(\d{4}|\d{2})(?!\d)',
      caseSensitive: false);
  static final _american = RegExp(r'^([a-z]{3})[a-z]*[-/. ]*(\d{1,2})[,/. -]+(\d{4}|\d{2})(?!\d)',
      caseSensitive: false);

  static int _year(String y) => y.length == 4 ? int.parse(y) : 2000 + int.parse(y);
  static DateTime? _day(int y, int m, int d) =>
      m < 1 || m > 12 || d < 1 || y < 1990 || y > 2200 || d > daysInMonth(y, m)
          ? null
          : dateOf(y, m, d);

  /// Reads a date. [monthFirst] settles 03/04/2026.
  static DateTime? date(String s, {bool monthFirst = false}) {
    s = s.trim();
    if (_numeric.firstMatch(s) case final m?) {
      final a = int.parse(m[1]!), b = int.parse(m[2]!);
      if (m[1]!.length == 4) return _day(a, b, int.parse(m[3]!));
      if (m[1]!.length > 2 || m[3]!.length == 3) return null;
      return monthFirst ? _day(_year(m[3]!), a, b) : _day(_year(m[3]!), b, a);
    }
    int month(String n) {
      final at = _months.indexOf(n.toLowerCase());
      return at % 4 == 0 ? at ~/ 4 + 1 : 0;
    }

    if (_named.firstMatch(s) case final m?) {
      return _day(_year(m[3]!), month(m[2]!), int.parse(m[1]!));
    }
    if (_american.firstMatch(s) case final m?) {
      return _day(_year(m[3]!), month(m[1]!), int.parse(m[2]!));
    }
    // Excel counts days from the end of 1899.
    final n = double.tryParse(s);
    return n != null && n > 25569 && n < 80000 ? DateTime.utc(1899, 12, 30 + n.floor()) : null;
  }

  static final _money = RegExp(r'^[-+(]?\s*(?:rs\.?|inr|[₹$€£])?\s*([-+]?[\d.,]*\d)\s*\)?\s*(cr|dr|c|d)?\.?\)?$',
      caseSensitive: false);

  /// Paise, and the direction if the text gives one: 1 in, -1 out.
  static (int, int?)? money(String s) {
    s = s.trim();
    final m = _money.firstMatch(s);
    if (m == null) return null;
    var n = m[1]!;
    // 1.234,56 is how much of Europe writes it.
    if (RegExp(r',\d{1,2}$').hasMatch(n) && !RegExp(r'\.\d+$').hasMatch(n)) {
      n = n.replaceAll('.', '').replaceAll(',', '.');
    }
    final v = double.tryParse(n.replaceAll(RegExp('[,+-]'), ''));
    if (v == null || v > 1e12) return null;
    final minus = s.startsWith('-') || s.startsWith('(') || n.startsWith('-');
    final mark = m[2]?.toLowerCase();
    return (
      (v * 100).round(),
      mark == null ? (minus ? -1 : null) : (mark.startsWith('c') ? 1 : -1)
    );
  }

  /// Turns raw rows into transactions, and uses the bank's running balance to
  /// settle directions and to catch every misread amount.
  static StatementFile finish(List<RawLine> raw, {bool card = false, int unread = 0}) {
    List<DateTime?> dates(bool monthFirst) =>
        [for (final r in raw) date(r.date, monthFirst: monthFirst)];
    int score(List<DateTime?> d) {
      final known = d.nonNulls.toList();
      var up = 0, down = 0;
      for (var i = 1; i < known.length; i++) {
        if (known[i].isAfter(known[i - 1])) up++;
        if (known[i].isBefore(known[i - 1])) down++;
      }
      // Unreadable dates weigh most, then dates that jump about.
      return (d.length - known.length) * 1000 + (up < down ? up : down);
    }

    final byDay = dates(false), byMonth = dates(true);
    final read = score(byMonth) < score(byDay) ? byMonth : byDay;
    var rows = <(DateTime, RawLine)>[];
    for (final (i, r) in raw.indexed) {
      final d = read[i];
      d == null ? unread++ : rows.add((d, r));
    }
    int signed(RawLine r) {
      final into = r.into ?? 0, out = r.out ?? 0;
      if (into != 0 || out != 0) return into - out;
      final a = r.amount ?? 0;
      return a * (r.sign ?? (card ? -1 : 1));
    }

    // Counts the rows whose balance follows from the one before.
    int fits(List<(DateTime, RawLine)> l) {
      var n = 0;
      for (var i = 1; i < l.length; i++) {
        final a = l[i - 1].$2.balance, b = l[i].$2.balance;
        if (a != null && b != null && (b - a).abs() == signed(l[i].$2).abs()) n++;
      }
      return n;
    }

    final turned = rows.reversed.toList();
    final newestFirst = rows.length > 1 && rows.first.$1.isAfter(rows.last.$1);
    final straight = fits(rows), back = fits(turned);
    if (back > straight || (back == straight && newestFirst)) rows = turned;

    final hasBalance = !card && rows.where((r) => r.$2.balance != null).length > rows.length / 2;
    final out = <StatementLine>[];
    int? before;
    for (final (d, r) in rows) {
      var a = signed(r);
      final b = r.balance;
      if (a == 0) {
        // "Opening balance" and the like: nothing moved.
        before = b ?? before;
        continue;
      }
      var sure = true;
      if (hasBalance) {
        if (b == null) {
          sure = false;
        } else if (before != null && b - before != a) {
          b - before == -a ? a = -a : sure = false;
        }
        // Nothing before it to compare with, and the file does not say.
        if (before == null && r.sign == null && r.out == null && r.into == null) sure = false;
        before = b ?? before;
      }
      out.add(StatementLine(d, a, r.text.replaceAll(RegExp(r'\s+'), ' ').trim(),
          balance: hasBalance ? b : null, sure: sure));
    }
    return StatementFile(out, hasBalance: hasBalance, unread: unread);
  }
}

/// What a column of a statement holds, told by its heading.
enum StatementColumn { date, valueDate, text, out, into, amount, type, balance }

abstract final class StatementHeads {
  static final _heads = <(StatementColumn, RegExp)>[
    (StatementColumn.balance, _r(r'balance|\bbal\b')),
    (StatementColumn.valueDate, _r(r'value\s*(?:date|dt)|posting date|\bpost date')),
    (StatementColumn.date, _r(r'\bdate\b|\bdt\b|^date')),
    (StatementColumn.type, _r(r'^\s*(?:dr\s*/\s*cr|cr\s*/\s*dr|type|d\s*/\s*c|debit\s*/\s*credit)\s*\.?$|transaction type')),
    (StatementColumn.text, _r(r'narration|description|particular|detail|remark')),
    (StatementColumn.out, _r(r'withdraw|debit|paid out|money out|payments?\b(?! mode)|\bdr\b|spent')),
    (StatementColumn.into, _r(r'deposit|credit|paid in|money in|receipts?\b|\bcr\b|received')),
    (StatementColumn.amount, _r(r'amount|\bamt\b|\binr\b')),
    (StatementColumn.text, _r(r'transaction|merchant|payee|memo|name')),
  ];
  static RegExp _r(String s) => RegExp(s, caseSensitive: false);

  static StatementColumn? of(String head) => head.trim().isEmpty || head.length > 48
      ? null
      : _heads.where((h) => h.$2.hasMatch(head)).firstOrNull?.$1;

  static bool complete(Iterable<StatementColumn?> c) =>
      (c.contains(StatementColumn.date) || c.contains(StatementColumn.valueDate)) &&
      (c.contains(StatementColumn.amount) ||
          c.contains(StatementColumn.out) ||
          c.contains(StatementColumn.into));
}
