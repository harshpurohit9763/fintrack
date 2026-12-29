import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import '../core/utils/dates.dart';

/// One sheet. Cells may be text, whole numbers, dates, or [Money].
class ExcelSheet {
  const ExcelSheet(this.name, this.head, this.rows, {this.widths = const []});
  final String name;
  final List<String> head;
  final List<List<Object?>> rows;

  /// In letters. The rest use a usual width.
  final List<int> widths;
}

/// Money, written as a number so that it can be added up.
class Money {
  const Money(this.paise);
  final int paise;
}

/// Writes a plain .xlsx file: a bold first row that stays in view, dates and
/// money as real dates and numbers.
abstract final class ExcelWriter {
  static const _type = 'http://schemas.openxmlformats.org';
  static const _main = '$_type/spreadsheetml/2006/main';
  static const _head = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>';

  static Uint8List write(List<ExcelSheet> sheets) {
    final zip = Archive();
    void file(String name, String body) => zip.addFile(ArchiveFile.bytes(name, utf8.encode('$_head$body')));
    final names = _names(sheets);
    file('[Content_Types].xml',
        '<Types xmlns="$_type/package/2006/content-types">'
        '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
        '<Default Extension="xml" ContentType="application/xml"/>'
        '<Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>'
        '<Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>'
        '${[for (var i = 1; i <= sheets.length; i++) '<Override PartName="/xl/worksheets/sheet$i.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>'].join()}'
        '</Types>');
    const rel = '$_type/officeDocument/2006/relationships';
    file('_rels/.rels',
        '<Relationships xmlns="$_type/package/2006/relationships">'
        '<Relationship Id="rId1" Type="$rel/officeDocument" Target="xl/workbook.xml"/></Relationships>');
    file('xl/workbook.xml',
        '<workbook xmlns="$_main" xmlns:r="$rel"><sheets>'
        '${[for (final (i, n) in names.indexed) '<sheet name="${_x(n)}" sheetId="${i + 1}" r:id="rId${i + 1}"/>'].join()}'
        '</sheets></workbook>');
    file('xl/_rels/workbook.xml.rels',
        '<Relationships xmlns="$_type/package/2006/relationships">'
        '${[for (var i = 1; i <= sheets.length; i++) '<Relationship Id="rId$i" Type="$rel/worksheet" Target="worksheets/sheet$i.xml"/>'].join()}'
        '<Relationship Id="rId${sheets.length + 1}" Type="$rel/styles" Target="styles.xml"/></Relationships>');
    // Styles: 0 plain, 1 heading, 2 date, 3 money.
    file('xl/styles.xml',
        '<styleSheet xmlns="$_main">'
        '<numFmts count="2"><numFmt numFmtId="164" formatCode="dd\\ mmm\\ yyyy"/><numFmt numFmtId="165" formatCode="#,##0.00"/></numFmts>'
        '<fonts count="2"><font><sz val="11"/><name val="Calibri"/></font><font><b/><sz val="11"/><name val="Calibri"/></font></fonts>'
        '<fills count="2"><fill><patternFill patternType="none"/></fill><fill><patternFill patternType="gray125"/></fill></fills>'
        '<borders count="1"><border><left/><right/><top/><bottom/><diagonal/></border></borders>'
        '<cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs>'
        '<cellXfs count="4"><xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/>'
        '<xf numFmtId="0" fontId="1" fillId="0" borderId="0" xfId="0" applyFont="1"/>'
        '<xf numFmtId="164" fontId="0" fillId="0" borderId="0" xfId="0" applyNumberFormat="1"/>'
        '<xf numFmtId="165" fontId="0" fillId="0" borderId="0" xfId="0" applyNumberFormat="1"/></cellXfs>'
        '</styleSheet>');
    for (final (i, s) in sheets.indexed) {
      final b = StringBuffer('<worksheet xmlns="$_main"><sheetViews><sheetView workbookViewId="0">'
          '<pane ySplit="1" topLeftCell="A2" activePane="bottomLeft" state="frozen"/></sheetView></sheetViews><cols>');
      for (var c = 0; c < s.head.length; c++) {
        b.write('<col min="${c + 1}" max="${c + 1}" width="${s.widths.elementAtOrNull(c) ?? 16}" customWidth="1"/>');
      }
      b.write('</cols><sheetData>');
      for (final (r, row) in [s.head, ...s.rows].indexed) {
        b.write('<row r="${r + 1}">');
        for (final (c, v) in row.indexed) {
          b.write(_cell('${_column(c)}${r + 1}', v, head: r == 0));
        }
        b.write('</row>');
      }
      b.write('</sheetData></worksheet>');
      file('xl/worksheets/sheet${i + 1}.xml', b.toString());
    }
    return ZipEncoder().encodeBytes(zip);
  }

  static String _cell(String at, Object? v, {required bool head}) => switch (v) {
        null || '' => '',
        final DateTime d => '<c r="$at" s="2"><v>${daysBetween(DateTime.utc(1899, 12, 30), d)}</v></c>',
        final double n => '<c r="$at"><v>$n</v></c>',
        final Money m => '<c r="$at" s="3"><v>${(m.paise / 100).toStringAsFixed(2)}</v></c>',
        final int n => '<c r="$at"><v>$n</v></c>',
        _ => '<c r="$at" t="inlineStr"${head ? ' s="1"' : ''}><is><t xml:space="preserve">${_x('$v')}</t></is></c>',
      };

  static String _column(int c) =>
      (c >= 26 ? String.fromCharCode(64 + c ~/ 26) : '') + String.fromCharCode(65 + c % 26);

  static String _x(String s) => s
      .replaceAll(RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F]'), '')
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;');

  /// Excel allows 31 letters, no two alike, and not every sign.
  static List<String> _names(List<ExcelSheet> sheets) {
    final out = <String>[];
    for (final s in sheets) {
      var base = s.name.replaceAll(RegExp(r"[\\/?*\[\]:']"), ' ').trim();
      if (base.isEmpty) base = '${out.length + 1}';
      if (base.length > 27) base = base.substring(0, 27).trim();
      var n = base;
      for (var i = 2; out.any((o) => o.toLowerCase() == n.toLowerCase()); i++) {
        n = '$base $i';
      }
      out.add(n);
    }
    return out;
  }
}
