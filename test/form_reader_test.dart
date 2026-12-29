// Loans, assets, bills and more read out of chat messages, and answers with
// their repeats taken out.
import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:fintrack/controllers/finance_store.dart';
import 'package:fintrack/core/constants/app_strings.dart';
import 'package:fintrack/core/utils/dates.dart';
import 'package:fintrack/data/database.dart';
import 'package:fintrack/data/repository.dart';
import 'package:fintrack/domain/enums.dart';
import 'package:fintrack/domain/form_draft.dart';
import 'package:fintrack/domain/tidy_reply.dart';
import 'package:fintrack/services/entry_parser.dart';
import 'package:fintrack/services/form_reader.dart';
import 'package:flutter_test/flutter_test.dart';

final now = dateOf(2026, 12, 29);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late FinanceStore store;
  late FormReader reader;

  setUpAll(() async {
    db = AppDatabase(NativeDatabase.memory());
    final repo = Repository(db);
    store = FinanceStore(repo, clock: () => now)..onInit();
    if (!store.ready.value) await store.ready.stream.first;
    for (final (n, c) in [('Home loan', LoanCategory.home), ('Car loan', LoanCategory.car)]) {
      await repo.saveLoan(LoansCompanion.insert(
          name: n,
          lender: 'HDFC',
          category: c,
          method: InterestMethod.reducing,
          rest: InterestRest.monthly,
          principal: 50000000,
          rate: 9,
          startDate: dateOf(2026, 12, 5),
          firstEmi: dateOf(2027, 1, 5),
          tenure: 60,
          reminderDays: ''));
    }
    await Future<void>.delayed(const Duration(milliseconds: 60));
    reader = FormReader(EntryParser(store));
  });
  tearDownAll(() async {
    store.onClose();
    await db.close();
  });

  String day(int n) => dateOf(1970, 1, 1 + n).toIso8601String().substring(0, 10);
  Map<String, dynamic> show(FormDraft d) {
    final m = d.toJson()..remove('state');
    for (final k in ['date', 'next']) {
      if (m[k] != null) m[k] = day(m[k] as int);
    }
    for (final k in ['amount', 'emi']) {
      if (m[k] != null) m[k] = (m[k] as int) ~/ 100;
    }
    if (m['ref'] != null) {
      m['ref'] = d.kind == FormKind.prepay || d.kind == FormKind.rate
          ? store.loan(m['ref'] as int)!.loan.name
          : store.category(m['ref'] as int)!.name;
    }
    return m;
  }

  void reads(String text, Map<String, dynamic> want) => test(text, () {
        final r = reader.read(text);
        expect(r.forms.map(show).toList(), [want]);
        expect(r.rest, '');
        final again = FormDraft.fromJson(jsonDecode(jsonEncode(r.forms.single.toJson())) as Map);
        expect(again.toJson(), r.forms.single.toJson());
      });

  group('loans', () {
    const whole = {
      'kind': 'loan',
      'sub': 'home',
      'party': 'HDFC Bank',
      'amount': 5000000,
      'rate': 8.3,
      'months': 240,
      'date': '2026-11-05',
      'next': '2026-12-05',
    };
    reads('Add home loan of 50 lakh from HDFC at 8.3% for 20 years started 5 Nov 2026 first EMI 5 Dec 2026', whole);
    reads('add home loan\namount 50,00,000\nbank hdfc\nrate 8.3%\ntenure 240 months\nstart date 5/11/2026\nfirst emi 5 dec',
        whole);
    reads('I have taken a car loan of 5 lakh at 9% for 5 years, emi 10379',
        {'kind': 'loan', 'sub': 'car', 'amount': 500000, 'rate': 9.0, 'months': 60, 'emi': 10379});
    reads('can you add a loan?', {'kind': 'loan'});
    reads('I want to add a personal loan', {'kind': 'loan', 'sub': 'personal'});
    reads('gold loan 2 lakh 12% 1 year muthoot',
        {'kind': 'loan', 'sub': 'gold', 'party': 'Muthoot Finance', 'amount': 200000, 'rate': 12.0, 'months': 12});
    reads('add education loan 300000 9.5 % flat interest 3 years 6 months', {
      'kind': 'loan',
      'sub': 'education',
      'amount': 300000,
      'rate': 9.5,
      'months': 42,
      'flat': true
    });
  });

  group('others', () {
    reads('My flat is worth 80 lakh growing 6%',
        {'kind': 'asset', 'sub': 'property', 'name': 'Flat', 'amount': 8000000, 'rate': 6.0});
    reads('add asset gold 2 lakh', {'kind': 'asset', 'sub': 'gold', 'name': 'Gold', 'amount': 200000});
    reads('add fixed deposit of 1,00,000 at 7%',
        {'kind': 'asset', 'sub': 'fixedDeposit', 'name': 'Fixed deposit', 'amount': 100000, 'rate': 7.0});
    reads('lent 5000 to Rahul yesterday, return by 15 Jan', {
      'kind': 'iou',
      'sub': 'lent',
      'party': 'Rahul',
      'amount': 5000,
      'date': '2026-12-28',
      'next': '2027-01-15'
    });
    reads('Amit borrowed 700 from me', {'kind': 'iou', 'sub': 'lent', 'party': 'Amit', 'amount': 700});
    reads('I borrowed 2000 from Priya Shah',
        {'kind': 'iou', 'sub': 'borrowed', 'party': 'Priya Shah', 'amount': 2000});
    reads('add wifi bill 999 every 3 months next due 10 Jan', {
      'kind': 'bill',
      'name': 'Wifi bill',
      'amount': 999,
      'next': '2027-01-10',
      'every': 3,
      'ref': 'Bills'
    });
    reads('My salary is 80000 per month', {
      'kind': 'entry',
      'sub': 'income',
      'amount': 80000,
      'every': 1,
      'ref': 'Salary'
    });
    reads('salary 90000 will come on 5 Jan', {
      'kind': 'entry',
      'sub': 'income',
      'amount': 90000,
      'date': '2027-01-05',
      'ref': 'Salary',
      'later': true
    });
    reads('add income', {'kind': 'entry', 'sub': 'income'});
    reads('add an expense', {'kind': 'entry', 'sub': 'expense'});
    reads('add HDFC Regalia credit card, statement day 5, due day 20, owe 12000', {
      'kind': 'card',
      'name': 'HDFC Regalia',
      'amount': 12000,
      'day': 5,
      'dueDay': 20
    });
    reads('I prepaid 50000 on home loan yesterday',
        {'kind': 'prepay', 'amount': 50000, 'date': '2026-12-28', 'ref': 'Home loan'});
    reads('set up a prepayment of 10000 every month on car loan',
        {'kind': 'prepay', 'amount': 10000, 'every': 1, 'ref': 'Car loan'});
    reads('home loan ROI changed to 8.5% from today',
        {'kind': 'rate', 'rate': 8.5, 'date': '2026-12-29', 'ref': 'Home loan'});
  });

  test('spending and questions open no form', () {
    for (final q in [
      ...AppStrings.prompts,
      AppStrings.askExtra('₹5,000'),
      AppStrings.askOnce('₹1,00,000'),
      '50 train, 45000 rent, 99 snacks by cash',
      'paid 42760 home loan emi',
      'add home loan emi 42760',
      'add 500 petrol by credit card',
      'add 200 car wash',
      'add flat rent 20000',
      'add property tax 5000',
      'prepaid recharge 299',
      'What if I take a car loan of 5 lakh at 9% for 5 years?',
      'I am planning to take a car loan of 5 lakh at 9% for 5 years',
      'If I take a loan of 5 lakh at 9% what is the emi',
      'I can pay 10000 extra every month on home loan. Which is best',
      'How much do I owe on my car loan?',
      'when will my home loan end',
      'received 500 refund',
      'bought gold 5000',
    ]) {
      expect(reader.read(q).forms, isEmpty, reason: q);
    }
  });

  test('a list can hold both', () {
    final r = reader.read('50 train\nadd car loan 5 lakh 9% 5 years\nlent 500 to Rahul and 20 tea');
    expect(r.forms.map((f) => f.kind), [FormKind.loan, FormKind.iou]);
    expect(r.rest, '50 train\n20 tea');
  });

  test('rules are asked for in many ways', () {
    for (final q in [
      'Suggest income rules for my salary',
      'generate a rule based on my loans and salary',
      'how should I split my salary?',
      'make rules for 80000 income'
    ]) {
      expect(reader.wantsRules(q), isTrue, reason: q);
    }
    expect(reader.wantsRules('how are my rules doing'), isFalse);
  });

  group('tidy', () {
    test('repeats and filler go, figures stay', () {
      final t = tidyReply('''
The home loan ends in **October 2046**.

### Home Loan Details
- **Loan Name:** Home loan
- **Loan End Date:** October 2046. This is the projected date when all payments will be complete.
- **Interest:** ₹51,86,423.

### Loan Overview
- **End:** This is the projected date when all payments will be complete.

### What to do next
1. **Review your payment plan:** Confirm the extra payments.
2. **Track progress:** Keep monitoring.
''');
      expect(t, '''
The home loan ends in **October 2046**.

### Home Loan Details
- **Loan End Date:** October 2046. This is the projected date when all payments will be complete.
- **Interest:** ₹51,86,423.''');
    });

    test('loan names over their figures stay, general advice goes', () {
      const t = 'You owe **₹55,000**.\n\n* **Home loan:**\n  * Pending is ₹50,000.\n* **Car loan**\n  * Pending is ₹5,000.';
      expect(tidyReply('$t\n\n**Tip:** Spend less to save more.'), t.replaceAll('\n* **Car', '\n\n* **Car'));
      expect(tidyReply('Pay the car loan to save ₹900.\n**Tip:** Paying it saves ₹900.'), 'Pay the car loan to save ₹900.');
      expect(tidyReply('Fine.\n**Tip:** Paying ₹500 more saves ₹900.'), contains('₹900'));
    });

    test('what an earlier answer said is not said again, but the direct answer is', () {
      const first = 'It ends in October 2046.\n- Paying ₹10,000 extra ends it in November 2039.';
      expect(tidyReply('It ends in October 2046.\n- Paying ₹10,000 extra ends it in November 2039.\n- The ROI is 8.3% today.',
          earlier: [first]), 'It ends in October 2046.\n- The ROI is 8.3% today.');
      expect(tidyReply(first, earlier: [first]), 'It ends in October 2046.');
      expect(
          tidyReply('Interest left is ₹31,40,911.\n- Your balance now is **₹49,81,823**.\n- It falls to ₹45,00,000 from ₹49,81,823.',
              earlier: ['- **Balance:** ₹49,81,823 is pending.']),
          'Interest left is ₹31,40,911.\n- It falls to ₹45,00,000 from ₹49,81,823.');
    });
  });
}
