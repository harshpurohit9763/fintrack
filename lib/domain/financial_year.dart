import 'dart:math' as math;

import '../core/utils/dates.dart';
import 'enums.dart';
import 'loan_engine.dart';

/// April to March, named by the year it starts in.
int financialYearOf(DateTime d) => d.month >= 4 ? d.year : d.year - 1;

/// Interest and principal actually paid on a loan in one financial year.
({int interest, int principal}) loanYear(LoanTerms t, LoanSchedule s, int year) {
  var interest = 0, principal = 0;
  for (final r in s.rows) {
    if (!r.isPaid || financialYearOf(r.paidOn!) != year) continue;
    final i = math.min(r.interest, r.amount);
    interest += i;
    principal += r.amount - i;
  }
  for (final e in t.events) {
    if (e.type == LoanEventType.prepayment && financialYearOf(e.date) == year) {
      principal += e.amount;
    }
  }
  return (interest: interest, principal: principal);
}

DateTime yearStart(int year) => dateOf(year, 4, 1);
