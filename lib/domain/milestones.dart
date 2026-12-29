import '../core/utils/dates.dart';
import 'extra_plan.dart';
import 'loan_engine.dart';

enum MilestoneKind { quarter, half, threeQuarters, tipping, loanClosed, debtFree }

class Milestone {
  const Milestone(this.kind, this.date, {this.loan});
  final MilestoneKind kind;

  /// Null once it is behind.
  final DateTime? date;
  final String? loan;
  bool get done => date == null;
}

/// One loan as it is heading, planned extra payments included.
typedef DebtLoan = ({String name, int principal, LoanSchedule schedule, DateTime? ends});

/// The way out of all loans together. Null [ends] means at least one loan
/// never ends as it is.
class DebtFree {
  DebtFree._(this.ends, this.repaid, this.milestones);
  final DateTime? ends;

  /// Share of everything ever borrowed that is paid back.
  final double repaid;

  /// Behind first, then by date.
  final List<Milestone> milestones;
  Milestone? get next => milestones.where((m) => !m.done).firstOrNull;

  factory DebtFree.of(List<DebtLoan> loans, DateTime now) {
    final borrowed = loans.fold(0, (s, l) => s + l.principal);
    final owed = loans.fold(0, (s, l) => s + l.schedule.outstanding);
    final open = loans.where((l) => !l.schedule.closed).toList();
    final stuck = open.any((l) => l.ends == null);
    final ends = stuck || open.isEmpty
        ? null
        : open.map((l) => l.ends!).reduce((a, b) => a.isAfter(b) ? a : b);
    final done = <Milestone>[], ahead = <Milestone>[];

    for (final (kind, part) in [
      (MilestoneKind.quarter, 0.25),
      (MilestoneKind.half, 0.5),
      (MilestoneKind.threeQuarters, 0.75),
    ]) {
      final most = (borrowed * (1 - part)).round();
      if (owed <= most) {
        done.add(Milestone(kind, null));
        continue;
      }
      if (ends == null) continue;
      for (var d = now; !d.isAfter(ends.monthEnd); d = addMonths(d, 1).monthEnd) {
        final left = open.fold(
            0,
            (s, l) =>
                s + (l.ends!.isAfter(d) ? balanceAfter(l.schedule, d) : 0));
        if (left <= most) {
          ahead.add(Milestone(kind, d));
          break;
        }
      }
    }
    for (final l in loans) {
      if (l.schedule.closed) {
        done.add(Milestone(MilestoneKind.loanClosed, null, loan: l.name));
        continue;
      }
      final rows = l.schedule.rows;
      // From here on, more of each EMI pays the loan back than pays interest.
      final tip = rows.where((r) => r.emi - r.interest > r.interest).firstOrNull;
      final early = rows.isNotEmpty && identical(tip, rows.first);
      if (tip != null && !early) {
        tip.due.isAfter(now)
            ? ahead.add(Milestone(MilestoneKind.tipping, tip.due, loan: l.name))
            : done.add(Milestone(MilestoneKind.tipping, null, loan: l.name));
      }
      if (l.ends != null && open.length > 1 && l.ends != ends) {
        ahead.add(Milestone(MilestoneKind.loanClosed, l.ends, loan: l.name));
      }
    }
    if (ends != null) ahead.add(Milestone(MilestoneKind.debtFree, ends));
    ahead.sort((a, b) {
      final d = a.date!.compareTo(b.date!);
      return d != 0 ? d : a.kind.index.compareTo(b.kind.index);
    });
    return DebtFree._(ends, borrowed == 0 ? 0 : 1 - owed / borrowed, [...done, ...ahead]);
  }
}
