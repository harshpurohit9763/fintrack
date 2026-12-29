// Bank statements: reading every kind of file, and never adding a thing twice.
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:fintrack/controllers/finance_store.dart';
import 'package:fintrack/core/constants/app_strings.dart';
import 'package:fintrack/core/utils/dates.dart';
import 'package:fintrack/data/database.dart';
import 'package:fintrack/data/repository.dart';
import 'package:fintrack/domain/merchant.dart';
import 'package:fintrack/services/statement_matcher.dart';
import 'package:fintrack/domain/enums.dart';
import 'package:fintrack/domain/statement.dart';
import 'package:fintrack/services/statement_reader.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdfrx/pdfrx.dart' show Pdfrx;

Future<StatementFile> csv(String s, {bool card = false}) =>
    StatementReader.read(Uint8List.fromList(utf8.encode(s)), card: card);
List<(DateTime, int)> pairs(StatementFile f) => [for (final l in f.lines) (l.date, l.amount)];

const rows = [
  ['01/04/26', 'UPI-SWIGGY-swiggy@ybl-YESB0000001-612345678901-DINNER', '450.00', '', '49,550.00'],
  ['02/04/26', 'NEFT CR-ACME LTD-SALARY APR', '', '85,000.00', '1,34,550.00'],
  ['05/04/26', 'ACH D-HOME LOAN EMI-778899', '43,391.00', '', '91,159.00'],
  ['05/04/26', 'POS 4123XXXXXXXX1234 DMART MUMBAI', '2,310.50', '', '88,848.50'],
];
final expected = [
  (dateOf(2026, 4, 1), -45000),
  (dateOf(2026, 4, 2), 8500000),
  (dateOf(2026, 4, 5), -4339100),
  (dateOf(2026, 4, 5), -231050),
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  Pdfrx.cacheDirectoryPath = Directory.systemTemp.path;

  test('a CSV with withdrawals and deposits', () async {
    final f = await csv('Example Bank\nAccount,XX1234\n\n'
        'Date,Narration,Withdrawal Amt.,Deposit Amt.,Closing Balance\n'
        '${rows.map((r) => r.map((c) => '"$c"').join(',')).join('\n')}\n'
        '\nStatement summary\n"Opening","Debits","Credits"\n"50,000.00","46,151.50","85,000.00"\n');
    expect(pairs(f), expected);
    expect(f.checked, isTrue);
  });

  test('newest first, one amount column, and Dr or Cr beside it', () async {
    final f = await csv('Txn Date;Description;Amount;Dr/Cr;Balance\n'
        '${rows.reversed.map((r) => '${r[0]};${r[1]};${r[2]}${r[3]};${r[2].isEmpty ? 'CR' : 'DR'};${r[4]}').join('\n')}');
    expect(pairs(f), expected);
    expect(f.checked, isTrue);
  });

  test('a misread or missing row shows up against the balance', () async {
    final head = 'Date,Narration,Debit,Credit,Balance\n';
    String line(List<String> r) => r.map((c) => '"$c"').join(',');
    final wrong = [rows[0], rows[1], [...rows[2]]..[2] = '4,391.00', rows[3]];
    final a = await csv(head + wrong.map(line).join('\n'));
    expect([for (final l in a.lines) l.sure], [true, true, false, true]);
    final b = await csv(head + [rows[0], rows[1], rows[3]].map(line).join('\n'));
    expect(b.unsure, 1);
  });

  test('a wrong direction is put right by the balance', () async {
    final f = await csv('Date,Details,Amount,Balance\n'
        '01/04/2026,Opening balance,0.00,50000.00\n'
        '01/04/2026,Swiggy,450.00,49550.00\n02/04/2026,Salary,85000.00,134550.00\n');
    expect(pairs(f), expected.take(2));
    expect(f.checked, isTrue);
  });

  test('month before day, and European amounts', () async {
    final us = await csv('Date,Description,Amount,Balance\n'
        '04/01/2026,Shop,-4.50,95.50\n04/15/2026,Pay,100.00,195.50\n');
    expect(pairs(us), [(dateOf(2026, 4, 1), -450), (dateOf(2026, 4, 15), 10000)]);
    final eu = await csv('Date;Description;Amount;Balance\n'
        '01.04.2026;Laden;-1.234,50;8.765,50\n15.04.2026;Lohn;2.000,00;10.765,50\n');
    expect(pairs(eu), [(dateOf(2026, 4, 1), -123450), (dateOf(2026, 4, 15), 200000)]);
    expect(eu.checked, isTrue);
  });

  test('a card statement counts plain amounts as spending', () async {
    final f = await csv('Date,Transaction Details,Amount (INR)\n'
        '03 Apr 2026,AMAZON PAY,"1,299.00"\n10 Apr 2026,PAYMENT RECEIVED,"5,000.00 CR"\n', card: true);
    expect(pairs(f), [(dateOf(2026, 4, 3), -129900), (dateOf(2026, 4, 10), 500000)]);
    expect(f.hasBalance, isFalse);
  });

  test('a web page saved as .xls', () async {
    final f = await csv('<html><table><tr><th>Txn Date</th><th>Description</th><th>Debit</th>'
        '<th>Credit</th><th>Balance</th></tr>'
        '${rows.map((r) => '<tr>${r.map((c) => '<td align=right>${c.isEmpty ? '&nbsp;' : c}</td>').join()}</tr>').join()}'
        '</table></html>');
    expect(pairs(f), expected);
    expect(f.checked, isTrue);
  });

  test('an old Excel file', () async {
    final f = await StatementReader.read(File('test/fixtures/statement_old.xls').readAsBytesSync());
    expect(f.lines.length, 200);
    expect(f.checked, isTrue);
    expect(f.lines[1].text, startsWith('UPI-SHOP 1-shop1@okbank-PAYMENT ₹ with'));
    expect(f.lines[1].amount, -10125);
  });

  Future<Uint8List> pdf({bool two = false, bool wrap = false}) {
    final doc = pw.Document();
    final many = [
      for (var i = 0; i < 40; i++)
        ['${i % 28 + 1}'.padLeft(2, '0'), i ~/ 28 + 4, i.isEven ? 100.5 + i : 0, i.isOdd ? 900.25 + i : 0]
    ];
    var bal = 50000.0;
    final style = const pw.TextStyle(fontSize: 8);
    pw.Widget cell(String s, double w, {bool right = false}) => pw.SizedBox(
        width: w,
        child: pw.Text(s, style: style, textAlign: right ? pw.TextAlign.right : pw.TextAlign.left));
    String n(num v) => v == 0 ? '' : v.toStringAsFixed(2).replaceFirstMapped(RegExp(r'^(\d+)(\d{3}\.)'), (m) => '${m[1]},${m[2]}');
    doc.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      footer: (_) => pw.Text('This is a computer generated statement', style: style),
      build: (_) => [
        pw.Text('Example Bank, statement from 01/04/2026 to 31/05/2026', style: style),
        pw.SizedBox(height: 12),
        pw.Row(children: [
          cell('Date', 60),
          cell('Narration', 200),
          cell(two ? 'Withdrawal' : 'Withdrawal Amt.', 80, right: true),
          cell(two ? 'Deposit' : 'Deposit Amt.', 80, right: true),
          cell(two ? 'Closing' : 'Closing Balance', 80, right: true),
        ]),
        if (two)
          pw.Row(children: [
            cell('', 260),
            cell('Amt.', 80, right: true),
            cell('Amt.', 80, right: true),
            cell('Balance', 80, right: true),
          ]),
        for (final (i, r) in many.indexed)
          pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            cell('${r[0]}/0${r[1]}/2026', 60),
            cell('UPI/DR/61234567$i/SHOP $i/${wrap ? 'YESB/shop$i@ybl/a long remark that wraps on to another line' : 'YESB'}', 200),
            cell(n(r[2] as num), 80, right: true),
            cell(n(r[3] as num), 80, right: true),
            cell(n(bal += (r[3] as num) - (r[2] as num)), 80, right: true),
          ]),
      ],
    ));
    return doc.save();
  }

  for (final (two, wrap) in [(false, false), (true, false), (true, true)]) {
    test('a PDF over two pages, two-line heading $two, wrapped text $wrap', () async {
      final f = await StatementReader.read(await pdf(two: two, wrap: wrap));
      expect(f.lines.length, 40);
      expect(f.checked, isTrue);
      expect(f.lines.first.amount, -10050);
      expect(f.lines[1].amount, 90125);
      expect(f.lines[1].text, contains('SHOP 1'));
      if (wrap) expect(f.lines[1].text, contains('another line'));
    });
  }

  test('the same line has the same print in a CSV and in a PDF', () {
    final a = StatementLine(dateOf(2026, 4, 1), -45000, 'UPI-SWIGGY', balance: 4955000);
    final b = StatementLine(dateOf(2026, 4, 1), -45000, 'UPI SWIG GY', balance: 4955000);
    expect(a.print(''), b.print(''));
  });

  test('a file without a table says so', () async {
    await expectLater(csv('hello,there,you\n1,2,3'),
        throwsA(isA<StatementException>().having((e) => e.problem, 'problem', StatementProblem.noTable)));
  });

  test('names are found in what banks write', () {
    expect(Merchant.name('UPI/DR/612345678901/SWIGGY/YESB/swiggy@ybl/Payment'), 'Swiggy');
    expect(Merchant.name('UPI-SWIGGY-swiggy@ybl-YESB0000001-612345678901-DINNER'), 'Swiggy');
    expect(Merchant.name('POS 4123XXXXXXXX1234 DMART MUMBAI'), 'Dmart Mumbai');
    expect(Merchant.name('NEFT CR-HDFC0000001-ACME LTD-SALARY'), 'Acme Ltd');
    expect(Merchant.name('612345678901'), '612345678901');
  });

  group('against what is in the app', () {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final now = dateOf(2026, 4, 20);
    late AppDatabase db;
    late Repository repo;
    late FinanceStore store;
    Future<void> settle() => Future.delayed(const Duration(milliseconds: 80));
    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      repo = Repository(db);
      store = FinanceStore(repo, clock: () => now)..onInit();
      await settle();
    });
    tearDown(() async {
      store.onClose();
      await db.close();
    });
    int cat(String icon, [EntryKind k = EntryKind.expense]) =>
        store.categories.firstWhere((c) => c.icon == icon && c.kind == k).id;
    EntriesCompanion entry(int rupees, DateTime d,
            {EntryKind kind = EntryKind.expense, String icon = 'food', String note = ''}) =>
        EntriesCompanion.insert(
            kind: kind, amount: rupees * 100, categoryId: cat(icon, kind), date: d, note: note);
    var balance = 10000000;
    StatementLine line(int day, int rupees, String text) =>
        StatementLine(dateOf(2026, 4, day), rupees * 100, text, balance: balance += rupees * 100);
    List<StatementItem> match(List<StatementLine> l, {int? card}) =>
        StatementMatcher(store, cardId: card).match(l);
    Future<void> save(List<StatementItem> items) async {
      await repo.saveStatement('April', now, [
        for (final i in items)
          if (!i.seen || i.writes)
            (
              StatementRowsCompanion.insert(
                  statementId: 0,
                  print: i.print,
                  date: i.line.date,
                  amount: i.line.amount,
                  narration: i.line.text,
                  state: i.plan == RowPlan.counted
                      ? StatementRowState.counted
                      : i.plan == RowPlan.leave
                          ? StatementRowState.left
                          : StatementRowState.added),
              switch (i.plan) {
                RowPlan.add => AddRow(EntriesCompanion.insert(
                    kind: i.into ? EntryKind.income : EntryKind.expense,
                    amount: i.amount,
                    categoryId: i.category!.id,
                    date: i.line.date,
                    note: i.name)),
                RowPlan.bill => BillRow(
                    i.bill!, FinanceStore.nextAfter(i.bill!, i.bill!.nextDate), i.amount, i.line.date),
                RowPlan.expected => ExpectedRow(i.income!, i.amount, i.line.date),
                RowPlan.card => CardRow(i.cardId!, i.amount, i.line.date),
                _ => const LeaveRow(),
              }
            )
      ]);
      await settle();
    }

    test('the same statement twice, and one that overlaps it, add nothing twice', () async {
      final a = [line(1, -450, 'UPI-SWIGGY-a@b'), line(2, 85000, 'SALARY'), line(3, -200, 'UPI-UBER-u@b')];
      await save(match(a));
      expect(store.entries.length, 3);
      expect(match(a).every((i) => i.seen && i.plan == RowPlan.counted), isTrue);
      final b = [a[1], a[2], line(5, -90, 'UPI-CHAI-c@b')];
      final next = match(b);
      expect([for (final i in next) i.writes], [false, false, true]);
      await save(next);
      expect(store.entries.length, 4);
    });

    test('two equal payments on one day are both kept', () async {
      final a = [line(1, -20, 'UPI-CHAI-c@b'), line(1, -20, 'UPI-CHAI-c@b')];
      await save(match(a));
      expect(store.entries.length, 2);
      final card = [for (var i = 0; i < 2; i++) StatementLine(dateOf(2026, 4, 9), -5000, 'CHAI')];
      final m = match(card);
      expect(m[0].print, isNot(m[1].print));
      expect(m.every((i) => i.writes), isTrue);
    });

    test('a typed entry stands for one line only, near its date', () async {
      await repo.saveEntry(entry(450, dateOf(2026, 4, 3), note: 'Dinner'));
      await settle();
      final m = match([line(1, -450, 'UPI-SWIGGY-a@b'), line(3, -450, 'UPI-SWIGGY-a@b'), line(15, -450, 'UPI-SWIGGY-a@b')]);
      expect([for (final i in m) i.plan], [RowPlan.add, RowPlan.counted, RowPlan.add]);
      expect(m[1].reason, contains('Dinner'));
    });

    test('an EMI, a prepayment and a card payment are not spending again', () async {
      final loan = await repo.saveLoan(LoansCompanion.insert(
          name: 'Home',
          lender: 'Bank',
          category: LoanCategory.home,
          method: InterestMethod.reducing,
          rest: InterestRest.monthly,
          principal: 500000000,
          rate: 8.5,
          startDate: dateOf(2026, 3, 5),
          firstEmi: dateOf(2026, 4, 5),
          tenure: 240,
          reminderDays: ''));
      await settle();
      final emi = store.loan(loan)!.schedule.rows.first.emi ~/ 100;
      final m = match([line(6, -emi, 'ACH D-HOME LOAN')]);
      expect(m.single.plan, RowPlan.counted);
      expect(m.single.reason, contains('EMI 1'));
    });

    test('a bill is marked as paid, and taking the statement back opens it again', () async {
      await repo.addRecurring(RecurringsCompanion.insert(
          kind: EntryKind.expense,
          amount: 99900,
          categoryId: cat('bills'),
          note: 'Wifi',
          day: 10,
          nextDate: dateOf(2026, 4, 10)));
      await settle();
      final m = match([line(11, -999, 'BILLPAY WIFI'), line(12, -60, 'UPI-CHAI-c@b')]);
      expect(m.first.plan, RowPlan.bill);
      await save(m);
      expect(store.entries.length, 2);
      expect(store.recurrings.single.nextDate, dateOf(2026, 5, 10));
      await repo.saveEntry(entry(5, dateOf(2026, 4, 12)));
      await repo.undoStatement(store.statements.single.id);
      await settle();
      expect(store.entries.single.amount, 500, reason: 'typed entries stay');
      expect(store.recurrings.single.nextDate, dateOf(2026, 4, 10));
      expect(store.statementRows, isEmpty);
    });

    test('cash of the same amount never pays a bill or stands for a payment', () async {
      await repo.addRecurring(RecurringsCompanion.insert(
          kind: EntryKind.expense,
          amount: 500000,
          categoryId: cat('bills'),
          note: 'Cook',
          day: 3,
          nextDate: dateOf(2026, 4, 3)));
      await repo.saveEntry(entry(700, dateOf(2026, 4, 2), note: 'Shoes'));
      await settle();
      final m = match([
        line(1, -5000, 'ATM WDL MAIN ROAD'),
        line(2, -700, 'ATM WDL MAIN ROAD'),
        line(3, -5000, 'UPI-COOK-c@b'),
        line(3, -700, 'UPI-SHOES-s@b'),
      ]);
      expect([for (final i in m) i.plan],
          [RowPlan.leave, RowPlan.leave, RowPlan.bill, RowPlan.counted]);
      expect(m.first.reason, AppStrings.rowCash);
    });

    test('expected income is settled and comes back', () async {
      await repo.saveExpected(ExpectedIncomesCompanion.insert(
          amount: 5000000, date: dateOf(2026, 4, 15), categoryId: cat('oneTime', EntryKind.income), note: 'Bonus'));
      await settle();
      final m = match([line(17, 50000, 'NEFT CR-ACME')]);
      expect(m.single.plan, RowPlan.expected);
      await save(m);
      expect(store.expected, isEmpty);
      await repo.undoStatement(store.statements.single.id);
      await settle();
      expect(store.expected.single.note, 'Bonus');
      expect(store.entries, isEmpty);
    });

    test('lines that do not add up, cash and own transfers wait for the user', () async {
      await save(match([line(4, -7000, 'IMPS TO OWN ACCOUNT')]));
      final m = match([
        StatementLine(dateOf(2026, 4, 1), -100, 'X', balance: 5, sure: false),
        line(2, -2000, 'ATM WDL MUMBAI'),
        line(4, 7000, 'IMPS FROM OWN'),
      ]);
      expect(m.every((i) => i.plan == RowPlan.leave), isTrue);
    });

    test('a category chosen before is used for the same name', () async {
      final a = match([line(1, -300, 'UPI/DR/612345678901/ZORBO/YESB/z@ybl')]);
      a.single.category = store.category(cat('health'));
      await save(a);
      expect(match([line(8, -410, 'UPI/DR/712345678902/ZORBO/YESB/z@ybl')]).single.category!.icon, 'health');
    });
  });
}
