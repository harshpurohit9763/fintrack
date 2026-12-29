import '../core/utils/dates.dart';
import 'entry_draft.dart';

/// Which form a chat message opens. Stored by name: do not rename values.
enum FormKind { loan, asset, bill, iou, card, entry, prepay, rate, rules }

/// What a chat message says about something that needs a form of its own.
/// Anything not said stays null, and the form asks for it.
class FormDraft {
  const FormDraft(
    this.kind, {
    this.sub,
    this.name,
    this.party,
    this.amount,
    this.rate,
    this.months,
    this.emi,
    this.date,
    this.next,
    this.every,
    this.day,
    this.dueDay,
    this.refId,
    this.flat = false,
    this.later = false,
    this.rules,
    this.state = DraftState.open,
  });
  final FormKind kind;

  /// Loan category, asset type, lent or borrowed, expense or income, by name.
  final String? sub;
  final String? name;

  /// Lender or person.
  final String? party;
  final int? amount, emi;
  final double? rate;
  final int? months, every, day, dueDay;

  /// [date] is the start, or when it happened. [next] is what comes after:
  /// the first EMI, a due date.
  final DateTime? date, next;

  /// The loan or the category it belongs to.
  final int? refId;
  final bool flat, later;

  /// Suggested income rules, encoded.
  final String? rules;
  final DraftState state;

  bool get isOpen => state == DraftState.open;

  FormDraft copyWith({DraftState? state, String? rules}) => FormDraft(kind,
      sub: sub,
      name: name,
      party: party,
      amount: amount,
      rate: rate,
      months: months,
      emi: emi,
      date: date,
      next: next,
      every: every,
      day: day,
      dueDay: dueDay,
      refId: refId,
      flat: flat,
      later: later,
      rules: rules ?? this.rules,
      state: state ?? this.state);

  static int _toDay(DateTime d) => daysBetween(DateTime.utc(1970), d);
  static DateTime? _fromDay(Object? n) => n == null ? null : DateTime.utc(1970, 1, 1 + (n as int));

  Map<String, dynamic> toJson() => {
        'kind': kind.name,
        'sub': ?sub,
        'name': ?name,
        'party': ?party,
        'amount': ?amount,
        'rate': ?rate,
        'months': ?months,
        'emi': ?emi,
        if (date != null) 'date': _toDay(date!),
        if (next != null) 'next': _toDay(next!),
        'every': ?every,
        'day': ?day,
        'dueDay': ?dueDay,
        'ref': ?refId,
        if (flat) 'flat': true,
        if (later) 'later': true,
        'rules': ?rules,
        'state': state.name,
      };

  factory FormDraft.fromJson(Map m) => FormDraft(
        FormKind.values.byName(m['kind'] as String),
        sub: m['sub'] as String?,
        name: m['name'] as String?,
        party: m['party'] as String?,
        amount: m['amount'] as int?,
        rate: (m['rate'] as num?)?.toDouble(),
        months: m['months'] as int?,
        emi: m['emi'] as int?,
        date: _fromDay(m['date']),
        next: _fromDay(m['next']),
        every: m['every'] as int?,
        day: m['day'] as int?,
        dueDay: m['dueDay'] as int?,
        refId: m['ref'] as int?,
        flat: m['flat'] == true,
        later: m['later'] == true,
        rules: m['rules'] as String?,
        state: DraftState.values.byName(m['state'] as String),
      );
}
