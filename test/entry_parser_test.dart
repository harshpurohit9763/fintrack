// Reading entries out of chat messages.
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:fintrack/controllers/finance_store.dart';
import 'package:fintrack/core/utils/dates.dart';
import 'package:fintrack/data/database.dart';
import 'package:fintrack/data/repository.dart';
import 'package:fintrack/domain/entry_draft.dart';
import 'package:fintrack/domain/entry_words.dart';
import 'package:fintrack/domain/enums.dart';
import 'package:fintrack/services/entry_parser.dart';
import 'package:flutter_test/flutter_test.dart';

final now = dateOf(2026, 12, 27); // a Sunday

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late FinanceStore store;
  late EntryParser p;

  setUpAll(() async {
    db = AppDatabase(NativeDatabase.memory());
    final repo = Repository(db);
    store = FinanceStore(repo, clock: () => now)..onInit();
    if (!store.ready.value) await store.ready.stream.first;
    Future<void> loan(String name, int rupees, double rate, LoanCategory c) => repo.saveLoan(
        LoansCompanion.insert(
            name: name,
            lender: 'HDFC',
            category: c,
            method: InterestMethod.reducing,
            rest: InterestRest.monthly,
            principal: rupees * 100,
            rate: rate,
            startDate: dateOf(2025, 12, 5),
            firstEmi: dateOf(2026, 1, 5),
            tenure: 240,
            reminderDays: ''),
        paidThrough: 12);
    await loan('Gokul sapphire Home loan', 5200000, 8.3, LoanCategory.home);
    await loan('Renovation loan', 600000, 9.05, LoanCategory.topUp);
    await repo.saveCard(CardsCompanion.insert(
        name: 'Regalia',
        opening: 0,
        openedOn: dateOf(2026, 1, 1),
        statementDay: 5,
        dueDay: 20,
        reminderDays: ''));
    await repo.addCategory('Pets', 'pets');
    await repo.saveEntry(EntriesCompanion.insert(
        kind: EntryKind.expense,
        amount: 100,
        categoryId: store.categories.firstWhere((c) => c.name == 'Entertainment').id,
        date: now,
        note: 'Turf',
        mode: const Value(PaymentMode.cash)));
    await Future<void>.delayed(const Duration(milliseconds: 60));
    p = EntryParser(store);
  });
  tearDownAll(() async {
    store.onClose();
    await db.close();
  });

  String show(EntryDraft d) => [
        d.kind.name,
        d.amount / 100 == d.amount ~/ 100 ? d.amount ~/ 100 : d.amount / 100,
        d.isEntry ? '${store.category(d.categoryId!)!.name}/${d.note}' : d.loanId ?? d.cardId,
        '${d.date.day}/${d.date.month}',
        if (d.mode != null) d.mode!.name,
      ].join(' ');

  void reads(String text, List<String> want) =>
      test(text, () => expect(p.parse(text).map(show).toList(), want));

  const five = [
    'expense 50 Transport/Train ticket 27/12',
    'expense 20 Food/Swiggy 27/12',
    'expense 59 Transport/Rapido 27/12',
    'cardBill 325 1 27/12',
    'emi 45000 1 27/12',
  ];
  reads('₹50 train ticket, 20 rupees on Swiggy, 59 rupees on Rapido, ₹325 credit card, and 45,000 as home EMI',
      five);
  reads('50 rupees train ticket 20 rupees on Swiggy 59 rupees on Rapido 325 rupees credit card and 45000 as home EMI',
      five);
  reads('I spent 50 on train ticket yesterday, 20 on swiggy by upi, 1,250.50 groceries on 24 dec with credit card', [
    'expense 50 Transport/Train ticket 26/12',
    'expense 20 Food/Swiggy 26/12 upi',
    'expense 1250.5 Groceries/ 24/12 creditCard',
  ]);
  reads('On 25 Dec: 50 train, 20 swiggy\n26/12: 300 petrol cash', [
    'expense 50 Transport/Train 25/12',
    'expense 20 Food/Swiggy 25/12',
    'expense 300 Transport/Petrol 26/12 cash',
  ]);
  reads('train 50, swiggy 20, rapido 59, all by upi yesterday', [
    'expense 50 Transport/Train 26/12 upi',
    'expense 20 Food/Swiggy 26/12 upi',
    'expense 59 Transport/Rapido 26/12 upi',
  ]);
  reads('train 50 swiggy 20 rapido 59', [
    'expense 50 Transport/Train 27/12',
    'expense 20 Food/Swiggy 27/12',
    'expense 59 Transport/Rapido 27/12',
  ]);
  reads('salary 1.2 lakh, got refund of 500 from Amazon, 2 movie tickets 600', [
    'income 120000 Salary/ 27/12',
    'income 500 One-time income/Refund of from Amazon 27/12',
    'expense 600 Entertainment/2 movie tickets 27/12',
  ]);
  reads('bread and milk 60, 5k rent, 300 dog food for pets', [
    'expense 60 Groceries/Bread and milk 27/12',
    'expense 5000 House rent/Rent 27/12',
    'expense 300 Pets/Dog food for pets 27/12',
  ]);
  reads('turf 800', ['expense 800 Entertainment/Turf 27/12 cash']);
  reads('paid 4848 renovation emi on 5th, regalia bill 2000', [
    'emi 4848 2 5/12',
    'cardBill 2000 1 5/12',
  ]);
  reads('lunch 200 last friday using Regalia', ['expense 200 Food/Lunch 25/12 creditCard']);
  reads('hello there', []);

  test('questions are not entries', () {
    for (final q in [
      'what I want to know is how much pre payment per month I have to make a budget of 10000 monthly',
      'What if I prepay 1 lakh?',
      'Compare my last 3 months',
      'how much did I spend on 25 dec',
      'expecting 5000 reimbursement in january',
      'What will I still owe in December 2028?',
      'hi',
    ]) {
      expect(p.looksLikeEntries(q), isFalse, reason: q);
    }
    expect(p.looksLikeEntries('jio recharge 299'), isTrue);
  });

  test('agreeing', () {
    for (final s in ['correct, add it', 'Yes', 'ok add them all', 'all correct', "yes that's right, save it", 'add it', 'All the data is correct', 'everything is correct']) {
      expect(EntryWords.agreeing.hasMatch(s), isTrue, reason: s);
    }
    for (final s in ['', 'no', 'not correct', 'add 50 for tea', 'is it right?', 'yes but change the date']) {
      expect(EntryWords.agreeing.hasMatch(s) && s.isNotEmpty && !s.contains('?'), isFalse, reason: s);
    }
  });
}
