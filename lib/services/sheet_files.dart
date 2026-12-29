import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

/// The rows and cells of a CSV, a web table, or an Excel file, as text.
abstract final class SheetFiles {
  static bool isZip(Uint8List b) => b.length > 4 && b[0] == 0x50 && b[1] == 0x4B;
  static bool isOld(Uint8List b) =>
      b.length > 512 && b[0] == 0xD0 && b[1] == 0xCF && b[2] == 0x11 && b[3] == 0xE0;

  static List<List<String>> read(Uint8List bytes) {
    if (isZip(bytes)) return _xlsx(bytes);
    if (isOld(bytes)) return OldExcel(bytes).rows;
    final text = _decode(bytes);
    return RegExp(r'<t[rd][\s>]', caseSensitive: false).hasMatch(text)
        ? _html(text)
        : _separated(text);
  }

  static String _decode(Uint8List b) {
    if (b.length > 1 && b[0] == 0xFF && b[1] == 0xFE) {
      return String.fromCharCodes(
          [for (var i = 2; i + 1 < b.length; i += 2) b[i] | b[i + 1] << 8]);
    }
    try {
      final s = utf8.decode(b);
      return s.startsWith('\uFEFF') ? s.substring(1) : s;
    } on FormatException {
      return latin1.decode(b);
    }
  }

  static List<List<String>> _separated(String text) {
    // The separator that splits the most lines into the same many parts.
    var by = ',', best = 0;
    final sample = const LineSplitter().convert(text).take(60);
    for (final s in [',', '\t', ';', '|']) {
      final counts = <int, int>{};
      for (final l in sample) {
        final n = s.allMatches(l).length;
        if (n >= 2) counts[n] = (counts[n] ?? 0) + n;
      }
      final top = counts.values.fold(0, (a, b) => a > b ? a : b);
      if (top > best) (by, best) = (s, top);
    }
    final rows = <List<String>>[];
    var row = <String>[], quoted = false;
    final cell = StringBuffer();
    void endCell() {
      row.add(cell.toString().trim());
      cell.clear();
    }

    void endRow() {
      endCell();
      if (row.any((c) => c.isNotEmpty)) rows.add(row);
      row = [];
    }

    for (var i = 0; i < text.length; i++) {
      final c = text[i];
      if (quoted) {
        if (c != '"') {
          cell.write(c);
        } else if (i + 1 < text.length && text[i + 1] == '"') {
          cell.write('"');
          i++;
        } else {
          quoted = false;
        }
      } else if (c == '"' && cell.toString().trim().isEmpty) {
        cell.clear();
        quoted = true;
      } else if (c == by) {
        endCell();
      } else if (c == '\n') {
        endRow();
      } else if (c != '\r') {
        cell.write(c);
      }
    }
    endRow();
    return rows;
  }

  static List<List<String>> _html(String s) {
    String plain(String x) => _unescape(x.replaceAll(RegExp(r'<[^>]*>'), ' '))
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    final cell = RegExp(r'<t[dh][^>]*>(.*?)(?=<t[dh][\s>]|</t[dh]>|</tr>|$)',
        caseSensitive: false, dotAll: true);
    return [
      for (final r in s.split(RegExp(r'<tr[^>]*>', caseSensitive: false)).skip(1))
        [for (final m in cell.allMatches(r)) plain(m[1]!)]
    ].where((r) => r.any((c) => c.isNotEmpty)).toList();
  }

  static String _unescape(String s) => s
      .replaceAllMapped(RegExp(r'&#(x?)([0-9a-fA-F]+);'),
          (m) => String.fromCharCode(int.parse(m[2]!, radix: m[1] == '' ? 10 : 16)))
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&apos;', "'")
      .replaceAll('&amp;', '&');

