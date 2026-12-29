import 'package:flutter/foundation.dart';
import 'package:pdfrx/pdfrx.dart';

import '../domain/enums.dart';
import '../domain/statement.dart';
import 'sheet_files.dart';

class StatementException implements Exception {
  const StatementException(this.problem);
  final StatementProblem problem;
}

/// Reads a bank or card statement the user picked. Nothing leaves the phone
/// and nothing of the file is kept.
abstract final class StatementReader {
  static bool isPdf(Uint8List b) =>
      b.length > 5 && String.fromCharCodes(b.take(1024)).contains('%PDF-');

  static Future<StatementFile> read(Uint8List bytes, {String? password, bool card = false}) async {
    final StatementFile file;
    try {
      file = isPdf(bytes)
          ? fromWords(await _words(bytes, password), card: card)
          : fromGrid(SheetFiles.read(bytes), card: card);
    } on StatementException {
      rethrow;
    } on LockedFileException {
      throw const StatementException(StatementProblem.password);
    } catch (e) {
      debugPrint('Statement not read: $e');
      throw const StatementException(StatementProblem.broken);
    }
    if (file.lines.isEmpty) throw const StatementException(StatementProblem.noTable);
    return file;
  }

  // Tables

  static StatementFile fromGrid(List<List<String>> grid, {bool card = false}) {
    var head = -1;
    var columns = <StatementColumn?>[];
    for (final (i, row) in grid.indexed) {
      final c = [for (final x in row) StatementHeads.of(x)];
      if (StatementHeads.complete(c)) {
        (head, columns) = (i, c);
        break;
      }
    }
    if (head < 0) throw const StatementException(StatementProblem.noTable);
    int at(StatementColumn c) => columns.indexOf(c);
    final date = at(StatementColumn.date) >= 0
        ? at(StatementColumn.date)
        : at(StatementColumn.valueDate);
    var text = at(StatementColumn.text);
    if (text < 0) text = columns.indexOf(null);
    final raw = <RawLine>[];
    var unread = 0;
    for (final row in grid.skip(head + 1)) {
      String cell(int i) => i < 0 || i >= row.length ? '' : row[i];
      (int, int?)? money(StatementColumn c) => StatementLines.money(cell(at(c)));
      final out = money(StatementColumn.out), into = money(StatementColumn.into);
      final amount = money(StatementColumn.amount), balance = money(StatementColumn.balance);
      final moves = (out?.$1 ?? 0) + (into?.$1 ?? 0) + (amount?.$1 ?? 0) > 0;
      final day = cell(date);
      if (StatementLines.date(day) == null && StatementLines.date(day, monthFirst: true) == null) {
        if (!moves && raw.isNotEmpty && day.isEmpty && cell(text).isNotEmpty) {
          raw.last.text += ' ${cell(text)}';
        }
        // Totals under the table have amounts too, but no balance.
        if (moves && balance != null && day.isNotEmpty && StatementLines.money(day) == null) unread++;
        continue;
      }
      final type = cell(at(StatementColumn.type)).toLowerCase();
      raw.add(RawLine(day, cell(text),
          out: out?.$1,
          into: into?.$1,
          amount: amount?.$1,
          sign: amount?.$2 ??
              (type.contains(RegExp(r'\bcr|credit|deposit'))
                  ? 1
                  : type.contains(RegExp(r'\bdr|debit|withdraw'))
                      ? -1
                      : null),
          balance: balance == null ? null : balance.$1 * (balance.$2 ?? 1)));
    }
    return StatementLines.finish(raw, card: card, unread: unread);
  }

  // PDF

  static Future<List<List<PdfWord>>> _words(Uint8List bytes, String? password) async {
    await pdfrxFlutterInitialize();
    var asked = false;
    final PdfDocument doc;
    try {
      doc = await PdfDocument.openData(bytes, passwordProvider: () {
        if (asked) return null;
        asked = true;
        return password;
      });
    } on PdfPasswordException {
      throw StatementException(
          password == null ? StatementProblem.password : StatementProblem.wrongPassword);
    }
    try {
      final lines = <List<PdfWord>>[];
      for (final page in doc.pages) {
        final t = await page.loadText();
        if (t != null) lines.addAll(_lines(t, lines.isEmpty ? 0 : page.pageNumber * 10000));
      }
      if (lines.isEmpty) throw const StatementException(StatementProblem.scanned);
      return lines;
    } finally {
      await doc.dispose();
    }
  }

