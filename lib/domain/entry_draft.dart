import '../core/utils/dates.dart';
import 'enums.dart';

/// Stored by name: do not rename values.
enum DraftKind { expense, income, emi, cardBill }

enum DraftState { open, added, removed }

/// An entry read from a chat message, waiting for the user to check it.
/// EMIs and card bills are recorded on the loan or card, never as spending.
class EntryDraft {
  const EntryDraft({
    required this.kind,
    required this.amount,
    required this.date,
    this.note = '',
    this.categoryId,
    this.mode,
    this.cardId,
    this.loanId,
    this.state = DraftState.open,
  });
  final DraftKind kind;
  final int amount;
  final DateTime date;
  final String note;
  final int? categoryId;
  final PaymentMode? mode;
  final int? cardId;
  final int? loanId;
  final DraftState state;

  bool get isOpen => state == DraftState.open;
  bool get isEntry => kind == DraftKind.expense || kind == DraftKind.income;
  EntryKind get direction => kind == DraftKind.income ? EntryKind.income : EntryKind.expense;

  EntryDraft withState(DraftState s) => EntryDraft(
      kind: kind,
      amount: amount,
      date: date,
      note: note,
      categoryId: categoryId,
      mode: mode,
      cardId: cardId,
      loanId: loanId,
      state: s);

  Map<String, dynamic> toJson() => {
        'kind': kind.name,
        'amount': amount,
        'date': daysBetween(DateTime.utc(1970), date),
        'note': note,
        'category': ?categoryId,
        'mode': ?mode?.name,
        'card': ?cardId,
        'loan': ?loanId,
        'state': state.name,
      };

  factory EntryDraft.fromJson(Map m) => EntryDraft(
        kind: DraftKind.values.byName(m['kind'] as String),
        amount: m['amount'] as int,
        date: DateTime.utc(1970, 1, 1 + (m['date'] as int)),
        note: m['note'] as String,
        categoryId: m['category'] as int?,
        mode: m['mode'] == null ? null : PaymentMode.values.byName(m['mode'] as String),
        cardId: m['card'] as int?,
        loanId: m['loan'] as int?,
        state: DraftState.values.byName(m['state'] as String),
      );
}