  static List<List<String>> _xlsx(Uint8List bytes) {
    final zip = ZipDecoder().decodeBytes(bytes);
    String? file(String name) {
      final f = zip.findFile(name);
      return f == null ? null : utf8.decode(f.readBytes()!, allowMalformed: true);
    }

    String texts(String x) => [
          for (final t in RegExp(r'<(?:\w+:)?t(?:\s[^>]*)?>(.*?)</(?:\w+:)?t>', dotAll: true)
              .allMatches(x))
            _unescape(t[1]!)
        ].join();
    final shared = [
      for (final m in RegExp(r'<(?:\w+:)?si>(.*?)</(?:\w+:)?si>', dotAll: true)
          .allMatches(file('xl/sharedStrings.xml') ?? ''))
        texts(m[1]!)
    ];
    final sheets = [
      for (final f in zip.files)
        if (RegExp(r'^xl/worksheets/sheet\d+\.xml$').hasMatch(f.name)) f.name
    ]..sort();
    final cell = RegExp(
        r'<(?:\w+:)?c\s([^>]*?)(?:/>|>(.*?)</(?:\w+:)?c>)', dotAll: true);
    // The sheet with the most rows is the one with the transactions.
    var best = <List<String>>[];
    for (final name in sheets) {
      final rows = <List<String>>[];
      for (final r in RegExp(r'<(?:\w+:)?row[^>]*>(.*?)</(?:\w+:)?row>', dotAll: true)
          .allMatches(file(name)!)) {
        final row = <String>[];
        for (final c in cell.allMatches(r[1]!)) {
          final ref = RegExp(r'\br="([A-Z]+)\d+"').firstMatch(c[1]!)?[1];
          final at = ref == null
              ? row.length
              : ref.codeUnits.fold(0, (n, u) => n * 26 + u - 64) - 1;
          while (row.length < at) {
            row.add('');
          }
          final type = RegExp(r'\bt="(\w+)"').firstMatch(c[1]!)?[1];
          final body = c[2] ?? '';
          final value = RegExp(r'<(?:\w+:)?v>(.*?)</(?:\w+:)?v>', dotAll: true).firstMatch(body)?[1];
          row.add((type == 's' && value != null
                  ? shared.elementAtOrNull(int.parse(value)) ?? ''
                  : type == 'inlineStr'
                      ? texts(body)
                      : _number(_unescape(value ?? '')))
              .trim());
        }
        if (row.any((c) => c.isNotEmpty)) rows.add(row);
      }
      if (rows.length > best.length) best = rows;
    }
    return best;
  }

  /// Excel stores 1234.1 as 1234.0999999999999.
  static String _number(String s) {
    final v = double.tryParse(s);
    if (v == null || !s.contains(RegExp(r'[.eE]')) || v.abs() > 1e14) return s;
    final t = v.toStringAsFixed(6);
    return t.replaceFirst(RegExp(r'\.?0+$'), '');
  }
}

class LockedFileException implements Exception {}

/// Excel files from before 2007 (.xls), which many banks still give out.
/// Reads text and numbers only.
class OldExcel {
  OldExcel(Uint8List file) : _b = ByteData.sublistView(file) {
    _read(_book(file));
  }
  final ByteData _b;
  final rows = <List<String>>[];

  int _u32(int at) => _b.getUint32(at, Endian.little);
  int _u16(int at) => _b.getUint16(at, Endian.little);

  /// Takes the workbook out of the small file system it is stored in.
  Uint8List _book(Uint8List file) {
    final size = 1 << _u16(30), mini = 1 << _u16(32);
    int at(int sector) => (sector + 1) * size;
    final fat = <int>[];
    final tables = [for (var i = 0; i < 109; i++) _u32(76 + 4 * i)];
    var more = _u32(68);
    while (more < 0xFFFFFFFC && tables.length < 100000) {
      for (var i = 0; i < size ~/ 4 - 1; i++) {
        tables.add(_u32(at(more) + 4 * i));
      }
      more = _u32(at(more) + size - 4);
    }
    for (final t in tables) {
      if (t >= 0xFFFFFFFC) continue;
      for (var i = 0; i < size ~/ 4; i++) {
        fat.add(_u32(at(t) + 4 * i));
      }
    }
    Uint8List chain(int start) {
      final out = BytesBuilder(copy: false);
      var steps = 0;
      for (var s = start; s < 0xFFFFFFFC && steps++ < fat.length; s = fat[s]) {
        final a = at(s);
        out.add(Uint8List.sublistView(file, a, (a + size).clamp(0, file.length)));
      }
      return out.takeBytes();
    }

    final dir = chain(_u32(48)), d = ByteData.sublistView(dir);
    (int, int)? entry(bool Function(String) test) {
      for (var i = 0; i + 128 <= dir.length; i += 128) {
        final n = d.getUint16(i + 64, Endian.little);
        final name = String.fromCharCodes(
            [for (var j = 0; j < n ~/ 2 - 1; j++) d.getUint16(i + 2 * j, Endian.little)]);
        if (test(name)) {
          return (d.getUint32(i + 116, Endian.little), d.getUint32(i + 120, Endian.little));
        }
      }
      return null;
    }

    if (entry((n) => n == 'EncryptedPackage') != null) throw LockedFileException();
    final book = entry((n) => n == 'Workbook' || n == 'Book');
    if (book == null) throw const FormatException('No workbook');
    if (book.$2 >= _u32(56)) return Uint8List.sublistView(chain(book.$1), 0, book.$2);
    final small = chain(entry((n) => n == 'Root Entry')!.$1);
    final miniFat = ByteData.sublistView(chain(_u32(60)));
    final out = BytesBuilder();
    for (var s = book.$1; s < 0xFFFFFFFC && out.length < book.$2;
        s = miniFat.getUint32(4 * s, Endian.little)) {
      out.add(Uint8List.sublistView(small, s * mini, (s + 1) * mini));
    }
    return Uint8List.sublistView(out.takeBytes(), 0, book.$2);
  }