  /// Letters into words and words into lines, by where they stand.
  static List<List<PdfWord>> _lines(PdfPageRawText t, double offset) {
    // Boxes hug each letter, so a comma is tiny and hangs low. Distances are
    // measured by how tall letters usually are here.
    final tall = [
      for (final r in t.charRects)
        if (r.top - r.bottom > 0) r.top - r.bottom
    ]..sort();
    if (tall.isEmpty) return const [];
    final usual = tall[tall.length * 2 ~/ 3];
    final words = <PdfWord>[];
    final s = StringBuffer();
    PdfRect? box;
    void end() {
      if (box != null && s.isNotEmpty) {
        words.add(PdfWord(s.toString(), box!.left, box!.right, offset - box!.top,
            offset - box!.bottom, usual));
      }
      s.clear();
      box = null;
    }

    final codes = t.fullText.codeUnits;
    for (var i = 0; i < codes.length && i < t.charRects.length; i++) {
      final c = String.fromCharCode(codes[i]), r = t.charRects[i];
      if (c.trim().isEmpty || r.right <= r.left) {
        end();
        continue;
      }
      final b = box;
      if (b != null) {
        final own = b.top - b.bottom, h = own > usual ? own : usual;
        final apart = r.left - b.right;
        final level = r.bottom < b.top + h * 0.3 && r.top > b.bottom - h * 0.3;
        // PDFium already puts a space between most words.
        if (!level || apart > h * 0.6 || apart < -h) end();
      }
      final n = box;
      box = n == null
          ? r
          : PdfRect(n.left < r.left ? n.left : r.left, n.top > r.top ? n.top : r.top,
              n.right > r.right ? n.right : r.right, n.bottom < r.bottom ? n.bottom : r.bottom);
      s.write(c);
    }
    end();
    words.sort((a, b) => a.middle.compareTo(b.middle));
    final lines = <List<PdfWord>>[];
    for (final w in words) {
      final last = lines.lastOrNull;
      if (last != null && (w.middle - last.first.middle).abs() < w.height * 0.7) {
        last.add(w);
      } else {
        lines.add([w]);
      }
    }
    return [for (final l in lines) l..sort((a, b) => a.left.compareTo(b.left))];
  }

  static final _amount =
      RegExp(r'^[-+(]?(?:rs\.?|inr|₹)?\d[\d,]*\.\d{2}\)?(?:cr|dr)?\.?$', caseSensitive: false);
  static final _mark = RegExp(r'^\(?(cr|dr)\.?\)?$', caseSensitive: false);

  static StatementFile fromWords(List<List<PdfWord>> lines, {bool card = false}) {
    // Where each kind of amount stands, from the latest heading.
    var heads = <(StatementColumn, double)>[];
    final raw = <RawLine>[];
    PdfWord? above;
    double? textLeft, textRight;
    for (final (i, line) in lines.indexed) {
      final head = _heading(lines, i);
      if (head != null) {
        heads = head;
        above = null;
        continue;
      }
      final (day, used) = _dateAt(line);
      final amounts = <(PdfWord, int, int?)>[];
      for (var k = used; k < line.length; k++) {
        if (!_amount.hasMatch(line[k].text)) continue;
        var m = StatementLines.money(line[k].text)!;
        if (k + 1 < line.length && _mark.hasMatch(line[k + 1].text)) {
          m = (m.$1, line[k + 1].text.toLowerCase().contains('c') ? 1 : -1);
        }
        amounts.add((line[k], m.$1, m.$2));
      }
      if (day == null || amounts.isEmpty) {
        // Long texts go on in the next line, right below and inside the column.
        final a = above;
        if (day == null &&
            amounts.isEmpty &&
            a != null &&
            textLeft != null &&
            line.first.middle - a.middle < a.height * 2.4 &&
            line.first.left > textLeft - a.height &&
            line.last.right < textRight! + a.height * 12) {
          raw.last.text += ' ${line.map((w) => w.text).join(' ')}';
          above = line.first;
        } else if (day == null) {
          above = null;
        }
        continue;
      }
      final first = amounts.first.$1;
      final words = [
        for (final w in line.skip(used))
          if (w.right <= first.left && !_mark.hasMatch(w.text)) w
      ];
      final by = <StatementColumn, (int, int?)>{};
      if (heads.isEmpty) {
        final hasBalance = !card && amounts.length > 1;
        if (hasBalance) by[StatementColumn.balance] = (amounts.last.$2, amounts.last.$3);
        final a = amounts[hasBalance ? amounts.length - 2 : amounts.length - 1];
        by[StatementColumn.amount] = (a.$2, a.$3);
      } else {
        for (final (w, v, sign) in amounts) {
          final near = heads.reduce((a, b) =>
              (a.$2 - w.right).abs() <= (b.$2 - w.right).abs() ? a : b);
          by[near.$1] = (v, sign);
        }
      }
      final amount = by[StatementColumn.amount], balance = by[StatementColumn.balance];
      raw.add(RawLine(day, words.map((w) => w.text).join(' '),
          out: by[StatementColumn.out]?.$1,
          into: by[StatementColumn.into]?.$1,
          amount: amount?.$1,
          sign: amount?.$2,
          balance: balance == null ? null : balance.$1 * (balance.$2 ?? 1)));
      above = line.first;
      if (words.isNotEmpty) (textLeft, textRight) = (words.first.left, words.last.right);
    }
    return StatementLines.finish(raw, card: card);
  }

