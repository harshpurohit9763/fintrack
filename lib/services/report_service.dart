import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../controllers/finance_store.dart';
import '../core/constants/app_strings.dart';
import '../core/lang.dart';
import '../core/theme/app_dimens.dart';
import '../core/theme/app_text.dart';
import '../core/utils/format.dart';
import '../domain/enums.dart';
import 'excel_writer.dart';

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

  /// Everything in one workbook: entries, months, loans and each EMI plan.
  static Uint8List excel(FinanceStore store) => ExcelWriter.write([
        ExcelSheet(AppStrings.entries, AppStrings.xlEntries, [
          for (final m in store.months)
            for (final i in store.ledger(m))
              [i.date, AppStrings.kind(i.kind), i.bucket, i.note, Money(i.amount)],
        ], widths: const [13, 11, 20, 36, 14]),
        ExcelSheet(AppStrings.xlMonths, AppStrings.xlMonthHead, [
          for (final m in store.months)
            if (store.summary(m) case final s when s.income > 0 || s.out > 0)
              [Fmt.monthYear(m), Money(s.income), Money(s.spend), Money(s.emi), Money(s.saved)],
        ]),
        if (store.loans.isNotEmpty)
          ExcelSheet(AppStrings.loans, AppStrings.xlLoanHead, [
            for (final l in store.loans)
              [
                l.loan.name,
                l.loan.lender,
                AppStrings.loanCategory(l.loan.category),
                Money(l.loan.principal),
                Money(l.schedule.outstanding),
                l.schedule.currentRate,
                l.schedule.next?.due,
                l.schedule.payoff,
              ],
          ], widths: const [24, 20]),
        for (final l in store.loans)
          ExcelSheet(l.loan.name, AppStrings.scheduleHeader, [
            for (final r in l.schedule.rows)
              [
                r.number,
                r.due,
                r.rate,
                Money(r.amount),
                Money(r.interest),
                Money(r.status == EmiStatus.overdue ? 0 : r.principal),
                Money(r.closing),
                AppStrings.status(r.status),
              ],
          ], widths: const [6]),
        if (store.assets.isNotEmpty)
          ExcelSheet(AppStrings.assets, AppStrings.xlAssetHead, [
            for (final a in store.assets) [a.name, AppStrings.assetType(a.type), Money(a.value)],
          ], widths: const [28]),
      ]);

  static Future<pw.Document> _document() async {
    final font = pw.Font.ttf(await rootBundle.load(AppText.pdfRegular));
    final bold = pw.Font.ttf(await rootBundle.load(AppText.pdfBold));
    return pw.Document(theme: pw.ThemeData.withFont(base: font, bold: bold));
  }

  /// In English where the script cannot be drawn. The pages are laid out inside
  /// addPage, so the words have to change around it.
  static void _add(pw.Document doc, pw.Page Function() page) {
    void add() => doc.addPage(page());
    Lang.prints ? add() : Lang.inEnglish(add);
  }

  static Future<Uint8List> yearPdf(YearSummary y, {required bool letOut}) async {
    final tax = y.homeLoanTax(letOut: letOut);
    final doc = await _document();
    pw.Widget table(List<String> head, List<List<String>> rows) => pw.TableHelper.fromTextArray(
          headers: head,
          data: rows,
          headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          cellAlignments: {
            for (var i = 1; i < head.length; i++) i: pw.Alignment.centerRight
          },
        );
    pw.Widget heading(String s) => pw.Padding(
        padding: const pw.EdgeInsets.only(top: AppDimens.lg, bottom: AppDimens.xs),
        child: pw.Text(s,
            style: pw.TextStyle(fontSize: AppDimens.tBody, fontWeight: pw.FontWeight.bold)));
    _add(doc, () => pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      build: (_) => [
        pw.Text('${AppStrings.yearSummary}, ${AppStrings.yearName(y.year)}',
            style: pw.TextStyle(fontSize: AppDimens.tHeading, fontWeight: pw.FontWeight.bold)),
        pw.Text(AppStrings.yearSpan(y.year)),
        heading(AppStrings.loansPaid),
        if (y.loans.isEmpty)
          pw.Text(AppStrings.noneInYear)
        else
          table([
            AppStrings.loansPaid,
            AppStrings.interestPaidYear,
            AppStrings.principalPaidYear
          ], [
            for (final l in y.loans)
              [
                '${l.loan.loan.name}, ${l.loan.loan.lender}',
                Fmt.exact(l.interest),
                Fmt.exact(l.principal)
              ],
            [AppStrings.total, Fmt.exact(y.interest), Fmt.exact(y.principal)],
          ]),
        if (!tax.isEmpty && Fmt.isRupee) ...[
          heading('${AppStrings.taxTitle} (${letOut ? AppStrings.rentedOut : AppStrings.livedIn})'),
          table(['', AppStrings.taxOfPaid, AppStrings.taxCounts], [
            [AppStrings.interestWord, Fmt.exact(tax.interest), Fmt.exact(tax.interestCounted)],
            [AppStrings.principalWord, Fmt.exact(tax.principal), Fmt.exact(tax.principalCounted)],
          ]),
          for (final n in AppStrings.taxNotes(y.year, letOut, tax.topUpInterest > 0))
            pw.Text(n, style: const pw.TextStyle(fontSize: 9)),
        ],
        heading(AppStrings.rentReceived),
        if (y.rent.isEmpty)
          pw.Text(AppStrings.noneInYear)
        else
          table([AppStrings.rentReceived, AppStrings.amount], [
            for (final r in y.rent.entries) [r.key, Fmt.exact(r.value)],
            [AppStrings.total, Fmt.exact(y.rentTotal)],
          ]),
        heading(AppStrings.money),
        table([AppStrings.money, AppStrings.amount], [
          [AppStrings.income, Fmt.exact(y.income)],
          [AppStrings.spentOutside, Fmt.exact(y.spend)],
        ]),
        pw.SizedBox(height: AppDimens.lg),
        pw.Text(AppStrings.yearNote, style: const pw.TextStyle(fontSize: 9)),
      ],
    ));
    return doc.save();
  }

  static Future<Uint8List> loanPdf(LoanView v, DateTime now) async {
    final doc = await _document();
    final s = v.schedule;
    _add(doc, () => pw.MultiPage(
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
          headers: AppStrings.scheduleHeader,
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
