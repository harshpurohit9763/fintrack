import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../controllers/finance_store.dart';
import '../core/constants/app_strings.dart';
import '../core/theme/app_dimens.dart';
import '../core/theme/app_text.dart';
import '../core/utils/format.dart';
import '../domain/enums.dart';

abstract final class ReportService {
  /// Spreadsheets run cells that start with these, so they are neutralised.
  static String _cell(String s) {
    final safe = RegExp(r'^[=+\-@\t\r]').hasMatch(s) ? "'$s" : s;
    return '"${safe.replaceAll('"', '""')}"';
  }

  static Uint8List csv(FinanceStore store) {
    final b = StringBuffer('\uFEFF${AppStrings.csvHeader}\r\n');
    for (final m in store.months) {
      for (final i in store.ledger(m)) {
        b.write('${Fmt.iso(i.date)},${AppStrings.kind(i.kind)},${_cell(i.bucket)},'
            '${_cell(i.note)},${(i.amount / 100).toStringAsFixed(2)}\r\n');
      }
    }
    return utf8.encode(b.toString());
  }

  static Future<Uint8List> loanPdf(LoanView v, DateTime now) async {
    final font = pw.Font.ttf(await rootBundle.load(AppText.pdfRegular));
    final bold = pw.Font.ttf(await rootBundle.load(AppText.pdfBold));
    final doc = pw.Document(theme: pw.ThemeData.withFont(base: font, bold: bold));
    final s = v.schedule;
    const head = AppStrings.scheduleHeader;
    doc.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      maxPages: 60,
      build: (_) => [
        pw.Text(v.loan.name,
            style: pw.TextStyle(fontSize: AppDimens.tHeading, fontWeight: pw.FontWeight.bold)),
        pw.Text('${v.loan.lender} · ${AppStrings.loanCategory(v.loan.category)}'),
        pw.SizedBox(height: AppDimens.xs),
        pw.Text('${AppStrings.pendingAsOf(Fmt.day(now))}: ${Fmt.money(s.outstanding)}'),
        pw.Text('${AppStrings.roi}: ${Fmt.rate(s.currentRate)}'),
        pw.SizedBox(height: AppDimens.sm),
        pw.TableHelper.fromTextArray(
          headers: head,
          cellStyle: const pw.TextStyle(fontSize: 8),
          headerStyle: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold),
          cellAlignments: {for (var i = 2; i < 7; i++) i: pw.Alignment.centerRight},
          data: [
            for (final r in s.rows)
              [
                '${r.number}',
                Fmt.day(r.due),
                Fmt.rate(r.rate),
                Fmt.money(r.amount),
                Fmt.money(r.interest),
                Fmt.money(r.status == EmiStatus.overdue ? 0 : r.principal),
                Fmt.money(r.closing),
                AppStrings.status(r.status),
              ],
          ],
        ),
      ],
    ));
    return doc.save();
  }
}