  /// A date at the start of the line, after a serial number at most, and how
  /// many words it and a second date take.
  static (String?, int) _dateAt(List<PdfWord> line) {
    String? found;
    var used = 0;
    for (var start = 0; start < line.length && start < (found == null ? 2 : used + 1); start++) {
      if (found != null && start < used) continue;
      if (found == null && start == 1 && !RegExp(r'^\d{1,4}\.?$').hasMatch(line[0].text)) break;
      for (var n = 1; n <= 3; n++) {
        if (start + n > line.length) continue;
        final s = line.skip(start).take(n).map((w) => w.text).join(' ');
        // A bare number would pass as an Excel date.
        if (!s.contains(RegExp(r'[-/. ]'))) continue;
        if (double.tryParse(s) != null) continue;
        if (StatementLines.date(s) == null && StatementLines.date(s, monthFirst: true) == null) continue;
        found ??= s;
        used = start + n;
        break;
      }
    }
    return (found, used);
  }

  /// The right edges of the amount columns, day line [i] is a heading.
  /// Headings can take two lines, such as "Withdrawal" above "Amt.".
  static List<(StatementColumn, double)>? _heading(List<List<PdfWord>> lines, int i) {
    final line = lines[i];
    if (line.any((w) => _amount.hasMatch(w.text))) return null;
    List<(StatementColumn, double)> money(List<PdfWord> l) => [
          for (final cell in _cells(l))
            if (StatementHeads.of(cell.text) case final c?
                when c == StatementColumn.out ||
                    c == StatementColumn.into ||
                    c == StatementColumn.amount ||
                    c == StatementColumn.balance)
              (c, cell.right)
        ];
    final kinds = [for (final c in _cells(line)) StatementHeads.of(c.text)];
    final near = [
      for (final j in [i - 1, i + 1])
        if (j >= 0 &&
            j < lines.length &&
            (lines[j].first.middle - line.first.middle).abs() < line.first.height * 2.2 &&
            !lines[j].any((w) => _amount.hasMatch(w.text)))
          lines[j]
    ];
    final all = [...kinds, for (final l in near) for (final c in _cells(l)) StatementHeads.of(c.text)];
    if (!kinds.contains(StatementColumn.date) && !kinds.contains(StatementColumn.valueDate)) {
      return null;
    }
    if (!StatementHeads.complete(all)) return null;
    final found = [...money(line), for (final l in near) ...money(l)];
    final out = <(StatementColumn, double)>[];
    for (final f in found) {
      final same = out.indexWhere((o) => (o.$2 - f.$2).abs() < line.first.height * 2);
      if (same < 0) {
        out.add(f);
      } else if (out[same].$1 == StatementColumn.amount) {
        // "Withdrawal" says more than the "Amount" below it.
        out[same] = f;
      }
    }
    return out.isEmpty ? null : out;
  }

  /// Words close together make one heading.
  static List<PdfWord> _cells(List<PdfWord> line) {
    final out = <PdfWord>[];
    for (final w in line) {
      final last = out.lastOrNull;
      if (last != null && w.left - last.right < w.height * 0.8) {
        out.last = PdfWord('${last.text} ${w.text}', last.left, w.right, last.top, last.bottom, w.height);
      } else {
        out.add(w);
      }
    }
    return out;
  }
}

/// A word on a page. [top] and [bottom] grow downwards through the whole file.
class PdfWord {
  const PdfWord(this.text, this.left, this.right, this.top, this.bottom, this.height);
  final String text;
  final double left, right, top, bottom;
  double get middle => (top + bottom) / 2;

  /// Of the letters around it, as its own may all be small.
  final double height;
}