  void _read(Uint8List book) {
    final b = ByteData.sublistView(book);
    int u16(int at) => b.getUint16(at, Endian.little);
    final shared = <String>[];
    var sheet = <int, Map<int, String>>{}, best = sheet;
    (int, int)? formula;
    void put(int at, String s) {
      if (s.trim().isNotEmpty) (sheet[u16(at)] ??= {})[u16(at + 2)] = s.trim();
    }

    String text(int at) {
      final n = u16(at), wide = b.getUint8(at + 2) & 1 == 1;
      return String.fromCharCodes([
        for (var i = 0; i < n; i++) wide ? u16(at + 3 + 2 * i) : b.getUint8(at + 3 + i)
      ]);
    }

    String number(double v) => SheetFiles._number('$v');
    double packed(int at) {
      final raw = b.getInt32(at, Endian.little);
      final v = raw & 2 != 0
          ? (raw >> 2).toDouble()
          : (ByteData(8)..setUint32(4, raw & 0xFFFFFFFC)).getFloat64(0);
      return raw & 1 != 0 ? v / 100 : v;
    }

    for (var p = 0; p + 4 <= book.length;) {
      final type = u16(p), len = u16(p + 2), at = p + 4;
      p = at + len;
      switch (type) {
        case 0x2F:
          throw LockedFileException();
        case 0x809:
          sheet = {};
        case 0x0A:
          if (sheet.length > best.length) best = sheet;
        case 0xFC:
          final parts = [Uint8List.sublistView(book, at, at + len)];
          while (p + 4 <= book.length && u16(p) == 0x3C) {
            parts.add(Uint8List.sublistView(book, p + 4, p + 4 + u16(p + 2)));
            p += 4 + u16(p + 2);
          }
          _strings(parts, shared);
        case 0xFD:
          put(at, shared.elementAtOrNull(b.getUint32(at + 6, Endian.little)) ?? '');
        case 0x204:
          put(at, text(at + 6));
        case 0x203:
          put(at, number(b.getFloat64(at + 6, Endian.little)));
        case 0x27E:
          put(at, number(packed(at + 6)));
        case 0xBD:
          final row = sheet[u16(at)] ??= {}, first = u16(at + 2);
          for (var i = 0; i < (len - 6) ~/ 6; i++) {
            row[first + i] = number(packed(at + 4 + 6 * i + 2));
          }
        case 0x06:
          if (u16(at + 12) == 0xFFFF) {
            formula = (u16(at), u16(at + 2));
          } else {
            put(at, number(b.getFloat64(at + 6, Endian.little)));
          }
        case 0x207:
          if (formula case (final r, final c)) (sheet[r] ??= {})[c] = text(at).trim();
          formula = null;
      }
    }
    for (final r in best.keys.toList()..sort()) {
      final cells = best[r]!;
      if (cells.isEmpty) continue;
      final last = cells.keys.reduce((a, b) => a > b ? a : b);
      rows.add([for (var i = 0; i <= last; i++) cells[i] ?? '']);
    }
  }

  /// The shared texts run across records, and each new record says again
  /// whether its letters take one byte or two.
  static void _strings(List<Uint8List> parts, List<String> out) {
    var part = 0, at = 0;
    int byte() {
      while (at >= parts[part].length) {
        part++;
        at = 0;
      }
      return parts[part][at++];
    }

    int u16() => byte() | byte() << 8;
    int u32() => u16() | u16() << 16;
    void skip(int n) {
      for (; n > 0; n--) {
        byte();
      }
    }

    u32();
    final count = u32();
    try {
      for (var i = 0; i < count; i++) {
        final n = u16();
        var flags = byte();
        final runs = flags & 8 != 0 ? u16() : 0;
        final extra = flags & 4 != 0 ? u32() : 0;
        final s = StringBuffer();
        for (var c = 0; c < n; c++) {
          if (at >= parts[part].length) flags = byte();
          s.writeCharCode(flags & 1 != 0 ? u16() : byte());
        }
        skip(4 * runs + extra);
        out.add(s.toString());
      }
    } on RangeError {
      return;
    }
  }
}
