// Runs the real Gemma model on this computer with the app's own prompt and
// tools. Skipped unless ai_model/ holds the model and FINTRACK_AI=1 is set.
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:fintrack/controllers/finance_store.dart';
import 'package:fintrack/core/constants/app_constants.dart';
import 'package:fintrack/core/utils/dates.dart';
import 'package:fintrack/data/database.dart';
import 'package:fintrack/data/repository.dart';
import 'package:fintrack/domain/enums.dart';
import 'package:fintrack/domain/income_split.dart';
import 'package:fintrack/services/finance_tools.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:litertlm_dart/litertlm_dart.dart' as lm;

void main() {
  final model = File('ai_model/${AppConstants.modelFile}');
  final on = Platform.environment['FINTRACK_AI'] == '1' && model.existsSync();

  test('answers from the tools', () async {
    final now = dateOf(2026, 12, 27);
    final repo = Repository(AppDatabase(NativeDatabase.memory()));
    final store = FinanceStore(repo, clock: () => now)..onInit();
    if (!store.ready.value) await store.ready.stream.first;
    await repo.saveLoan(
        LoansCompanion.insert(
            name: 'Home loan',
            lender: 'My bank',
            category: LoanCategory.home,
            method: InterestMethod.reducing,
            rest: InterestRest.monthly,
            principal: 500000000,
            rate: 8.5,
            startDate: dateOf(2025, 12, 5),
            firstEmi: dateOf(2026, 1, 5),
            tenure: 240,
            reminderDays: '7'),
        paidThrough: 12);
    await repo.saveLoan(
        LoansCompanion.insert(
            name: 'Renovation loan',
            lender: 'My bank',
            category: LoanCategory.topUp,
            method: InterestMethod.reducing,
            rest: InterestRest.monthly,
            principal: 59383700,
            rate: 9.05,
            startDate: dateOf(2026, 12, 5),
            firstEmi: dateOf(2027, 1, 5),
            tenure: 300,
            reminderDays: '7'));
    Future<void> add(String c, int r, int m, [EntryKind k = EntryKind.expense]) =>
        repo.saveEntry(EntriesCompanion.insert(
            kind: k,
            amount: r * 100,
            categoryId: store.categories.firstWhere((x) => x.name == c).id,
            date: dateOf(2026, m, 10),
            note: ''));
    for (final m in [10, 11, 12]) {
      await add('Salary', 120000, m, EntryKind.income);
      await add('Food', m == 12 ? 14500 : 6000, m);
      await add('Shopping', 4000, m);
    }
    await repo.saveSplitRules(const [
      SplitRule(id: 1, name: 'EMIs', percent: 40, emis: true),
      SplitRule(id: 2, name: 'Savings', percent: 20),
    ]);
    await repo.setBudget(store.categories.firstWhere((c) => c.name == 'Food').id, 800000);
    await Future<void>.delayed(const Duration(milliseconds: 100));

    final tools = FinanceTools(store);
    final engine = await lm.Engine.create(lm.EngineConfig(
        modelPath: model.absolute.path,
        backend: const lm.Backend.cpu(),
        maxNumTokens: AppConstants.aiContextTokens));
    final failures = <String>[];
    try {
      for (final (q, tool) in <(String, String)>[
        (
          'you have all the information related to both of the loans that I have home loan and the top up loan '
              'their pending amount the rate of interest and everything what I want to know is how much pre payment '
              'per month I have to make a budget of 10000 monthly so can you split in between those to loans so I '
              'save the most on the interest on the loan what is the best way and which loan should I priorities first',
          'plan_monthly_extra'
        ),
        ('If I pay 5000 extra every month for a year, what will be pending and how much interest will I have saved?',
          'plan_monthly_extra'),
        ('could you note that I spent 50 on a train ticket and 20 on Swiggy', 'add_entries'),
        ('Where did I overspend this month?', 'month_summary'),
        ('Compare my last 3 months', 'compare_months'),
        ('How much could I save if I prepay 1 lakh?', 'simulate_prepayment'),
        ('What if my home loan ROI goes to 9%?', 'simulate_rate_change'),
        ('What will I still owe in December 2028?', 'loan_balance_in_month'),
        ('How much will be pending on my loan by the end of 2030?', 'loan_balance_in_month'),
        ('Another bank offers me 7.9% on my home loan, charges are 25000. Should I move?', 'check_loan_switch'),
        ('How much do I owe right now?', 'loans_today'),
        ('How much can I safely spend this month?', 'safe_to_spend_and_dues'),
      ]) {
        final calls = <String>[], shown = <String>[];
        final watch = Stopwatch()..start();
        final c = await engine.createConversation(lm.ConversationConfig(
          systemInstruction: tools.instructions,
          maxOutputTokens: AppConstants.aiMaxOutput,
          samplerConfig: lm.SamplerConfig(
              topK: AppConstants.aiTopK, topP: 0.95, temperature: AppConstants.aiTemperature),
          tools: [
            for (final s in tools.specs)
              lm.Tool(
                  name: s.name,
                  description: s.description,
                  parameters: s.schema,
                  execute: (a) {
                    calls.add('${s.name} ${jsonEncode(a)}');
                    final r = tools.call(s.name, a);
                    shown.add(jsonEncode(r));
                    return r;
                  }),
          ],
        ));
        tools.question = q;
        final out = StringBuffer();
        await for (final m in c.sendMessageStream(lm.Message.user(q))) {
          out.write(m.text);
        }
        await c.close();
        final wrong = RegExp(r'₹[\d,]*\d')
            .allMatches('$out')
            .map((m) => m[0]!)
            .where((x) => x != '₹0' && !shown.join().contains(x))
            .toList();
        // Right figures under the wrong meaning are just as wrong.
        final misread = switch (tool) {
          'simulate_rate_change' => RegExp(r'\bsav(e|es|ed|ing|ings)\b[^.\n]{0,60}₹', caseSensitive: false),
          'simulate_prepayment' =>
            RegExp(r'interest[^.\n]*(over|in|during) the next year', caseSensitive: false),
          'plan_monthly_extra' => RegExp(r'(prioriti[sz]e|start with|focus on)[^.\n]{0,25}home loan', caseSensitive: false),
          _ => null,
        }
            ?.firstMatch('$out'.replaceAll('*', ''))?[0];
        // ignore: avoid_print
        print('\nQ: $q\nTOOLS: $calls\nA: $out\nFIGURES NOT FROM TOOLS: $wrong MISREAD: $misread\n'
            '${watch.elapsed.inSeconds}s');
        // Asking for today's loans is fine too: the app answers for the month named.
        final right = calls.any((c) =>
            c.startsWith(tool) || (tool == 'loan_balance_in_month' && c.startsWith('loans_today')));
        if (!right || wrong.isNotEmpty || misread != null) failures.add(q);
      }
      expect(failures, isEmpty);
    } finally {
      await engine.close();
    }
  }, skip: on ? false : 'needs the model', timeout: const Timeout(Duration(minutes: 8)));
}
